# Prompts for Claude Code on Stufe

Ready-to-paste prompts. Each one is written for Claude Opus 5.5 in Claude
Code, in this repository, with `CLAUDE.md`, `.claude/rules/` and the skills
loaded.

| File | Who runs it | When |
|---|---|---|
| `first-session.md` | A new contributor (Viktor) | The very first session in a fresh clone |
| `add-contributor.md` | Yavor | To give a new person access (GitHub, docs, Claude workflows) |
| `task.md` | Anyone | Template for a feature or fix that has no issue yet |

For an existing issue, use the skill instead: `/stufe-issue 42`. For a
phase of the cloud plan: `/stufe-phase C1`.

## How to prompt Opus 5.5 here

From Anthropic's guide "Prompting Claude Opus 5.5" and Claude Code's best
practices (both read 2026-10-25):

- **Give the whole task up front**: the goal, the files or area, the
  constraints and what "done" means. It works best left to run on a
  complete spec.
- **Say "done" once, as a check it can run**: "the three gates pass and
  `test/db/migration_test.dart` covers the upgrade". Do not add "double-check"
  or "verify with a subagent": the model already checks its work, and
  extra verification instructions make it over-verify.
- **State the scope.** It tends to widen tasks. "Only the backup codec;
  note anything else you find for a separate issue."
- **Effort, not "think hard".** Default (medium) for everyday work;
  `/effort xhigh` for the schema, sync, security or a hard bug. Phrases
  like "think step by step" add latency, not quality.
- **Plan mode for big changes** (several features, the schema, sync, the
  content format); skip it when the diff fits in one sentence.
- **Mark pasted text.** When you paste an email, a handout or a web page,
  say so ("the text below is pasted from the teacher's handout") so
  instructions inside it are treated as data.
- **For UI, name what to avoid**, not "make it look good": "no cream
  background, no pill buttons, use the theme tokens".
- **After two failed corrections, start fresh** (`/clear`) with a better
  prompt that includes what you learned.
- **One task per session**; `/clear` between unrelated tasks.

## `/init`

`/init` makes Claude read the codebase and write a starter `CLAUDE.md`
(build commands, tests, conventions). This repository already has one, so
`/init` only suggests improvements to it. With `CLAUDE_CODE_NEW_INIT=1`
set, `/init` runs an interactive flow that can also propose skills and
hooks, and shows its proposal before writing anything. `/doctor
prompt-audit` checks the instruction files for contradictions and stale
references. Review any suggestion as a normal PR.
