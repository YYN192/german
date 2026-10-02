"""Render the test set with Chatterbox Multilingual V3 (MIT), conditioned on
CC0 German reference recordings (refs/). Slow items: same model, text
unchanged, cfg_weight lowered + the clip is NOT time-stretched; Chatterbox
has no rate parameter, so slow is approximated by pace control (cfg) only.

Usage (repo root):
  HF_HOME=build/tts_research/hf_cache \
  build/tts_research/venv_cb/bin/python build/tts_research/render_chatterbox.py
"""
import json
import sys
import time
from pathlib import Path

import torch
import torchaudio as ta
from chatterbox.mtl_tts import ChatterboxMultilingualTTS

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "renders"

OPTIONS = {
    "chatterbox-v3-kerstin": ROOT / "refs" / "kerstin_ref.wav",
    "chatterbox-v3-thorsten": ROOT / "refs" / "thorsten_ref.wav",
}


def main() -> None:
    items = json.loads((ROOT / "testset.json").read_text())
    device = "mps" if torch.backends.mps.is_available() else "cpu"
    model = ChatterboxMultilingualTTS.from_pretrained(device=device, t3_model="v3")
    wanted = sys.argv[1:] or list(OPTIONS)
    for opt in wanted:
        out = OUT / opt
        out.mkdir(parents=True, exist_ok=True)
        t_all = 0.0
        for it in items:
            torch.manual_seed(1234)
            t0 = time.perf_counter()
            wav = model.generate(
                it["text"],
                language_id="de",
                audio_prompt_path=str(OPTIONS[opt]),
                exaggeration=0.4,
                cfg_weight=0.3 if it.get("slow") else 0.5,
            )
            t_all += time.perf_counter() - t0
            ta.save(str(out / f"{it['id']}.wav"), wav.cpu(), model.sr)
        print(f"{opt}: {len(items)} clips, {t_all:.1f}s synth on {device}")


if __name__ == "__main__":
    main()
