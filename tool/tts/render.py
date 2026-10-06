"""Render Stufe's bundled pronunciation audio (optional "Stufe voices").

Reads tool/tts/speakable.json (from tool/tts/speakable_test.dart) and
tool/tts/voices.json, renders every missing clip with Qwen3-TTS on the
Mac, checks it with Whisper, and writes assets/audio/<voice>/<hash>.ogg
plus assets/audio/manifest.json. Idempotent: tool/tts/cache.json records
what was rendered; only new or changed text is rendered again.

Voices: each voice is designed once (VoiceDesign model) into a reference
clip, tool/tts/voices/<id>.wav, then every clip is cloned from that
reference (Base model), so a voice sounds like one person everywhere.
The primary voice renders every string; the others only the rotation set
(minimal-pair words and letter names, which speakVaried rotates).

Letters and minimal-pair words are spoken at the end of a carrier sentence
("Hör genau hin. Hütte.") and cut out at the silence before them; alone,
the model invents speech for a single letter (docs/TTS_RESEARCH.md).

Usage (repo root):   tool/tts/render.sh            (all)
                     tool/tts/render.sh --limit 40 (first 40 per voice)
"""
import argparse
import difflib
import hashlib
import json
import re
import subprocess
import sys
import tempfile
import time
import unicodedata
from pathlib import Path

import mlx_whisper
import numpy as np
import soundfile as sf
import torch
from qwen_tts import Qwen3TTSModel

REPO = Path(__file__).resolve().parents[2]
TOOL = REPO / "tool" / "tts"
ASSETS = REPO / "assets" / "audio"
WHISPER = "mlx-community/whisper-large-v3-mlx"
MAX_TAKES = 6
CARRIER = "Hör genau hin. {text}."
# Whisper biases, not TTS errors: "Start" with a vocalised r sounds like
# [ʃtaːt]; a spoken "Eszett" comes back as the letters "SZ".
ALIASES = {"eszett": {"sz", "esszett", "eszet", "esset"}, "staat": {"start"}}
# Spellings Whisper picks for the same sounds (reviewed 2026-10-03): the
# audio is right, the transcript is a homophone or an English look-alike.
HOMOPHONES = {
    "sofia": {"sophia"}, "das sofia": {"das sophia"}, "tschüs": {"tschüss"},
    "isst": {"ist"}, "er isst": {"er ist"}, "topas": {"topaz"},
    "der topas": {"der topaz"}, "die topase": {"die topaze"},
    "die brisen": {"die briesen"}, "bäckt": {"beckt"}, "bäckst": {"bext"},
    "kennt": {"kent"}, "du stiehlst": {"du stielst"}, "leid": {"light"},
    "kuh": {"cool", "ku"}, "ente": {"enter"}, "gibst": {"gips"},
}


def key_of(text: str) -> str:
    """Manifest key: NFC, trimmed, whitespace runs collapsed. The Dart side
    (BundledSpeech) applies the same trim/collapse; content is NFC already
    (checked here)."""
    k = re.sub(r"\s+", " ", unicodedata.normalize("NFC", text).strip())
    if k != re.sub(r"\s+", " ", text.strip()):
        sys.exit(f"Content string is not NFC: {text!r}")
    return k


_ONES = ["null", "eins", "zwei", "drei", "vier", "fünf", "sechs", "sieben", "acht", "neun",
         "zehn", "elf", "zwölf", "dreizehn", "vierzehn", "fünfzehn", "sechzehn", "siebzehn",
         "achtzehn", "neunzehn"]
_TENS = ["", "", "zwanzig", "dreißig", "vierzig", "fünfzig", "sechzig", "siebzig", "achtzig", "neunzig"]


