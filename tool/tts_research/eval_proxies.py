"""Automatic PROXY measurements for every rendered option (proposed for
tool/ as the audio QA gate). None of this replaces listening.

Per clip: Whisper large-v3 (MLX) transcript vs text (WER, exact match),
espeak-style phone transcript from wav2vec2-xlsr-53-espeak-cv-ft vs the
test set's reference IPA (phone error rate + targeted checks), duration,
leading/trailing silence, integrated loudness (LUFS), peak.
Per option: minimal-pair duration ratio (long member / short member).

Usage (repo root):
  HF_HOME=build/tts_research/hf_cache \
  build/tts_research/venv_eval/bin/python build/tts_research/eval_proxies.py [option ...]
Writes build/tts_research/eval/<option>.json and eval/summary.json.
"""
import json
import re
import sys
import unicodedata
from pathlib import Path

import jiwer
import librosa
import mlx_whisper
import numpy as np
import pyloudnorm as pyln
import torch
from transformers import Wav2Vec2FeatureExtractor, Wav2Vec2ForCTC, Wav2Vec2PhonemeCTCTokenizer

ROOT = Path(__file__).resolve().parent
RENDERS = ROOT / "renders"
OUT = ROOT / "eval"
WHISPER = "mlx-community/whisper-large-v3-mlx"
PHONE_MODEL = "facebook/wav2vec2-xlsr-53-espeak-cv-ft"

# Long member first: duration(long) / duration(short) should be > 1.
LENGTH_PAIRS = [("M02", "M01"), ("M04", "M03"), ("M05", "M06")]


def norm_text(s: str) -> str:
    s = unicodedata.normalize("NFC", s).lower()
    s = s.replace("ß", "ss")
    s = re.sub(r"[^\w\s]", " ", s)
    return re.sub(r"\s+", " ", s).strip()


# Fold IPA variants so the phone recogniser's espeak symbols and the
# reference agree on things that are not errors.
FOLD = {
    "ɐ̯": "ɐ", "ɾ": "ʁ", "r": "ʁ", "ʀ": "ʁ", "ɹ": "ʁ", "g": "ɡ", "ɑ": "a",
    "ɜ": "ɐ", "ʔ": "", "ˈ": "", "ˌ": "", ".": "", " ": "", "ɔø": "ɔʏ",
    "e͡": "e", "ɕ": "ç", "0": "", "1": "", "2": "", "3": "", "4": "", "5": "", "t͡s": "ts", "ts": "ts",
}


def phones(ipa: str) -> list[str]:
    s = unicodedata.normalize("NFD", ipa)
    s = s.replace("̃", "").replace("̯", "")  # nasal, non-syllabic
    s = unicodedata.normalize("NFC", s)
    for a, b in FOLD.items():
        s = s.replace(a, b)
    out: list[str] = []
    for ch in s:
        if ch == "ː" and out:
            out[-1] += "ː"
        elif ch.strip():
            out.append(ch)
    return out


def targeted(ref: list[str], hyp: list[str], item_id: str) -> dict:
    """Checks that matter for a learner, read off the phone string."""
    h = "".join(hyp)
    checks = {}
    if item_id in ("M01",):
        checks["short_ʏ"] = "ʏ" in h and "yː" not in h
    if item_id in ("M02", "L08", "N04"):
        checks["long_yː"] = "yː" in h or "y" in h
    if item_id in ("M07",):
        checks["o_not_ø"] = "ø" not in h
    if item_id in ("M08", "L07", "N05"):
        checks["rounded_ø"] = "ø" in h
    if item_id in ("M09",):
        checks["ach_x"] = "x" in h
    if item_id in ("M10", "N05", "N08", "C06", "S02"):
        checks["ich_ç"] = "ç" in h
    if item_id in ("N01",):
        checks["final_k"] = h.endswith("k")
    if item_id in ("N02",):
        checks["final_t"] = h.endswith("t")
    return checks


def rms_db(x: np.ndarray, frame: int, hop: int) -> np.ndarray:
    r = librosa.feature.rms(y=x, frame_length=frame, hop_length=hop)[0]
    return 20 * np.log10(np.maximum(r, 1e-9))


def silence_ends(x: np.ndarray, sr: int) -> tuple[float, float]:
    hop = int(sr * 0.005)
    db = rms_db(x, hop * 4, hop)
    voiced = np.where(db > db.max() - 40)[0]
    if len(voiced) == 0:
        return 0.0, 0.0
    return voiced[0] * hop / sr, (len(db) - 1 - voiced[-1]) * hop / sr


