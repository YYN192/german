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
- **Dart and Flutter MCP** (`dart mcp-server`, part of the Flutter SDK)
  connects to the app running on the emulator: after a UI change Claude
  inspects the screen and widget tree, reads runtime errors and hot-reloads.
  It is experimental. Its `pub` tool can add packages; new dependencies
  still need Yavor's approval.
- **Claude Code** implements and verifies work using the repository rules,
  path-specific rules, skills, hooks and subagents under `.claude/`.
- **Greptile** provides an additional AI review when a PR to `main` opens,
  using `.greptile/config.json`. It supplements CI, Claude review and Yavor's
  approval; it does not replace them.

- **Pablooo MCP** (free, no account) supplies design references: real
  screens from shipped apps, searched by app or screen type. Before
  designing or restyling a screen, look up how shipped apps solve it there,
  then check the idea against `docs/research/`.

The system has no paid-tool dependency. Mobbin MCP (needs Mobbin Pro), fal
and Higgsfield are not used because they require payment; Mobbin is not
blocked, so it can be connected if a paid plan ever becomes available.
Design evidence is kept in `docs/research/`. Custom raster art uses the `stufe-assets` skill and local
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

## How the rules are enforced (2026-12-03)

Only some rules can be enforced by software. Each rule below names the
layer that enforces it. "Instruction" means the agent is told, and review
catches misses.

| Rule | Claude Code | Other agents and people |
|---|---|---|
| Start with `stufe-session` | Hook: edits to repo files are blocked until the skill runs in that session | Instruction (`AGENTS.md`) |
| Contract in every session | Hook: SessionStart prints it, plus what the machine lacks (cmux, mflux, git hooks) | Instruction |
| GitHub issue for every PR | CI job "PR links" | CI job "PR links" |
| Linear twin (`SHA-N`) | CI for Yavor's PRs; the Linear MCP is in the contract | CI warning for everyone else, including bot PRs such as `claude[bot]` (Viktor is not in the Linear team yet; Yavor adds the twin) |
| No paid generators (Higgsfield, fal) | Hook: every tool of a server named Higgsfield or fal, every tool of Yavor's Higgsfield connector (by its id), and any MCP tool named like a hosted generator (`generate_image`, `upscale_video`, …) is blocked. A new paid connector under another name is not caught until it is added | Instruction |
| Gates before commit and push | Git hooks (format on commit, tests on push) and CI | Git hooks, if installed, and CI |
| Playwright for web; emulator plus Dart MCP for the app | Instruction (in the session-start contract) | Instruction |
| Design references from Pablooo and `docs/research/` | Instruction (in the session-start contract) | Instruction |
| Run inside cmux | Reported at session start, not blocked | Instruction |

The hooks are `.claude/hooks/contract.py` (tested by `test_contract.py`
in CI) and run only in local Claude Code sessions: in GitHub Actions they
are off, because the `@claude` workflows have no cmux, Linear or mflux.
Any hook error lets the call through, so a broken hook never stops work.
A subagent inherits its parent's start. Nothing here can stop a person
or a non-Claude agent from editing files directly; CI and review are the
backstop. `CI result` is a required check on `main` since 2026-12-14,
though repository admins can bypass it (see `CLAUDE.md`).

## Attribution of the latest development batch

Gemini in Google Antigravity performed the final branch integration for the
latest development batch on 2026-12-02, including merge commits `dde6a24` and
`58503c8`. The current HEAD, `dd10359`, is a later documentation and AI-log
sync co-authored with Claude, so it must not be attributed to Gemini.

The detailed tool decisions and free-tier constraints are recorded in
`docs/DECISIONS.md` under “Tools around Claude Code”.