def _german_number(n: int) -> str:
    """0-999 as one German word (Whisper writes "8." for "acht")."""
    if n < 20:
        return _ONES[n]
    if n < 100:
        one = "ein" if n % 10 == 1 else _ONES[n % 10]
        return _TENS[n // 10] if n % 10 == 0 else f"{one}und{_TENS[n // 10]}"
    rest = n % 100
    return ("ein" if n // 100 == 1 else _ONES[n // 100]) + "hundert" + (_german_number(rest) if rest else "")


def norm_words(s: str) -> list[str]:
    s = unicodedata.normalize("NFC", s).lower()
    s = re.sub(r"\d+", lambda m: _german_number(int(m.group())) if int(m.group()) < 1000 else m.group(), s)
    return re.sub(r"[^\w\s]", " ", s.replace("ß", "ss")).split()


def resample16(x: np.ndarray, sr: int) -> np.ndarray:
    n = int(len(x) * 16000 / sr)
    return np.interp(np.linspace(0, len(x) - 1, n), np.arange(len(x)), x).astype(np.float32)


def transcribe(x: np.ndarray, sr: int, timestamps: bool = False) -> dict:
    return mlx_whisper.transcribe(resample16(x, sr), path_or_hf_repo=WHISPER, language="de",
                                  temperature=0.0, word_timestamps=timestamps,
                                  condition_on_previous_text=False)


def cut_after_carrier(x: np.ndarray, sr: int, words: list[dict]) -> np.ndarray | None:
    """Audio after the carrier: find where Whisper heard "hin", then the first
    silence (>= 60 ms, 35 dB below peak) after it; return what follows. The
    target itself is often not transcribed (a lone letter), so it cannot be
    the anchor; the carrier words always are."""
    hin = [w for w in words if re.sub(r"[^\w]", "", w["word"].lower()) == "hin"]
    if not hin:
        return None
    hop = int(sr * 0.01)
    frames = len(x) // hop
    rms = np.array([np.sqrt(np.mean(x[i * hop:(i + 1) * hop] ** 2) + 1e-12) for i in range(frames)])
    quiet = 20 * np.log10(rms / rms.max()) < -35
    i = max(0, int((hin[-1]["end"] - 0.05) * sr / hop))
    while i < frames and not quiet[i]:          # rest of "hin"
        i += 1
    gap = i
    while i < frames and quiet[i]:              # the pause
        i += 1
    if i - gap < 6 or i >= frames:
        return None
    return x[max(0, i * hop - int(0.03 * sr)):]


def speech_seconds(x: np.ndarray, sr: int) -> float:
    hop = int(sr * 0.01)
    rms = np.array([np.sqrt(np.mean(x[i:i + hop] ** 2) + 1e-12) for i in range(0, len(x) - hop, hop)])
    loud = np.where(20 * np.log10(rms / rms.max()) > -40)[0]
    return 0.0 if len(loud) == 0 else (loud[-1] - loud[0] + 1) * 0.01


def check(text: str, kind: str, x: np.ndarray, sr: int) -> tuple[bool, str]:
    """Quality gate. Words must transcribe exactly; sentences may differ by
    one word in four; letters cannot be certified by ASR (Whisper writes a
    correct [ɛː] as "Äh."), so they only get the length check and stay
    marked for human review."""
    dur = speech_seconds(x, sr)
    if dur < 0.12 or dur > 1.2 + 0.11 * len(text):
        return False, f"length {dur:.2f}s"
    if kind == "letter":
        return True, "letter (review by ear)"
    heard = transcribe(x, sr)["text"].strip()
    ref, hyp = norm_words(text), norm_words(heard)
    r, h = " ".join(ref), " ".join(hyp)
    if ref == hyp or h in ALIASES.get(r, set()) | HOMOPHONES.get(r, set()):
        return True, heard
    if "".join(ref) == "".join(hyp):  # "er kennt" heard as "Erkennt"
        return True, heard
    if len(ref) >= 4:
        diff = sum(1 for a, b in zip(ref, hyp) if a != b) + abs(len(ref) - len(hyp))
        if diff / len(ref) <= 0.25:
            return True, heard
    return False, heard


def encode(x: np.ndarray, sr: int, dst: Path) -> None:
    """Trim edges (keep 40 ms / 80 ms), -18 LUFS, Ogg Opus 24 kbps mono."""
    dst.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(suffix=".wav") as tmp:
        sf.write(tmp.name, x, sr)
        flt = ("silenceremove=start_periods=1:start_threshold=-50dB:start_silence=0.04,"
               "areverse,silenceremove=start_periods=1:start_threshold=-50dB:start_silence=0.08,areverse,"
               "loudnorm=I=-18:TP=-1.5:LRA=11")
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", tmp.name, "-af", flt, "-ac", "1",
                        "-ar", "48000", "-c:a", "libopus", "-b:a", "24k", "-application", "audio",
                        str(dst)], check=True)


