#!/usr/bin/env python3
"""Appends one release to docs/VERSIONS.md: sizes from the release APK,
the test count, the content version and the commits since the previous
tag, grouped by area. Called by tool/release.sh after the APK is built;
kept for the final performance report.

    python3 tool/release_log.py VERSION APK TESTS SKIPPED [--dry-run]
"""
import json
import subprocess
import sys
import zipfile
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / "docs" / "VERSIONS.md"
HEADER = """# Versions

One row per release, appended by `tool/release.sh` (through
`tool/release_log.py`). Sizes are from the arm64 release APK attached to
the GitHub release; "Audio" is the uncompressed Stufe-voice clips inside
it. Kept for the final performance report; per-change measurements are in
`docs/PERF_LOG.md`.

| Version | Date | Tag commit | APK | libapp.so | Audio | Content | Tests | Commits |
|---|---|---|---|---|---|---|---|---|
"""


def git(*args: str) -> str:
    return subprocess.run(["git", *args], cwd=ROOT, check=True,
                          capture_output=True, text=True).stdout.strip()


def mb(n: int) -> str:
    return f"{n / 1e6:.2f} MB"


def main() -> None:
    args = [a for a in sys.argv[1:] if a != "--dry-run"]
    if len(args) != 4:
        sys.exit(__doc__)
    version, apk, tests, skipped = args
    tag = f"v{version}"
    with zipfile.ZipFile(apk) as z:
        infos = z.infolist()
    libapp = sum(i.file_size for i in infos if i.filename.endswith("/libapp.so"))
    audio = sum(i.file_size for i in infos
                if "/assets/audio/" in i.filename and i.filename.endswith(".ogg"))
    content = json.loads(git("show", f"{tag}:assets/content/course.json"))
    tags = git("tag", "--list", "v*", "--sort=v:refname").split()
    older = tags[:tags.index(tag)]
    previous = older[-1] if older else None
    span = f"{previous}..{tag}" if previous else tag
    subjects = git("log", "--format=%s", span).splitlines()
    areas = Counter(s.split(":", 1)[0] for s in subjects if ":" in s)
    commit = git("rev-list", "-n", "1", tag)[:7]

    day = git("log", "-1", "--format=%cs", tag)
    row = (f"| {version} | {day} | `{commit}` | "
           f"{mb(Path(apk).stat().st_size)} | {mb(libapp)} | {mb(audio)} | "
           f"{content['contentVersion']} | {tests} pass, {skipped} skipped | "
           f"{len(subjects)} |")
    section = (f"\n## {version}\n\n"
               + ", ".join(f"{a} {n}" for a, n in areas.most_common()) + "\n\n"
               + "".join(f"- {s}\n" for s in subjects))
    if "--dry-run" in sys.argv:
        print(row + "\n" + section)
        return
    text = LOG.read_text() if LOG.exists() else HEADER
    head, _, details = text.partition("\n## ")
    head = head.rstrip("\n") + "\n" + row + "\n"
    LOG.write_text(head + section + ("\n## " + details if details else ""))
    print(f"Logged {version} in {LOG.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
