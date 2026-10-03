#!/usr/bin/env bash
# Render the optional bundled audio ("Stufe voices") into assets/audio/.
# Run from anywhere on the Mac (Apple Silicon); needs uv and ffmpeg.
# First run: creates a venv and downloads ~13 GB of models into build/tts/
# (gitignored; delete it to reclaim the space). No account, key or network
# at app runtime. Extra args go to render.py (e.g. --limit 40).
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
export TTS_VENV="${TTS_VENV:-build/tts/venv}"
export HF_HOME="${HF_HOME:-build/tts/hf_cache}"
export UV_CACHE_DIR="${UV_CACHE_DIR:-build/tts/uv_cache}"
export UV_PYTHON_INSTALL_DIR="${UV_PYTHON_INSTALL_DIR:-build/tts/python}"

if [[ ! -x "$TTS_VENV/bin/python" ]]; then
  uv python install 3.12
  uv venv -p 3.12 "$TTS_VENV"
  VIRTUAL_ENV="$TTS_VENV" uv pip install -r tool/tts/requirements.txt
fi

flutter test tool/tts/speakable_test.dart        # → tool/tts/speakable.json
"$TTS_VENV/bin/python" tool/tts/render.py "$@"   # → assets/audio/
