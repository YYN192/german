"""Render the test set (or any string list) with Piper voices.

Proposed for tool/: renders 22.05/16 kHz mono WAV per item into
build/tts_research/renders/<option>/<id>.wav. Slow items use Piper's
length_scale (the model speaks more slowly; no time-stretch).

Usage (repo root):
  build/tts_research/venv_piper/bin/python build/tts_research/render_piper.py
"""
import json
import sys
import time
import wave
from pathlib import Path

from piper import PiperVoice, SynthesisConfig

ROOT = Path(__file__).resolve().parent
MODELS = ROOT / "models" / "piper"
OUT = ROOT / "renders"

# option name -> (model file, speaker id or None)
VOICES = {
    "piper-thorsten-high": ("de_DE-thorsten-high.onnx", None),
    "piper-thorsten-medium": ("de_DE-thorsten-medium.onnx", None),
    "piper-kerstin-low": ("de_DE-kerstin-low.onnx", None),
    "piper-ramona-low": ("de_DE-ramona-low.onnx", None),
    "piper-eva_k-x_low": ("de_DE-eva_k-x_low.onnx", None),
    "piper-karlsson-low": ("de_DE-karlsson-low.onnx", None),
    "piper-mls-medium-s0": ("de_DE-mls-medium.onnx", 0),
    "piper-mls-medium-s1": ("de_DE-mls-medium.onnx", 1),
}

SLOW_LENGTH_SCALE = 1.45


def render(option: str, items: list[dict]) -> dict:
    model, speaker = VOICES[option]
    path = MODELS / model
    if not path.exists() or not Path(str(path) + ".json").exists():
        print(f"skip {option}: {model} missing")
        return {}
    voice = PiperVoice.load(str(path))
    out = OUT / option
    out.mkdir(parents=True, exist_ok=True)
    times = {}
    for it in items:
        cfg = SynthesisConfig(
            speaker_id=speaker,
            length_scale=SLOW_LENGTH_SCALE if it.get("slow") else 1.0,
        )
        t0 = time.perf_counter()
        with wave.open(str(out / f"{it['id']}.wav"), "wb") as w:
            voice.synthesize_wav(it["text"], w, syn_config=cfg)
        times[it["id"]] = time.perf_counter() - t0
    return times


if __name__ == "__main__":
    items = json.loads((ROOT / "testset.json").read_text())
    wanted = sys.argv[1:] or list(VOICES)
    for opt in wanted:
        t = render(opt, items)
        if t:
            print(f"{opt}: {len(t)} clips, {sum(t.values()):.2f}s total synth time")
