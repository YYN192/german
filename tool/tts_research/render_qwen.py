"""Render the test set with Qwen3-TTS-12Hz-1.7B-VoiceDesign (Apache-2.0).
Voices are described in words (no cloning). Slow items get a slow-pace
instruction (the model speaks slowly; no time-stretch).

Usage (repo root):
  HF_HOME=build/tts_research/hf_cache \
  build/tts_research/venv_qwen/bin/python build/tts_research/render_qwen.py
"""
import json
import sys
import time
from pathlib import Path

import soundfile as sf
import torch
from qwen_tts import Qwen3TTSModel

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "renders"

BASE = (
    "Native speaker of standard High German (Hochdeutsch) from Germany, "
    "clear studio recording, neutral friendly tone, careful articulation "
    "like a language teacher, natural pace."
)
OPTIONS = {
    "qwen3-vd-female": "A woman in her thirties with a warm, clear voice. " + BASE,
    "qwen3-vd-male": "A man in his forties with a calm, clear baritone voice. " + BASE,
}
SLOW = " Speak slowly and distinctly, with natural intonation."


def main() -> None:
    items = json.loads((ROOT / "testset.json").read_text())
    device = "mps" if torch.backends.mps.is_available() else "cpu"
    model = Qwen3TTSModel.from_pretrained(
        "Qwen/Qwen3-TTS-12Hz-1.7B-VoiceDesign",
        device_map=device,
        dtype=torch.float16 if device == "mps" else torch.float32,
    )
    for opt in sys.argv[1:] or list(OPTIONS):
        out = OUT / opt
        out.mkdir(parents=True, exist_ok=True)
        t_all = 0.0
        for it in items:
            torch.manual_seed(1234)
            t0 = time.perf_counter()
            wavs, sr = model.generate_voice_design(
                text=it["text"],
                instruct=OPTIONS[opt] + (SLOW if it.get("slow") else ""),
                language="German",
            )
            t_all += time.perf_counter() - t0
            sf.write(str(out / f"{it['id']}.wav"), wavs[0], sr)
        print(f"{opt}: {len(items)} clips, {t_all:.1f}s synth on {device}")


if __name__ == "__main__":
    main()
