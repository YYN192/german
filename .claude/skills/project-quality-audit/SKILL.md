---
name: project-quality-audit
description: A repeatable whole-project audit of Stufe — gates, architecture rules, security, tests, documentation, НОИТ compliance and its evidence — with a ranked report of what is broken or missing. Use when asked to "audit the project", "check the whole project", "how healthy is the repo", "what is missing before the deadline", "run the quality audit", before a НОИТ deadline or release, or after a large merge. It records fresh gate results; it does not fix code or award НОИТ points (noit-grader skill). Not for just running the gates (stufe-gates) or checking one change against the regulation (noit-compliance).
---

# Whole-project quality audit

One pass over everything a juror or reviewer could fault, with proof
for each finding. Read-only apart from the gate-results table in
`docs/compliance/evidence-index.md`. Report problems; do not fix them in
the same pass unless asked.

Record the starting point first: `git rev-parse --short HEAD`,
`git status --short | wc -l`, today's date. Every result below belongs
to that commit.

## The checks

Run each, capture the real output, and mark it PASS, FAIL or NOT RUN
(with the reason). A check you did not run is NOT RUN, never PASS.

1. **Gates** (the `stufe-gates` skill): format, `flutter analyze
   --fatal-infos`, `flutter test --coverage`. Add a row to "Gate
   results" in `evidence-index.md` with date, commit and counts; if a
   row for the same commit exists, replace it instead of adding one.
2. **Architecture** (`.claude/rules/dart-code.md`):
   - `grep -rlE "package:flutter/|package:drift" lib/features/*/domain` → must be empty;
   - `grep -rl "package:fsrs" lib | grep -v features/srs` → must be empty;
   - `grep -rl "package:stufe/features/" lib/core` → each hit contradicts
     the README claim that `core/` depends on no feature;
   - repositories return `Result`: for each `grep -rn "throw " lib/features/*/data`
     hit, find the `catch` that turns it into `Err`. `on Exception` does
     not catch an `Error` such as `ArgumentError`.
3. **Security** (`docs/security.md`, `.claude/rules/security.md`):
   - no secrets in tracked files (`gitleaks detect --no-banner` if
     installed, else NOT RUN; CI's `security.yml` runs it on every PR);
   - release APK has no `INTERNET` permission before C2
     (`bash tool/ci/check_release_apk.sh <apk>` if a release APK exists);
   - every direct dependency in `pubspec.yaml` appears in
     `docs/third-party-resources.md`, and those added since the previous
     "Gate results" row have a DECISIONS entry
     (`git log -p --since=<that date> -- pubspec.yaml`).
4. **Tests**: count and skips from step 1; coverage with
   `python3 tool/ci/coverage_summary.py coverage/lcov.info`; `lib/` files
   changed in the last 30 days
   (`git log --since=30.days --name-only --format= -- lib | sort -u`)
   whose base name no test file imports or mentions.
5. **Documentation**: `python3 tool/ci/check_docs.py` (links and
   compliance ids). For README, `docs/architecture.md`,
   `docs/installation.md` and `docs/user-guide.md`, check three concrete
   claims each (a count, a path, a command or a version) against the
   code.
6. **НОИТ compliance**: in `docs/compliance/traceability-matrix.md`,
   list every disqualifier row (R-DQ-…) not `Verified` or `Not
   applicable`; every row due within 30 days, taking the dates from
   `.claude/skills/noit-grader/references/schedule.md` (sections R-REG
   and R-DOC); and every evidence entry checked more than 30 days ago.
7. **Score** (only when asked or at a НОИТ gate): the `noit-grader`
   skill.

## The report

Start with one line: commit, date, and PASS/FAIL counts. Then findings,
most severe first: disqualification risks, failing gates, security,
broken architecture rules, missing tests, wrong or stale docs, polish.
Each finding: what is wrong, the evidence (command output or file and
line), why it matters, and the fix or the owner (`needs-yavor` for
decisions only Yavor can make). End with the NOT RUN list.

Offer to save the report as `docs/audits/<date>.md` only if Yavor wants
a record; do not commit it without asking.
