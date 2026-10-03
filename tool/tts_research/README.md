# TTS research kit (2026-10-02)

The scripts, test set and results behind `docs/TTS_RESEARCH.md` and
`docs/TTS_DECISION.md`. This is a **committed copy**: the research ran in
`build/tts_research/`, which is gitignored and deleted by `flutter clean`.
Models (~19 GB), virtual environments and audio renders are not here.

## Open the listening page

```bash
open tool/tts_research/listen.html
```

Self-contained (audio embedded): 42 German items × 8 options, blind,
ratings saved in the browser, **Show summary** gives text to paste back.
The hidden codes are pinned in `listen_codes.json`.

## Files

| File | What it is |
|---|---|
| `../tts/speakable_test.dart` (moved to `tool/tts/` on 2026-10-03) | Lists every German string the app can speak: loads the real curriculum and runs every exercise generator (1.43 M exercises). Output in `enumerate/speakable.json` (1,658 strings), counts in `enumerate/summary.txt`, the 30 English titles the app speaks today in `enumerate/english_spoken_by_german_tts.txt` |
| `testset.json` | The 42-item test set (letters, minimal pairs, nouns, verb forms, sentences, slow) with reference IPA |
| `render_piper.py`, `render_chatterbox.py`, `render_qwen.py`, `render_qwen_carrier.py` | Local renders of the test set (Piper, Chatterbox V3, Qwen3-TTS VoiceDesign, Qwen3 carrier + silence-gap cut + best of 4) |
| `render_cloud.py` | Google Chirp 3 HD / Azure / Polly renders; keys **only** from environment variables (`GOOGLE_TTS_API_KEY`, `AZURE_SPEECH_KEY` + `AZURE_SPEECH_REGION`, AWS variables) |
| `eval_proxies.py` | Proxy scores: Whisper large-v3 WER, wav2vec2 phone string vs IPA, targeted checks, vowel-length ratio, LUFS, edge silence. Results in `eval/` |
| `size_estimate.py` | Renders all 1,658 strings with Piper, trims, normalises to −18 LUFS, encodes 6 formats. Result in `size_estimate_sizes.json` |
| `make_listen.py` | Builds `listen.html` |
| `wikidata_coverage.py` | Human-recording coverage via Wikidata (P443) |
| `espeak_scan.txt` | Piper/espeak-ng front-end errors over the whole string set |
| `player_sizes.txt` | APK size of a throwaway app with each audio package |
| `refs/SOURCES.txt` | Where the CC0 German reference clips for Chatterbox came from |
| `notes.md` | Raw log of every source (with date read) and every number |

## Re-running

The scripts expect to run from `build/tts_research/` (paths are relative
to the script; the enumerator writes to `build/tts_research/enumerate/`):

```bash
mkdir -p build/tts_research && cp -R tool/tts_research/* build/tts_research/
cd build/tts_research
export UV_PYTHON_INSTALL_DIR=$PWD/python UV_CACHE_DIR=$PWD/uv_cache HF_HOME=$PWD/hf_cache
uv python install 3.12
uv venv -p 3.12 venv_piper && VIRTUAL_ENV=$PWD/venv_piper uv pip install piper-tts
uv venv -p 3.12 venv_eval  && VIRTUAL_ENV=$PWD/venv_eval  uv pip install mlx-whisper jiwer soundfile numpy pyloudnorm transformers torch librosa
uv venv -p 3.12 venv_cb    && VIRTUAL_ENV=$PWD/venv_cb    uv pip install "git+https://github.com/resemble-ai/chatterbox.git"
uv venv -p 3.12 venv_qwen  && VIRTUAL_ENV=$PWD/venv_qwen  uv pip install qwen-tts soundfile mlx-whisper
cd ../..
flutter test tool/tts/speakable_test.dart
```

Piper voices: `venv_piper/bin/python -m piper.download_voices --data-dir models/piper de_DE-thorsten-high …`.
Other models download on first use into `hf_cache/`. Everything stays
inside `build/tts_research/`; nothing is installed globally.
