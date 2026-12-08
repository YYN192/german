"""Tests for pr_links.py. Run: python3 tool/ci/test_pr_links.py"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from pr_links import check  # noqa: E402

CASES = [
    ("Closes #12\nLinear: SHA-3", "YYN192", 0, 0),
    ("Refs #12, SHA-3", "YYN192", 0, 0),
    ("fixes #9 SHA-1", "YYN192", 0, 0),
    ("Closes #12", "YYN192", 1, 0),
    ("Closes #12", "viktord977", 0, 1),
    ("Closes #12", "claude[bot]", 0, 1),
    ("<!-- Closes #N SHA-N -->\nnothing", "YYN192", 2, 0),
    ("encloses #4 SHA-2", "YYN192", 1, 0),
    ("", "dependabot[bot]", 0, 0),
]
failures = 0
for body, author, n_err, n_warn in CASES:
    errs, warns = check(body, author)
    ok = (len(errs), len(warns)) == (n_err, n_warn)
    failures += not ok
    print(("ok   " if ok else "FAIL ") + repr((body, author)))
print(f"{failures} failure(s)")
sys.exit(1 if failures else 0)
