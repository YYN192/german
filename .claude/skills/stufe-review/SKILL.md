---
name: stufe-review
description: Review a Stufe pull request or the current diff against the project's rules. Use when asked to review PR N, review my changes, or before asking Yavor to merge.
argument-hint: "[pr-number, or empty for the current diff]"
context: fork
---

# Review against Stufe's rules

Target: PR $ARGUMENTS (`gh pr diff $ARGUMENTS`, `gh pr view $ARGUMENTS`),
or the current branch against `main` if no number is given
(`git diff main...HEAD`).

Read CLAUDE.md and the `.claude/rules/` files for the paths in the diff.
Report every real problem you find; the author filters. For each: file and
line, what is wrong, why it matters, the fix.

Check in particular:

- correctness and missing tests for changed behaviour;
- `domain/` importing Flutter or drift; repositories throwing instead of
  returning `Result`; logic in widgets;
- German words in Dart; wrong or invented German in content; ids reused,
  deleted, or changed without `rev` / `retired` / `redirects`;
- schema changes without a version bump, an upgrade step and a test;
- the release build requesting `INTERNET` before phase C2; secrets or keys
  in the diff;
- speaking that changes the FSRS schedule; leagues (friend leaderboards
  for account holders are allowed, `docs/VISION.md`), hearts, gems, guilt
  wording, or a streak/XP that breaks BRIEF R10 as amended 2026-12-01;
- docs not updated where CLAUDE.md → "Keeping the record" requires it.

No praise and no style points that `dart format` or the analyzer already
enforce. End with one line: ready, or needs changes.
