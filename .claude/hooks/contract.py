#!/usr/bin/env python3
"""Session contract hooks for Stufe (`.claude/settings.json`).

One script, one subcommand per hook event:

  session-start  SessionStart: prints the contract and what this machine
                 is missing (cmux, mflux, git hooks) into Claude's context.
  prompt         UserPromptSubmit: a prompt starting `/stufe-session`
                 marks the session as started.
  skill          PostToolUse on Skill: running `stufe-session` marks the
                 session as started.
  pre-edit       PreToolUse on Edit|Write|NotebookEdit: blocks edits to
                 files in the repo until the session is marked.
  paid-tool      PreToolUse on MCP tools: blocks paid generation tools
                 (Higgsfield, fal and the like) by tool name.

Markers live in the gitignored `.claude/state/sessions/`. In GitHub
Actions (`GITHUB_ACTIONS`) every check is off: the @claude workflows have
no cmux, Linear or mflux. Exit 2 blocks a call and shows stderr to Claude.
Any unexpected error lets the call through: this guards against skipped
steps, it is not a sandbox.
"""
from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path

SKILL = "stufe-session"
MARKER_DAYS = 14
# Hosted generators that cost credits. Local art goes through `mflux`.
PAID_TOOL = re.compile(
    r"^mcp__[^_].*?__("
    r"generate_(image|video|audio|3d)(_batch)?"
    r"|upscale_(image|video)|outpaint_image|remove_background"
    r"|gpu_(generate|rent|job_start|rental_generate)"
    r"|generate_ai_gateway_image"
    r")$"
)
# Matched against the server part of `mcp__<server>__<tool>`, as a word.
PAID_SERVER = re.compile(r"(^|[_-])(fal|higgsfield|higgdfield)([_-]|$)", re.I)
# The desktop app names claude.ai connectors by id, not name. This is
# Yavor's Higgsfield connector; the CLI's name for it is caught above.
PAID_CONNECTORS = {"a7982dda-131d-492f-988b-fdbe002a1c31"}

CONTRACT = """\
Stufe session contract (docs/AI_SYSTEM.md). Enforced by .claude/hooks/contract.py:
1. Run the `stufe-session` skill before editing any file in this repo; edits are blocked until you do.
2. Every task has a GitHub issue (the record, `Closes #N`) and a Linear twin in team SHA whose title starts with `#N`. Use the Linear MCP to find or create it, move it to In Progress when you start and to Done when the PR merges, and comment what changed. If Linear tools are missing, say so once and continue from GitHub.
3. PRs need `Closes #N` and the Linear key (`SHA-N`) in the body; CI job "PR links" checks it (the key is an error on Yavor's PRs, a warning on others).
4. Web surfaces (Stufe Studio, any page) are checked with the Playwright MCP. The Flutter app is checked with flutter test and on the emulator (-d emulator-5554) through the Dart MCP (`dart`): connect with `dtd`, then after a UI change inspect the screen with `widget_inspector` and check `get_runtime_errors`. Never use the Dart MCP `pub` tool to add packages without Yavor's approval.
5. Design references come from the Pablooo MCP (free real app screens) and docs/research/. Custom images only through the `stufe-assets` skill (local FLUX). Paid generators (Higgsfield, fal) are blocked.
6. Before a commit or PR run `stufe-gates`; after status or setup changes run `stufe-handoff`."""


def project_dir() -> Path:
    return Path(os.environ.get("CLAUDE_PROJECT_DIR") or os.getcwd()).resolve()


def marker(session_id: str) -> Path:
    safe = re.sub(r"[^A-Za-z0-9_.-]", "_", session_id)
    return project_dir() / ".claude" / "state" / "sessions" / safe


def mark(payload: dict) -> None:
    session = str(payload.get("session_id") or "")
    if not session:
        return  # no id: a shared marker would unlock every id-less session
    path = marker(session)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(time.strftime("%Y-%m-%dT%H:%M:%S"))


def prune_markers() -> None:
    folder = project_dir() / ".claude" / "state" / "sessions"
    cutoff = time.time() - MARKER_DAYS * 86400
    for f in folder.glob("*") if folder.is_dir() else []:
        try:
            if f.stat().st_mtime < cutoff:
                f.unlink()
        except OSError:
            pass  # removed by a parallel session, or unreadable: skip it


