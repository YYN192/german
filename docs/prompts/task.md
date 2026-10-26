# Template: a task without an issue

Copy, fill in the brackets, delete what does not apply. For anything
bigger than an afternoon, open an issue first and use `/stufe-issue`.

---

**Goal.** [What the learner or the project gets, in one or two
sentences. Example: "When a backup import fails, the learner sees why and
the app keeps the old data."]

**Where.** [Files, features or screens. Example:
`lib/features/backup/`, Settings → Import backup.]

**Constraints.** Follow `CLAUDE.md` and the rules for the files you
touch. [Anything specific: "no new dependency", "don't change the backup
format", "keep the Today load time; measure it with
`flutter test --tags benchmark --run-skipped test/benchmark`".]

**Scope.** Only this change. If you find something else worth fixing,
list it at the end as a proposed issue instead of changing it.

**Done when.** [A check that can be run. Example: "a test imports a
truncated backup file and expects `ImportFailed` with the message; the
existing backup round-trip tests still pass; the three gates pass".]
Record any judgement call in `docs/DECISIONS.md`.

**Then.** Work on a new branch `[area]/[short-name]` and commit with
`Area: what changed`. Ask me before pushing or opening the PR.

[Optional: Use plan mode first and wait for my approval. / Effort: xhigh.]
