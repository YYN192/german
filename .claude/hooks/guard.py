#!/usr/bin/env python3
"""PreToolUse guard for Bash commands in Stufe (`.claude/settings.json`).

Blocks, for everyone:
  - `flutter drive` / `flutter test integration_test` without an emulator
    device (they uninstall the app and delete its study progress),
  - uninstalling or clearing `dev.yyn192.stufe` (the `.perf` app is fine),
  - commands that touch the signing files (`key.properties`, `*.jks`,
    `*.keystore`) or `.env` files,
  - force pushes to `main`.
Blocks, unless this checkout belongs to the maintainer:
  - pushes to `main`, `tool/release.sh`, `--no-verify`.

The maintainer is marked by a gitignored file `.claude/maintainer.local`
or `STUFE_MAINTAINER=1` in the environment. Exit 2 blocks the call and
shows stderr to Claude; anything else lets it through.
"""
import json
import os
import re
import shlex
import subprocess
import sys

SEGMENT_SPLIT = re.compile(r"&&|\|\||;|\||\n")


def block(reason: str) -> None:
    print(f"Blocked by .claude/hooks/guard.py: {reason}", file=sys.stderr)
    sys.exit(2)


def is_maintainer(project_dir: str) -> bool:
    if os.environ.get("STUFE_MAINTAINER") == "1":
        return True
    return os.path.exists(os.path.join(project_dir, ".claude", "maintainer.local"))


def current_branch(cwd: str) -> str:
    try:
        out = subprocess.run(
            ["git", "-C", cwd, "rev-parse", "--abbrev-ref", "HEAD"],
            capture_output=True, text=True, timeout=5,
        )
        return out.stdout.strip()
    except (OSError, subprocess.SubprocessError):
        return ""


def check_device_runs(segment: str) -> None:
    runs_on_device = "flutter drive" in segment or (
        re.search(r"\bflutter\s+test\b", segment) and "integration_test" in segment
    )
    if not runs_on_device:
        return
    if re.search(r"(?:-d|--device-id)[ =]emulator-\d+", segment):
        return
    block(
        "integration tests and `flutter drive` uninstall the app when they "
        "finish. Run them on the emulator only, with `-d emulator-5554`."
    )


def check_app_data(segment: str) -> None:
    if re.search(
        r"\b(?:uninstall|pm\s+clear|pm\s+uninstall)\b(?:\s+-\w+)*\s+dev\.yyn192\.stufe(?![\w.])",
        segment,
    ):
        block(
            "this would delete Stufe and its study progress. Only the benchmark "
            "app `dev.yyn192.stufe.perf` may be removed."
        )


def check_secrets(word: str) -> None:
    if re.search(r"key\.properties$|\.jks$|\.keystore$|(?:^|/)\.env(?:\.\w+)?$", word):
        block(
            "signing files and .env files are never read or printed in a "
            "session. Ask Yavor to run this himself."
        )


def check_push(segment: str, cwd: str, maintainer: bool) -> None:
    match = re.search(r"\bgit\s+(?:-C\s+\S+\s+)?push\b(.*)", segment)
    if not match:
        return
    try:
        words = shlex.split(match.group(1))
    except ValueError:
        words = match.group(1).split()
    flags = [w for w in words if w.startswith("-")]
    positional = [w for w in words if not w.startswith("-")]
    refspecs = positional[1:]  # the first positional is the remote
    if refspecs:
        targets_main = any(
            re.search(r"(?:^\+?|:)(?:refs/heads/)?(?:main|master)$", r) for r in refspecs
        )
    else:
        # `git push` / `git push origin` push the current branch.
        targets_main = current_branch(cwd) in ("main", "master")
    if "--all" in flags or "--mirror" in flags:
        targets_main = True
    forced = any(
        f in ("-f", "--force") or f.startswith("--force-with-lease") for f in flags
    ) or any(r.startswith("+") for r in refspecs)
    if targets_main and forced:
        block("force pushes to main are never allowed.")
    if targets_main and not maintainer:
        block(
            "only Yavor pushes to main. Push your branch "
            "(`git push -u origin HEAD`) and open a pull request."
        )


HEREDOC = re.compile(r"<<-?\s*(['\"]?)(\w+)\1[^\n]*\n.*?\n\s*\2\s*(?:\n|$)", re.S)
WRAPPERS = {"sudo", "time", "exec", "env", "nohup", "command", "bash", "sh", "zsh", "python3"}


def program(words: list[str]) -> tuple[str, list[str]]:
    """The program a segment runs and its arguments, past `X=1` and wrappers."""
    i = 0
    while i < len(words) and (re.match(r"^\w+=", words[i]) or words[i] in WRAPPERS):
        i += 1
    if i >= len(words):
        return "", []
    return words[i], words[i + 1:]


def main() -> None:
    try:
        data = json.load(sys.stdin)
    except json.JSONDecodeError:
        return
    if data.get("tool_name") != "Bash":
        return
    command = (data.get("tool_input") or {}).get("command") or ""
    cwd = data.get("cwd") or os.getcwd()
    project_dir = os.environ.get("CLAUDE_PROJECT_DIR") or cwd
    maintainer = is_maintainer(project_dir)

    # Text fed to a command through a heredoc is data, not a command.
    command = HEREDOC.sub("\n", command)
    for segment in SEGMENT_SPLIT.split(command):
        segment = segment.strip()
        try:
            words = shlex.split(segment)
        except ValueError:
            words = segment.split()
        prog, args = program(words)
        if not prog:
            continue
        name = os.path.basename(prog)
        if name == "flutter":
            check_device_runs(" ".join(words))
        elif name == "adb":
            check_app_data(" ".join(words))
        elif name == "git":
            check_push(segment, cwd, maintainer)
            if not maintainer and "--no-verify" in args:
                block("git hooks are not skipped; fix what the hook reports instead.")
        if not maintainer and prog.endswith("tool/release.sh"):
            block("releases are signed with Yavor's key on his Mac; only he runs tool/release.sh.")
        # Path-like arguments only, so a commit message that mentions a
        # file name is not a read of it.
        for word in [prog, *args]:
            if " " not in word:
                check_secrets(word)


if __name__ == "__main__":
    main()
