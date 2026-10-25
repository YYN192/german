---
name: stufe-handoff
description: Bring Stufe's docs up to date at the end of a working session so the next session (yours or a teammate's) can continue. Use when asked to wrap up, hand off, "update the docs", or before ending a long session.
disable-model-invocation: true
---

# End-of-session handoff

Look at what changed (`git log --oneline origin/main..HEAD`, `git status`,
`git diff --stat`) and update only what this session affected:

| If the session… | Update |
|---|---|
| finished or advanced a plan row | `docs/WORKPLAN.md` status and a one-line result |
| made a judgement call or deviated from the brief | a dated entry in `docs/DECISIONS.md` |
| measured anything | `docs/PERF_LOG.md` (date, commit, device, mode, metric, value) |
| changed setup, commands, gotchas or the code map | `docs/HANDOFF.md` |
| changed how content is written | `docs/CONTENT_GUIDE.md` |
| left work unfinished | a GitHub issue (or a comment on the open one) saying exactly where it stopped |

Then report: the commits and PRs of the session, what is unfinished, and
what the next session should start with. Do not commit the doc changes
without asking.
