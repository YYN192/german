#!/usr/bin/env python3
"""PostToolUse: run `dart format` on a Dart file Claude just wrote or edited.

Never blocks: if `dart` is missing or the file is generated, it does nothing.
"""
import json
import shutil
import subprocess
import sys


def main() -> None:
    try:
        data = json.load(sys.stdin)
    except json.JSONDecodeError:
        return
    path = (data.get("tool_input") or {}).get("file_path") or ""
    if not path.endswith(".dart") or path.endswith(".g.dart"):
        return
    dart = shutil.which("dart")
    if dart is None:
        return
    subprocess.run([dart, "format", path], capture_output=True, timeout=60)


if __name__ == "__main__":
    main()
