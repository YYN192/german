"""Isolated letters and words with Qwen3-TTS, made reliable: each target is
spoken at the end of a carrier sentence, N takes are rendered, Whisper
(word timestamps) checks that the last word is the target, and the clip is
cut from the target's start to the end of speech. The take with the best
check (and closest-to-median length) wins.

Usage (repo root):
  HF_HOME=build/tts_research/hf_cache build/tts_research/venv_qwen/bin/python \
      build/tts_research/render_qwen_carrier.py qwen3-vd-female
(needs mlx-whisper in venv_qwen: uv pip install mlx-whisper)
"""
import json
import re
import sys
import unicodedata
from pathlib import Path

import mlx_whisper
import numpy as np
import soundfile as sf
import torch
from qwen_tts import Qwen3TTSModel

from render_qwen import OPTIONS

ROOT = Path(__file__).resolve().parent
TAKES = 4


def carrier(it: dict) -> str:
    # A full stop before the target makes the model pause, so the cut lands
    # in silence instead of inside the carrier's last sound.
    return f"Hör genau hin. {it['text']}."


ALIASES = {"eszett": {"sz", "esszett", "eszet"}}


def cut_at_gap(x: np.ndarray, sr: int, word_start: float) -> np.ndarray | None:
    """Start of the last silence gap (>= 80 ms, 35 dB below peak) that ends
    before word_start + 0.25 s; returns the audio after it, or None."""
    hop = int(sr * 0.01)
    frames = len(x) // hop
    rms = np.array([np.sqrt(np.mean(x[i * hop:(i + 1) * hop] ** 2) + 1e-12) for i in range(frames)])
    db = 20 * np.log10(rms / rms.max())
    quiet = db < -35
    limit = min(frames, int((word_start + 0.25) * sr / hop))
    end = None
    run = 0
    for i in range(limit):
        run = run + 1 if quiet[i] else 0
        if run >= 8 and (i + 1 >= frames or not quiet[i + 1]):
            end = i + 1
    if end is None:
        return None
    return x[max(0, end * hop - int(0.03 * sr)):]


def norm(s: str) -> str:
    s = unicodedata.normalize("NFC", s).lower().replace("ß", "ss")
    return re.sub(r"[^\w]", "", s)


def resample16(x: np.ndarray, sr: int) -> np.ndarray:
    n = int(len(x) * 16000 / sr)
    return np.interp(np.linspace(0, len(x) - 1, n), np.arange(len(x)), x).astype(np.float32)


def main() -> None:
    opt = sys.argv[1] if len(sys.argv) > 1 else "qwen3-vd-female"
    items = [i for i in json.loads((ROOT / "testset.json").read_text())
             if i["kind"] in ("letter", "minimal-pair")]
    out = ROOT / "renders" / f"{opt}-carrier"
    out.mkdir(parents=True, exist_ok=True)
    model = Qwen3TTSModel.from_pretrained(
        "Qwen/Qwen3-TTS-12Hz-1.7B-VoiceDesign", device_map="mps", dtype=torch.float16)
    log = {}
    for it in items:
        takes = []
        for seed in range(TAKES):
            torch.manual_seed(seed)
            wavs, sr = model.generate_voice_design(
                text=carrier(it), instruct=OPTIONS[opt], language="German")
            x = wavs[0].astype(np.float32)
            r = mlx_whisper.transcribe(
                resample16(x, sr), path_or_hf_repo="mlx-community/whisper-large-v3-mlx",
                language="de", word_timestamps=True, temperature=0.0)
            words = [w for s in r["segments"] for w in s.get("words", [])]
            if not words:
                continue
            last = words[-1]
            ok_prefix = norm(" ".join(w["word"] for w in words[:-1])).startswith(
                norm(carrier(it).rsplit(" ", 1)[0])[:8])
            match = norm(last["word"]) == norm(it["text"])
            seg = cut_at_gap(x, sr, last["start"])
            if seg is None:
                continue
            r2 = mlx_whisper.transcribe(
                resample16(seg, sr), path_or_hf_repo="mlx-community/whisper-large-v3-mlx",
                language="de", temperature=0.0)
            heard = norm(r2["text"])
            target = norm(it["text"])
            clean = heard == target or heard in ALIASES.get(target, set())
            takes.append({"seed": seed, "match": match and clean, "prefix": match,
                          "heard": r2["text"].strip(), "dur": len(seg) / sr, "seg": seg})
        if not takes:
            continue
        med = float(np.median([t["dur"] for t in takes]))
        best = max(takes, key=lambda t: (t["match"], t["prefix"], -abs(t["dur"] - med)))
        sf.write(str(out / f"{it['id']}.wav"), best["seg"], sr)
        log[it["id"]] = {"text": it["text"], "chosen_seed": best["seed"], "match": best["match"],
                         "takes_matching": sum(t["match"] for t in takes), "heard": best["heard"]}
        print(it["id"], it["text"], log[it["id"]])
    (out / "takes.json").write_text(json.dumps(log, ensure_ascii=False, indent=1))


if __name__ == "__main__":
    main()
