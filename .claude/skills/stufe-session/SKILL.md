---
name: stufe-session
description: Initialise and coordinate every Claude Code session in the Stufe repository with its cmux, Linear/GitHub, MCP, skill and verification workflow. Use at the beginning of every session before changing files.
---

# Stufe session

Running this skill unlocks file edits for the session: until then the
`contract.py` hook blocks every edit in the repo (`docs/AI_SYSTEM.md`,
"How the rules are enforced").

Keep startup short. Read `docs/HANDOFF.md`, the relevant row in
`docs/WORKPLAN.md`, and `docs/AI_SYSTEM.md`. Check the current branch and
working tree before editing; preserve unrelated changes.

For planned work, find the GitHub issue and its matching Linear issue. GitHub
is the public source of truth; Linear organises the work. If Linear MCP is not
authenticated or available, report that once and continue from GitHub rather
than blocking the task.

Use Playwright MCP only for web surfaces such as Stufe Studio. Use Flutter
tests and the Android emulator for the mobile app; with the app running
(`flutter run -d emulator-5554`), use the Dart MCP (`dtd`, `widget_inspector`,
`get_runtime_errors`) to look at the screen after a UI change. Load only the task-specific
skills listed in `CLAUDE.md`. Before designing or restyling a screen, search
the Pablooo MCP for how shipped apps solve it, then check `docs/research/`.
Use `stufe-assets` for custom raster art and never substitute paid Mobbin,
fal or Higgsfield services.

Before a commit or PR, use `stufe-gates`. When the session changes project
status, setup or decisions, use `stufe-handoff`. The Stop hook records Claude
Code sessions automatically; disclose work done through any other AI tool in
`docs/noit/ai/` and `docs/noit/ai-declaration.md`.