def git(*args: str) -> str:
    try:
        return subprocess.run(
            ["git", *args], capture_output=True, text=True,
            cwd=project_dir(), timeout=5,
        ).stdout.strip()
    except (OSError, subprocess.SubprocessError):
        return ""


def hooks_active() -> bool:
    """core.hooksPath is tool/githooks of this checkout or of the main one
    (a Claude Code worktree overrides it with the latter's absolute path)."""
    hooks = git("config", "core.hooksPath")
    if not hooks:
        return False
    roots = [project_dir()]
    common = git("rev-parse", "--path-format=absolute", "--git-common-dir")
    if common:
        roots.append(Path(common).parent)
    return (project_dir() / hooks).resolve() in [(r / "tool" / "githooks").resolve() for r in roots]


def machine_gaps() -> list[str]:
    gaps = []
    if not os.environ.get("CMUX_WORKSPACE_ID"):
        gaps.append("not running inside cmux (run the 'Stufe: workspace' command there when you can)")
    if not shutil.which("mflux-generate"):
        gaps.append("mflux is not installed, so `stufe-assets` cannot generate (ask Yavor: `uv tool install mflux`)")
    if not hooks_active():
        gaps.append("git hooks are not installed (run `bash tool/githooks/install.sh`)")
    return gaps


def session_start(payload: dict) -> int:
    print(CONTRACT)
    prune_markers()
    gaps = machine_gaps()
    if gaps:
        print("This machine: " + "; ".join(gaps) + ". Report these to the user once; they do not block work.")
    return 0


def prompt(payload: dict) -> int:
    if re.match(r"/" + SKILL + r"(\s|$)", str(payload.get("prompt", "")).lstrip()):
        mark(payload)
    return 0


def skill(payload: dict) -> int:
    name = str((payload.get("tool_input") or {}).get("skill", ""))
    response = payload.get("tool_response")
    failed = isinstance(response, dict) and (response.get("is_error") or response.get("error"))
    if (name == SKILL or name.endswith(":" + SKILL)) and not failed:
        mark(payload)
    return 0


def pre_edit(payload: dict) -> int:
    # A subagent's payload carries its parent's session_id, so it passes
    # only if the parent ran the skill.
    session = str(payload.get("session_id") or "")
    if not session:
        return 0  # fail open: without an id the edit cannot be tied to a session
    tool_input = payload.get("tool_input") or {}
    raw = tool_input.get("file_path") or tool_input.get("notebook_path")
    if not raw:
        return 0
    root = project_dir()
    target = Path(raw)
    target = (target if target.is_absolute() else root / target).resolve()
    if root not in target.parents:
        return 0  # memory, scratchpad, ~/.claude: not the repo
    if marker(session).exists():
        return 0
    print(
        "Blocked by the Stufe session contract: run the `stufe-session` skill "
        "first (Skill tool, or the user types /stufe-session), then retry "
        "this edit. See docs/AI_SYSTEM.md.",
        file=sys.stderr,
    )
    return 2


def paid_tool(payload: dict) -> int:
    name = str(payload.get("tool_name", ""))
    parts = name.split("__")
    server = parts[1] if len(parts) > 2 else ""
    if PAID_TOOL.match(name) or PAID_SERVER.search(server) or server in PAID_CONNECTORS:
        print(
            f"Blocked: {name} is a paid generation service, and Stufe uses "
            "only free tools. Make images with the `stufe-assets` skill "
            "(local FLUX.1-schnell). See docs/DECISIONS.md, "
            "'Tools around Claude Code'.",
            file=sys.stderr,
        )
        return 2
    return 0


HANDLERS = {
    "session-start": session_start,
    "prompt": prompt,
    "skill": skill,
    "pre-edit": pre_edit,
    "paid-tool": paid_tool,
}


def main(argv: list[str]) -> int:
    if os.environ.get("GITHUB_ACTIONS") or len(argv) != 2 or argv[1] not in HANDLERS:
        return 0
    try:
        payload = json.load(sys.stdin)
        return HANDLERS[argv[1]](payload if isinstance(payload, dict) else {})
    except Exception:  # fail open: a broken hook must not stop work
        return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
