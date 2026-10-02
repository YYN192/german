"""Render every speakable string with one Piper voice and measure what the
bundled audio would weigh in different formats (proposed for tool/ as the
size check). Silence is trimmed and loudness normalised the same way the
proposed pipeline does (see postprocess()).

Usage (repo root):
  build/tts_research/venv_piper/bin/python build/tts_research/size_estimate.py
"""
import json
import subprocess
import wave
from pathlib import Path

from piper import PiperVoice, SynthesisConfig

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "size_estimate"
RAW = OUT / "wav"


def postprocess(src: Path, dst: Path, args: list[str]) -> None:
    """Trim leading/trailing silence (keep 60 ms), loudness -18 LUFS... then encode."""
    flt = (
        "silenceremove=start_periods=1:start_threshold=-50dB:start_silence=0.06,"
        "areverse,silenceremove=start_periods=1:start_threshold=-50dB:start_silence=0.08,areverse,"
        "loudnorm=I=-18:TP=-1.5:LRA=11"
    )
    subprocess.run(
        ["ffmpeg", "-loglevel", "error", "-y", "-i", str(src), "-af", flt,
         "-ac", "1", *args, str(dst)],
        check=True,
    )


FORMATS = {
    # name: (extension, ffmpeg args)
    "opus16": (".ogg", ["-ar", "48000", "-c:a", "libopus", "-b:a", "16k", "-application", "voip"]),
    "opus24": (".ogg", ["-ar", "48000", "-c:a", "libopus", "-b:a", "24k", "-application", "audio"]),
    "opus32": (".ogg", ["-ar", "48000", "-c:a", "libopus", "-b:a", "32k", "-application", "audio"]),
    "aac32": (".m4a", ["-ar", "24000", "-c:a", "aac", "-b:a", "32k"]),
    "aac48": (".m4a", ["-ar", "24000", "-c:a", "aac", "-b:a", "48k"]),
    "mp3_32": (".mp3", ["-ar", "22050", "-c:a", "libmp3lame", "-b:a", "32k"]),
}


def main() -> None:
    items = json.loads((ROOT / "enumerate" / "speakable.json").read_text())
    RAW.mkdir(parents=True, exist_ok=True)
    voice = PiperVoice.load(str(ROOT / "models/piper/de_DE-thorsten-high.onnx"))
    total = 0.0
    for i, it in enumerate(items):
        p = RAW / f"{i:05d}.wav"
        if not p.exists():
            with wave.open(str(p), "wb") as w:
                voice.synthesize_wav(it["text"], w, syn_config=SynthesisConfig())
        with wave.open(str(p)) as w:
            total += w.getnframes() / w.getframerate()
    print(f"{len(items)} clips, raw duration {total/60:.1f} min (untrimmed)")
    sizes = {}
    for name, (ext, args) in FORMATS.items():
        d = OUT / name
        d.mkdir(exist_ok=True)
        size = 0
        for i in range(len(items)):
            dst = d / f"{i:05d}{ext}"
            if not dst.exists():
                postprocess(RAW / f"{i:05d}.wav", dst, args)
            size += dst.stat().st_size
        sizes[name] = size
        print(f"{name:8} {size/1e6:6.2f} MB  ({size/len(items)/1e3:.1f} kB/clip)")
    (OUT / "sizes.json").write_text(json.dumps({"clips": len(items), "minutes": total / 60, "bytes": sizes}, indent=1))


if __name__ == "__main__":
    main()