def join(a: Path, b: Path, dst: Path) -> None:
    """dst = clip a, 0.45 s of silence, clip b (for a pair label "a / b")."""
    with tempfile.NamedTemporaryFile(suffix=".ogg") as tmp:
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", str(a), "-i", str(b),
                        "-filter_complex",
                        "anullsrc=r=48000:cl=mono:d=0.45[s];[0:a][s][1:a]concat=n=3:v=0:a=1",
                        "-c:a", "libopus", "-b:a", "24k", "-application", "audio", tmp.name],
                       check=True)
        dst.write_bytes(Path(tmp.name).read_bytes())


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--limit", type=int, default=0, help="render at most N new clips per voice")
    ap.add_argument("--only", help="file with one text per line: render (and keep in the manifest) only these")
    ap.add_argument("--takes", type=int, default=MAX_TAKES, help="takes per clip before giving up")
    ap.add_argument("--retry-failed", action="store_true",
                    help="render again every clip whose check failed last time")
    args = ap.parse_args()

    cfg = json.loads((TOOL / "voices.json").read_text())
    items = json.loads((TOOL / "speakable.json").read_text())
    if args.only:
        wanted = {line.strip() for line in Path(args.only).read_text().splitlines() if line.strip()}
        items = [it for it in items if it["text"] in wanted]
    cache_file = TOOL / "cache.json"
    cache = json.loads(cache_file.read_text()) if cache_file.exists() else {}
    if args.retry_failed:
        cache = {k: e for k, e in cache.items() if e["ok"] and not e.get("fallback")}
    device = "mps" if torch.backends.mps.is_available() else "cpu"
    dtype = torch.float16 if device == "mps" else torch.float32

    # 1. Reference clip per voice (designed once, then committed).
    design = None
    for v in cfg["voices"]:
        ref = TOOL / "voices" / f"{v['id']}.wav"
        if not ref.exists():
            design = design or Qwen3TTSModel.from_pretrained(cfg["design_model"], device_map=device, dtype=dtype)
            torch.manual_seed(7)
            wavs, sr = design.generate_voice_design(text=cfg["reference_text"],
                                                    instruct=v["design"] + " " + cfg["design_tail"],
                                                    language="German")
            sf.write(str(ref), wavs[0], sr)
            print(f"designed {v['id']} → {ref.relative_to(REPO)}")
    del design

    base = Qwen3TTSModel.from_pretrained(cfg["base_model"], device_map=device, dtype=dtype)
    report, manifest_clips = [], {}
    for v in cfg["voices"]:
        prompt = base.create_voice_clone_prompt(ref_audio=str(TOOL / "voices" / f"{v['id']}.wav"),
                                                ref_text=cfg["reference_text"])
        ref_hash = hashlib.sha256((TOOL / "voices" / f"{v['id']}.wav").read_bytes()).hexdigest()[:12]
        todo = [it for it in items if v["role"] == "all" or it["varied"] or "letter-name" in it["kinds"]]
        rendered = 0
        t0 = time.time()
        for it in todo:
            key = key_of(it["text"])
            kind = ("letter" if "letter-name" in it["kinds"]
                    else "pair" if "minimal-pair-word" in it["kinds"] else "text")
            h = hashlib.sha256(f"{key}|{v['id']}|{cfg['engine']}|{ref_hash}".encode()).hexdigest()[:16]
            rel = f"{v['id']}/{h}.ogg"
            entry = cache.get(f"{v['id']}|{key}")
            if entry and entry["file"] == rel and entry.get("fallback"):
                continue  # held back last time; --retry-failed tries again
            if entry and entry["file"] == rel and (ASSETS / rel).exists():
                manifest_clips.setdefault(key, {})[v["id"]] = rel
                continue
            if args.limit and rendered >= args.limit:
                continue
            best = None
            for seed in range(args.takes):
                torch.manual_seed(1000 + seed)
                say = CARRIER.format(text=key) if kind in ("letter", "pair") else key
                wavs, sr = base.generate_voice_clone(text=say, language="German", voice_clone_prompt=prompt)
                x = wavs[0].astype(np.float32)
                if kind in ("letter", "pair"):
                    words = [w for s in transcribe(x, sr, timestamps=True)["segments"] for w in s.get("words", [])]
                    seg = cut_after_carrier(x, sr, words)
                    if seg is None:
                        continue
                    x = seg
                ok, heard = check(key, kind, x, sr)
                score = (ok, not heard.startswith("length "),
                         difflib.SequenceMatcher(None, "".join(norm_words(key)),
                                                 "".join(norm_words(heard))).ratio())
                if best is None or score > best[0]:
                    best = (score, ok, heard, seed, x, sr)
                if ok:
                    break
            if best is None:
                report.append(f"FAIL {v['id']} {key!r}: no usable take")
                continue
            _, ok, heard, seed, x, sr = best
            encode(x, sr, ASSETS / rel)
            cache[f"{v['id']}|{key}"] = {"file": rel, "seed": seed, "ok": ok, "heard": heard,
                                         "review": kind in ("letter", "pair"), "approved": False}
            manifest_clips.setdefault(key, {})[v["id"]] = rel
            if not ok:
                report.append(f"FAIL {v['id']} {key!r}: heard {heard!r}")
            rendered += 1
            if rendered % 25 == 0:
                cache_file.write_text(json.dumps(cache, ensure_ascii=False, indent=1, sort_keys=True))
                rate = (time.time() - t0) / rendered
                print(f"{v['id']}: {rendered} rendered, {rate:.1f} s/clip", flush=True)
        print(f"{v['id']}: {rendered} new clips")

    # 2. Clips that failed the check are held back: those strings use the
    # phone voice even with "Stufe voices" on (wrong audio is worse than a
    # different voice). A minimal pair is held back as a whole when one word
    # fails, or the voice would give the answer away. A pair label "a / b"
    # is joined from its two verified word clips.
    failed = {k.split("|", 1)[1] for k, e in cache.items() if not e["ok"] or e.get("fallback")}
    failed |= {it["text"] for it in items
               if any(cache.get(f"{v['id']}|{key_of(it['text'])}", {}).get("fallback") for v in cfg["voices"])}
    for pk in [k for k in manifest_clips if " / " in k] + [it["text"] for it in items if " / " in it["text"]]:
        a, b = pk.split(" / ", 1)
        if a in failed or b in failed or a not in manifest_clips or b not in manifest_clips:
            failed |= {a, b, pk}
            continue
        for vid in list(manifest_clips.get(pk, {})):
            if vid in manifest_clips[a] and vid in manifest_clips[b]:
                join(ASSETS / manifest_clips[a][vid], ASSETS / manifest_clips[b][vid],
                     ASSETS / manifest_clips[pk][vid])
                cache[f"{vid}|{pk}"].update(ok=True, heard="(joined from the two word clips)")
        failed.discard(pk)
    fallback = sorted(k for k in failed if k in {key_of(it["text"]) for it in items})
    for key in fallback:
        for vid in manifest_clips.pop(key, {}):
            cache[f"{vid}|{key}"]["fallback"] = True
    (TOOL / "fallback.txt").write_text(
        "# Strings whose clips failed the check: they use the phone voice.\n"
        "# Listen, fix (e.g. a carrier or respelling), then run with --retry-failed.\n"
        + "".join(f"{k}\n" for k in fallback))

    # 3. Manifest (only current strings) and orphan cleanup.
    voices = [{k: v[k] for k in ("id", "name", "gender", "primary")} for v in cfg["voices"]]
    manifest = {"version": 1, "engine": cfg["engine"], "format": "ogg-opus-24k-mono",
                "voices": voices, "clips": dict(sorted(manifest_clips.items()))}
    ASSETS.mkdir(parents=True, exist_ok=True)
    (ASSETS / "manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=1) + "\n")
    used = {p for clips in manifest_clips.values() for p in clips.values()}
    for f in ASSETS.glob("*/*.ogg"):
        if f"{f.parent.name}/{f.name}" not in used and not (args.limit or args.only):
            f.unlink()
    cache = {k: e for k, e in cache.items() if e["file"] in used or e.get("fallback")}
    cache_file.write_text(json.dumps(cache, ensure_ascii=False, indent=1, sort_keys=True))
    (TOOL / "report.txt").write_text("\n".join(report) + ("\n" if report else ""))
    # 4. Strings with no clip yet (a --limit run): they use the phone voice.
    pending = sorted({key_of(it["text"]) for it in items}
                     - set(manifest_clips) - set(fallback))
    (TOOL / "pending.txt").write_text(
        "# Strings not rendered yet: they use the phone voice until\n"
        "# tool/tts/render.sh renders them. Rewritten on every run.\n"
        + "".join(f"{k}\n" for k in pending))
    size = sum(f.stat().st_size for f in ASSETS.glob("*/*.ogg"))
    print(f"manifest: {len(manifest_clips)} strings, {len(used)} clips, {size / 1e6:.2f} MB; "
          f"{len(fallback)} strings held back for the phone voice (tool/tts/fallback.txt)")


if __name__ == "__main__":
    main()
