"""Checks .claude/hooks/contract.py with sample hook payloads.

Run from anywhere in the repo: python3 .claude/hooks/test_contract.py
Each case runs in a fresh temporary project folder, so no real markers
are touched.
"""
import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path

SCRIPT = Path(__file__).resolve().parent / "contract.py"
failures = 0
# No GIT_* or global config: under a git hook they would point at the real repo.
CLEAN_ENV = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
CLEAN_ENV["GIT_CONFIG_GLOBAL"] = os.devnull


def run(cmd: str, payload, project: Path, extra_env=None) -> subprocess.CompletedProcess:
    env = {k: v for k, v in CLEAN_ENV.items() if k not in ("GITHUB_ACTIONS", "CMUX_WORKSPACE_ID")}
    env["CLAUDE_PROJECT_DIR"] = str(project)
    env.update(extra_env or {})
    data = payload if isinstance(payload, str) else json.dumps(payload)
    return subprocess.run(
        [sys.executable, str(SCRIPT), cmd], input=data, capture_output=True, text=True, env=env,
    )


def check(name: str, ok: bool) -> None:
    global failures
    print(("ok   " if ok else "FAIL ") + name)
    failures += 0 if ok else 1


def edit(path: str, session="s1", **extra) -> dict:
    return {"session_id": session, "tool_name": "Edit", "tool_input": {"file_path": path}, **extra}


with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp).resolve()
    inside = str(root / "lib" / "main.dart")

    # The edit gate
    check("edit in repo before the skill is blocked", run("pre-edit", edit(inside), root).returncode == 2)
    check("relative path in repo is blocked", run("pre-edit", edit("docs/x.md"), root).returncode == 2)
    check("edit outside the repo passes", run("pre-edit", edit("/tmp/elsewhere/notes.md"), root).returncode == 0)
    check("a subagent of an unstarted session is blocked", run("pre-edit", edit(inside, agent_id="a1"), root).returncode == 2)
    check("no session id fails open", run("pre-edit", {"tool_name": "Edit", "tool_input": {"file_path": inside}}, root).returncode == 0)
    check("GitHub Actions passes", run("pre-edit", edit(inside), root, {"GITHUB_ACTIONS": "true"}).returncode == 0)
    check("bad JSON fails open", run("pre-edit", "not json", root).returncode == 0)

    # Marking the session
    run("skill", {"session_id": "s1", "tool_name": "Skill", "tool_input": {"skill": "stufe-gates"}}, root)
    check("another skill does not unlock", run("pre-edit", edit(inside), root).returncode == 2)
    run("skill", {"session_id": "s1", "tool_name": "Skill", "tool_input": {"skill": "stufe-session"}}, root)
    check("stufe-session unlocks its session", run("pre-edit", edit(inside), root).returncode == 0)
    check("other sessions stay locked", run("pre-edit", edit(inside, session="s2"), root).returncode == 2)
    check("a subagent of a started session passes", run("pre-edit", edit(inside, agent_id="a1"), root).returncode == 0)
    run("skill", {"session_id": "s7", "tool_name": "Skill", "tool_input": {"skill": "stufe-session"}, "tool_response": {"is_error": True}}, root)
    check("a failed stufe-session does not unlock", run("pre-edit", edit(inside, session="s7"), root).returncode == 2)
    run("prompt", {"session_id": "s3", "prompt": "/stufe-session then fix #12"}, root)
    check("typing /stufe-session unlocks", run("pre-edit", edit(inside, session="s3"), root).returncode == 0)
    run("prompt", {"session_id": "s6", "prompt": "/stufe-session"}, root)
    check("a bare /stufe-session unlocks", run("pre-edit", edit(inside, session="s6"), root).returncode == 0)
    for i, near in enumerate(["/stufe-sessions", "/stufe-session-foo"]):
        run("prompt", {"session_id": f"n{i}", "prompt": near}, root)
        check(f"{near} does not unlock", run("pre-edit", edit(inside, session=f"n{i}"), root).returncode == 2)
    run("prompt", {"session_id": "s4", "prompt": "please run /stufe-session"}, root)
    check("a mention mid-prompt does not unlock", run("pre-edit", edit(inside, session="s4"), root).returncode == 2)
    notebook = {"session_id": "s5", "tool_name": "NotebookEdit", "tool_input": {"notebook_path": inside}}
    check("notebook edits are gated too", run("pre-edit", notebook, root).returncode == 2)

    # Paid tools
    for tool, blocked in [
        ("mcp__a7982dda-131d-492f-988b-fdbe002a1c31__generate_image", True),
        ("mcp__a7982dda-131d-492f-988b-fdbe002a1c31__generate_video_batch", True),
        ("mcp__claude_ai_Higgdfield_AI__balance", True),
        ("mcp__a7982dda-131d-492f-988b-fdbe002a1c31__ai_influencer_generate", True),
        ("mcp__a7982dda-131d-492f-988b-fdbe002a1c31__balance", True),
        ("mcp__mobbin__search_screens", False),
        ("mcp__pablooo__search-screenshots", False),
        ("mcp__fal__run", True),
        ("mcp__b1ba__generate_ai_gateway_image", True),
        ("mcp__linear__save_issue", False),
        ("mcp__playwright__browser_navigate", False),
        ("mcp__fallback__generate_route", False),
        ("mcp__vercel__generate_route", False),
    ]:
        code = run("paid-tool", {"session_id": "s1", "tool_name": tool}, root).returncode
        check(f"{tool} {'blocked' if blocked else 'allowed'}", code == (2 if blocked else 0))

    # Session start
    out = run("session-start", {"session_id": "s9"}, root)
    check("session start prints the contract", out.returncode == 0 and "stufe-session" in out.stdout)
    check("session start reports missing cmux", "not running inside cmux" in out.stdout)
    sessions = root / ".claude" / "state" / "sessions"
    stale = sessions / "old"
    stale.write_text("x")
    os.utime(stale, (0, 0))
    (sessions / "dangling").symlink_to(root / "missing")
    out = run("session-start", {"session_id": "s9"}, root)
    check("stale and broken markers do not hide the contract", out.returncode == 0 and "stufe-session" in out.stdout)
    check("a stale marker is pruned", not stale.exists())
    quiet = run("session-start", {"session_id": "s9"}, root, {"GITHUB_ACTIONS": "true"})
    check("session start is silent in GitHub Actions", quiet.stdout == "")

with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp).resolve()
    repo, tree = root / "repo", root / "tree"

    def git(*args: str) -> None:
        subprocess.run(["git", *args], cwd=repo, env=CLEAN_ENV, check=True, capture_output=True)

    repo.mkdir()
    git("init", "-q")
    git("-c", "user.name=t", "-c", "user.email=t@t", "commit", "-q", "--allow-empty", "-m", "x")
    git("worktree", "add", "-q", "--detach", str(tree))

    def warned(project: Path) -> bool:
        return "git hooks are not installed" in run("session-start", {"session_id": "s9"}, project).stdout

    check("unset hooksPath is reported", warned(repo))
    git("config", "core.hooksPath", "tool/githooks")
    check("relative hooksPath is accepted", not warned(repo) and not warned(tree))
    git("config", "core.hooksPath", str(repo / "tool" / "githooks"))
    check("the main checkout's absolute hooksPath is accepted", not warned(repo) and not warned(tree))
    git("config", "core.hooksPath", str(root / "other" / "tool" / "githooks"))
    check("another folder's tool/githooks is reported", warned(repo) and warned(tree))

print(f"{failures} failure(s)")
sys.exit(1 if failures else 0)
