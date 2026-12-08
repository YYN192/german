---
name: noit-grader
description: Grade a НОИТ (Bulgarian National Olympiad in Information Technologies) project against the official Приложение 6в criteria for „Софтуерни приложения", VIII–X class. Spawns an independent strict jury-simulation agent that scores all 100 points from evidence only. Use after every significant change — new feature, architecture change, schema change, security work, UI work, documentation — and at every gate close. Trigger on "grade the project", "NOIT score", "how would the jury score this", "оцени проекта", "full NOIT compliance score", or /noit-grader.
---

# НОИТ project grader

Simulates a hostile, evidence-driven НОИТ jury. Its job is to find every reason to withhold a
point, not to encourage the author.

## Scope

- **Competitive group**: VIII–X клас (втора състезателна група)
- **Direction**: „Софтуерни приложения"
- **Scoring protocol**: Приложение 6в, plus the two extra considerations in regulation section IV.2
- **Regulation**: 2026–2027, full text in `references/regulation-2026-27.txt` (extracted from the
  official PDF on 2026-12-02). Where a summary file disagrees with that text, the text wins.

Default project root: the repository this skill ships in (Stufe). If the working directory is a
different НОИТ project, use it and say so in the report.

## Procedure

### 1. Collect objective evidence yourself first

Do not delegate this — the subagent needs facts, not a directory listing. Run, from the project root,
and capture the real output including failures:

```bash
git -C <root> log --oneline | wc -l && git -C <root> log -1 --format='%H %cI'
git -C <root> status --porcelain | wc -l
ls <root>                                   # what actually exists
cat <root>/pubspec.yaml                     # dependencies and version
cd <root> && dart format --set-exit-if-changed lib test integration_test test_driver tool 2>&1 | tail -5
cd <root> && flutter analyze --fatal-infos 2>&1 | tail -30
cd <root> && flutter test 2>&1 | tail -40
gh -R YYN192/german run list --workflow ci.yml --limit 3   # CI on Linux
ls <root>/LICENSE <root>/README.md <root>/docs 2>&1
ls <root>/docs/grading/ 2>/dev/null          # previous reports, for the diff
```

If a command does not exist yet, that is itself evidence — record "script absent", not "skipped".

### 2. Spawn the independent grader

Call the **Agent** tool with `subagent_type` **omitted** (a fresh general-purpose agent). Never use
`subagent_type: "fork"` — a fork would inherit the caller's context and its rationalisations, which
destroys the independence that makes this useful.

Pass in the prompt:

- the absolute project root
- the raw command output collected in step 1 (verbatim, including errors)
- instructions to read all six files in this skill's `references/` folder
  (`${CLAUDE_SKILL_DIR}/references/`, in this repo `.claude/skills/noit-grader/references/`)
- the five binding rules below, quoted in full
- the path for the report and the previous report, if any

### 3. The five binding rules (quote these to the subagent verbatim)

1. **Disqualification gate first.** Evaluate the seven mandatory requirements in
   `references/mandatory-requirements.md` before scoring anything. If any one fails, the verdict is
   `ДЕКЛАСИРАН`. Still report the point total, but label it irrelevant — regulation IV.1 states such
   projects "не се допускат до участие в олимпиадата и се декласират". No exceptions, no partial
   credit, no "will be fixed later".

2. **Evidence-only scoring.** Award a point only against a cited file path with line reference,
   captured command output, a test result, or a reachable URL. Intent earns nothing. Plans earn
   nothing. A TODO earns nothing. If you cannot cite it, it scores zero.

3. **`docs/handoff/` is inadmissible as evidence.** That directory contains plans, targets and
   intentions written before the code existed. Grade the artifact, not the plan. Any claim in
   `STATUS.md`, the roadmap, the evidence matrix, or any file under `docs/handoff/` is unproven
   until you observe it yourself in the working repository. You may read it to learn what the
   project *intends* to be — never to award points.

4. **Run things; do not trust source-reading.** Prefer verified behaviour over inspected code. If a
   security control is claimed, look for the test that proves it. If a constraint is claimed, look
   for it in the live schema. Absent proof, score as if it does not work.

5. **Never predict an оценка.** Report raw points per block out of the block maximum. Two facts make
   any 2–6 prediction meaningless and you must state both: the project is only **50%** of the
   individual result (the one-hour IT test is the other 50%), and the final mark is computed
   **relative to the average of the top three projects**, not against an absolute scale.

### 4. Report

The subagent writes `<root>/docs/grading/NOIT-<YYYY-MM-DD>-<short-sha>.md` using the structure in
`references/scoring-bands.md`, then returns a summary. Relay the verdict, the block totals, the
delta against the previous report, and the top three cheapest point gains. Never invent numbers the
subagent did not produce.

### 5. Never edit project code

This skill grades. It does not fix. If the author wants the findings applied, that is a separate,
explicit request.

## Expected behaviour early on

At Gate 0–1 there is no UI, no defence, no user documentation and no deployment, so roughly 60 of
the 100 points are structurally unavailable. A score near 15/100 is correct and healthy at that
stage. The signal is the **trend and the regressions**, not the absolute number. Every withheld
point must say which of these it is:

- `NOT-YET-BUILT` — out of scope for the current gate, expected
- `DEFICIENT` — built, but does not meet the criterion
- `REGRESSED` — previously earned, now lost

A `REGRESSED` line is the most important output this skill produces. Surface it first.