def main() -> None:
    items = {it["id"]: it for it in json.loads((ROOT / "testset.json").read_text())}
    options = sys.argv[1:] or sorted(p.name for p in RENDERS.iterdir() if p.is_dir())
    OUT.mkdir(exist_ok=True)
    fe = Wav2Vec2FeatureExtractor.from_pretrained(PHONE_MODEL)
    tok = Wav2Vec2PhonemeCTCTokenizer.from_pretrained(PHONE_MODEL, do_phonemize=False)
    pm = Wav2Vec2ForCTC.from_pretrained(PHONE_MODEL).eval()
    summary = json.loads((OUT / "summary.json").read_text()) if (OUT / "summary.json").exists() else {}
    for opt in options:
        rows = {}
        for iid, it in items.items():
            wav = RENDERS / opt / f"{iid}.wav"
            if not wav.exists():
                continue
            x, sr = librosa.load(str(wav), sr=None, mono=True)
            x16 = librosa.resample(x, orig_sr=sr, target_sr=16000) if sr != 16000 else x
            tr = mlx_whisper.transcribe(
                x16.astype(np.float32), path_or_hf_repo=WHISPER, language="de",
                temperature=0.0, condition_on_previous_text=False,
            )["text"].strip()
            ref_n, hyp_n = norm_text(it["text"]), norm_text(tr)
            wer = jiwer.wer(ref_n, hyp_n) if hyp_n else 1.0
            with torch.no_grad():
                logits = pm(fe(x16, sampling_rate=16000, return_tensors="pt").input_values).logits
            ph = tok.batch_decode(torch.argmax(logits, dim=-1))[0]
            hyp_p = phones(ph)
            row = {
                "text": it["text"], "kind": it["kind"], "whisper": tr,
                "wer": round(wer, 3), "exact": ref_n == hyp_n,
                "phones": ph,
            }
            if it["ipa"]:
                ref_p = phones(it["ipa"])
                row["ref_phones"] = " ".join(ref_p)
                row["per"] = round(jiwer.wer(" ".join(ref_p), " ".join(hyp_p) or "∅"), 3)
                row["checks"] = targeted(ref_p, hyp_p, iid)
            lead, trail = silence_ends(x, sr)
            meter = pyln.Meter(sr, block_size=min(0.4, len(x) / sr * 0.99))
            try:
                lufs = meter.integrated_loudness(x)
            except ValueError:
                lufs = float("nan")
            row.update({
                "sr": sr, "dur": round(len(x) / sr, 3), "lead_sil": round(lead, 3),
                "trail_sil": round(trail, 3), "lufs": round(float(lufs), 1),
                "peak_dbfs": round(float(20 * np.log10(np.abs(x).max() + 1e-9)), 1),
            })
            rows[iid] = row
        if not rows:
            continue

        def speech_dur(i):
            r = rows[i]
            return r["dur"] - r["lead_sil"] - r["trail_sil"]

        ratios = {f"{a}/{b}": round(speech_dur(a) / max(speech_dur(b), 1e-3), 2)
                  for a, b in LENGTH_PAIRS if a in rows and b in rows}
        checks = [v for r in rows.values() for v in r.get("checks", {}).values()]
        by_kind = {}
        for r in rows.values():
            by_kind.setdefault(r["kind"], []).append(r)
        s = {
            "clips": len(rows),
            "mean_wer": round(float(np.mean([r["wer"] for r in rows.values()])), 3),
            "exact_rate": round(float(np.mean([r["exact"] for r in rows.values()])), 3),
            "wer_by_kind": {k: round(float(np.mean([r["wer"] for r in v])), 3) for k, v in by_kind.items()},
            "mean_per": round(float(np.mean([r["per"] for r in rows.values() if "per" in r])), 3),
            "targeted_pass": f"{sum(checks)}/{len(checks)}",
            "length_ratios": ratios,
            "median_lufs": float(np.nanmedian([r["lufs"] for r in rows.values()])),
            "median_lead_sil": float(np.median([r["lead_sil"] for r in rows.values()])),
            "median_trail_sil": float(np.median([r["trail_sil"] for r in rows.values()])),
            "sr": rows[next(iter(rows))]["sr"],
        }
        (OUT / f"{opt}.json").write_text(json.dumps(rows, ensure_ascii=False, indent=1))
        summary[opt] = s
        print(opt, json.dumps(s, ensure_ascii=False))
        (OUT / "summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=1))


if __name__ == "__main__":
    main()
