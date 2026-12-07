# AI development system

Stufe is built with human direction and review, using AI agents as
development tools. The agents are not part of the released app: Stufe remains
offline-first and contains no generative-AI feature yet. Stufe Plus, an
optional paid AI tutor whose key lives only on the server, is planned
(`docs/VISION.md` §3); it is a product feature, separate from these tools.

## Standard workspace

Every Claude Code session follows the project rules in `CLAUDE.md` and starts
with the `stufe-session` skill. The standard workspace is:

- **cmux** runs Claude Code, a shell and the Android emulator together; the
  checked-in commands are in `.cmux/cmux.json`.
- **Linear MCP** organises work. GitHub issues remain the public record, and
  their matching Linear issues use the GitHub number in the title.
- **Playwright MCP** tests web work such as Stufe Studio. Flutter screens are
  tested with Flutter tests and the Android emulator, not Playwright.
- **Claude Code** implements and verifies work using the repository rules,
  path-specific rules, skills, hooks and subagents under `.claude/`.
- **Greptile** provides an additional AI review when a PR to `main` opens,
  using `.greptile/config.json`. It supplements CI, Claude review and Yavor's
  approval; it does not replace them.

The system has no paid-tool dependency. Mobbin MCP, fal and Higgsfield are not
used because they require payment. Design evidence is kept in
`docs/research/`. Custom raster art uses the `stufe-assets` skill and local
FLUX.1-schnell through `mflux`; generated drafts must be reviewed by Yavor
before they can ship.

## Session contract

At the start of a session, Claude reads the handoff and plan, checks the
current branch and working tree, and connects the task to its GitHub/Linear
record. It loads only the specialist skills relevant to the task. Before a PR
or commit it runs the `stufe-gates` skill; at the end it uses `stufe-handoff`
when status or documentation changed.

Claude's Stop hook exports its redacted prompts, replies, changed files and
session metadata to `docs/noit/ai/`. Work performed in another agent is added
there manually. This makes AI assistance auditable for the НОИТ declaration;
git history remains the source of truth for shipped changes.

## Attribution of the latest development batch

Gemini in Google Antigravity performed the final branch integration for the
latest development batch on 2026-12-02, including merge commits `dde6a24` and
`58503c8`. The current HEAD, `dd10359`, is a later documentation and AI-log
sync co-authored with Claude, so it must not be attributed to Gemini.

The detailed tool decisions and free-tier constraints are recorded in
`docs/DECISIONS.md` under “Tools around Claude Code”.
