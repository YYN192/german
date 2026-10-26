---
name: stufe-issue
description: Take a GitHub issue from reading to a pull request in Stufe. Use when asked to work on, fix or implement issue N.
argument-hint: "[issue-number]"
disable-model-invocation: true
---

# Work on issue $ARGUMENTS

1. **Read.** `gh issue view $ARGUMENTS --comments`. Note its labels,
   milestone and "done when". If it is labelled `needs-yavor` or
   `blocked`, say what it waits for and stop.
2. **Orient.** Read the docs the issue touches (CLAUDE.md → "Read before
   working") and the code it names. For several features, the schema,
   sync or the content format, write a short plan first and wait for the
   user to approve it.
3. **Branch.** `git switch main && git pull --ff-only && git switch -c
   <area>/<short-description>`.
4. **Implement** at the scope of the issue. A bug fix starts with a test
   that fails without it. Anything found on the way that is out of scope
   becomes a note for a new issue, not part of this change.
5. **Gates.** Use the `stufe-gates` skill until all three pass.
6. **Record.** DECISIONS for judgement calls, WORKPLAN if a plan row
   changes, PERF_LOG for anything measured, CONTENT_GUIDE or HANDOFF if a
   procedure changed.
7. **Commit.** `Area: what changed` (≤ 72 chars), body says why and ends
   with `Closes #$ARGUMENTS` and the `Co-Authored-By:` line for the model.
8. **Ask before pushing.** Then `git push -u origin HEAD` and
   `gh pr create` with the template filled in (what, why, how it was
   tested, screenshots for UI in light and dark).

End with: the PR link, the gate results, and anything left undone or
unverified (for example "not checked on a phone").
