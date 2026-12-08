"""CI "PR links": the PR body must link its GitHub issue and, for Yavor's
PRs, the Linear twin. Usage: PR_BODY=... PR_AUTHOR=... python3 pr_links.py"""
import os
import re
import sys

ISSUE = re.compile(r"\b(close[sd]?|fix(e[sd])?|resolve[sd]?|refs?):? #\d+", re.I)
LINEAR = re.compile(r"\bSHA-\d+\b")
MAINTAINER = "YYN192"


def check(body: str, author: str) -> tuple[list[str], list[str]]:
    """Return (errors, warnings)."""
    if author.startswith("dependabot"):
        return [], []
    clean = re.sub(r"<!--.*?-->", "", body, flags=re.S)  # template examples
    errors, warnings = [], []
    if not ISSUE.search(clean):
        errors.append("The PR body needs 'Closes #N' (or 'Refs #N') for its GitHub issue. See CONTRIBUTING.md.")
    if not LINEAR.search(clean):
        if author == MAINTAINER:
            errors.append("The PR body needs the Linear key of the issue's twin (SHA-N). See docs/AI_SYSTEM.md.")
        else:  # Viktor and bots such as claude[bot]: Yavor adds the twin
            warnings.append("No Linear key (SHA-N) in the PR body; Yavor adds the Linear twin.")
    return errors, warnings


if __name__ == "__main__":
    errs, warns = check(os.environ.get("PR_BODY", ""), os.environ.get("PR_AUTHOR", ""))
    for w in warns:
        print(f"::warning::{w}")
    for e in errs:
        print(f"::error::{e}")
    sys.exit(1 if errs else 0)
