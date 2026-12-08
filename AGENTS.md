# Instructions for AI coding agents

This file is for every agent that is not Claude Code (Gemini in
Antigravity, Codex, Cursor, Copilot and others). Claude Code reads
`CLAUDE.md`, and its hooks enforce the same contract.

1. Read `CLAUDE.md` (project rules, hard rules, commands) and
   `docs/AI_SYSTEM.md` (the workflow and which tools to use) before
   changing anything. They apply to you in full.
2. Work from an issue: the GitHub issue `#N` is the record, and its
   Linear twin (team SHA, title starting with `#N`) organises the work.
   Use a Linear MCP or integration if you have one; otherwise say so in
   the PR.
3. Branch from `main` as `area/short-description`. Never push to `main`.
4. Before committing, run the three gates: `dart format
   --set-exit-if-changed lib test integration_test test_driver tool`,
   `flutter analyze --fatal-infos`, `flutter test`. Install the git hooks
   once: `bash tool/githooks/install.sh`. Never skip them.
5. Test web pages with Playwright; test the app with `flutter test` and
   the emulator (`-d emulator-5554`), using the Dart and Flutter MCP
   (`dart mcp-server`) to inspect the running app if you have it. Never run `flutter drive` or
   integration tests on a phone.
6. Make images only with local FLUX.1-schnell as described in
   `.claude/skills/stufe-assets/SKILL.md`. For design references use
   the free Pablooo MCP (`https://mcp.pablooo.club`) and `docs/research/`.
   Do not use paid tools (Higgsfield, fal, Mobbin).
7. The PR body needs `Closes #N` and `Linear: SHA-N`; CI ("PR links")
   checks it. Record your session in `docs/noit/ai/` and
   `docs/noit/ai-declaration.md`, since only Claude Code is logged
   automatically.
