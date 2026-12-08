#!/usr/bin/env python3
"""Check Markdown links and the НОИТ compliance IDs.

1. Every relative link in tracked Markdown files points at a file or
   folder that exists (anchors and web links are not checked).
2. Every E-nn, R-… and A-… id used in docs/compliance/ is defined in its
   matrix, so a row never cites evidence that does not exist.

Usage: python3 tool/ci/check_docs.py [repo-root]   (exit 1 on problems)
Self-test: python3 tool/ci/check_docs.py --self-test
"""
import re
import subprocess
import sys
from pathlib import Path

LINK = re.compile(r"\[[^\]]*\]\(([^)\s]+)\)")
DEFINED = re.compile(r"^\| ((?:E|R|A|REC|ENG|Q)-[A-Z0-9-]+) \|", re.M)
USED = re.compile(r"\b((?:E-\d{2}|R-[A-Z0-9]+-\d{2}|A-(?:IV2-)?\d+))\b")


def broken_links(root: Path, md: Path, text: str) -> list[str]:
    out = []
    for target in LINK.findall(text):
        if re.match(r"^[a-z]+:", target) or target.startswith("#"):
            continue
        path = target.split("#", 1)[0]
        if path and not (md.parent / path).exists():
            out.append(f"{md.relative_to(root)}: broken link {target}")
    return out


def unknown_ids(texts: dict[str, str]) -> list[str]:
    defined = {i for t in texts.values() for i in DEFINED.findall(t)}
    out = []
    for name, text in texts.items():
        for used in sorted(set(USED.findall(text)) - defined):
            out.append(f"docs/compliance/{name}: {used} is used but never defined")
    return out


def main(root: Path) -> int:
    files = subprocess.run(
        ["git", "-C", str(root), "ls-files", "-z", "*.md"],
        capture_output=True, text=True, check=True,
    ).stdout.split("\0")
    files = [f for f in files if f]
    problems = []
    for rel in files:
        md = root / rel
        # Verbatim AI session records (Приложение 5 evidence) are never edited.
        if md.exists() and not rel.startswith("docs/noit/ai/"):
            problems += broken_links(root, md, md.read_text(encoding="utf-8"))
    comp = root / "docs" / "compliance"
    if comp.is_dir():
        texts = {p.name: p.read_text(encoding="utf-8") for p in comp.glob("*.md")}
        problems += unknown_ids(texts)
    print("\n".join(problems) or f"OK: {len(files)} Markdown files, links and ids")
    return 1 if problems else 0


def self_test() -> None:
    texts = {
        "a.md": "| E-01 | x |\n| R-DQ-01 | y |\nsee E-01, R-DQ-01, E-02 and A-IV2-1\n",
    }
    assert unknown_ids(texts) == [
        "docs/compliance/a.md: A-IV2-1 is used but never defined",
        "docs/compliance/a.md: E-02 is used but never defined",
    ], unknown_ids(texts)
    root = Path(__file__).resolve().parents[2]
    readme = root / "README.md"
    assert broken_links(root, readme, "[ok](LICENSE) [web](https://x.y) [a](#b)") == []
    assert broken_links(root, readme, "[bad](no/such/file.md)") == [
        "README.md: broken link no/such/file.md"
    ]
    print("self-test OK")


if __name__ == "__main__":
    if sys.argv[1:] == ["--self-test"]:
        self_test()
    else:
        sys.exit(main(Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()))
