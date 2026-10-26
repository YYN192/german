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

The command is split into words the way the shell would (quotes respected),
then into commands at `;`, `&&`, `||`, `|`, `&` and newlines; `bash -c` /
`sh -c` strings are checked as commands too. Command substitution (`$(...)`,
backticks) and scripts' contents are not inspected: this is a guard
against mistakes, not a sandbox.
"""
from __future__ import annotations

import json
import os
import re
import shlex
import subprocess
import sys

OPERATORS = {";", "&&", "||", "|", "&", ";;", "|&"}
SHELLS = {"bash", "sh", "zsh"}
WRAPPERS = {"sudo", "time", "exec", "env", "nohup", "command", "python3"} | SHELLS
# A heredoc's body (the lines after the opener, up to the delimiter) is
# data; the opener line itself is still a command and stays.
HEREDOC = re.compile(r"(<<-?[ \t]*(['\"]?)(\w+)\2[^\n]*\n)(?:.*?\n)??[ \t]*\3[ \t]*(?=\n|$)", re.S)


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


def commands(text: str) -> list[list[str]]:
    """Shell words of `text`, grouped into one list per command."""
    lexer = shlex.shlex(text.replace("\n", " ; "), posix=True, punctuation_chars=True)
    lexer.whitespace_split = True
    try:
        words = list(lexer)
    except ValueError:  # unbalanced quotes: fall back to plain splitting
        words = text.split()
    groups, current = [], []
    for word in words:
        if word in OPERATORS:
            if current:
                groups.append(current)
            current = []
        else:
            current.append(word)
    if current:
        groups.append(current)
    return groups


def program(words: list[str]) -> tuple[str, list[str], str | None]:
    """The program a command runs, its arguments, and a `sh -c` string if any."""
    i = 0
    while i < len(words) and (re.match(r"^\w+=", words[i]) or words[i] in WRAPPERS):
        if words[i] in SHELLS:
            # `bash -c "…"`, `sh -lc "…"`: the string after the flags is a command.
            j = i + 1
            takes_string = False
            while j < len(words) and words[j].startswith("-"):
                takes_string = takes_string or (
                    not words[j].startswith("--") and "c" in words[j]
                )
                j += 1
            if takes_string:
                return words[i], [], words[j] if j < len(words) else ""
        i += 1
    if i >= len(words):
        return "", [], None
    return words[i], words[i + 1:], None


def check_device_runs(args: list[str]) -> None:
    joined = " ".join(args)
    runs_on_device = (args[:1] == ["drive"]) or (
        args[:1] == ["test"] and "integration_test" in joined
    )
    if not runs_on_device:
        return
    if re.search(r"(?:-d|--device-id)[ =]emulator-\d+", joined):
        return
    block(
        "integration tests and `flutter drive` uninstall the app when they "
        "finish. Run them on the emulator only, with `-d emulator-5554`."
    )


def check_app_data(args: list[str]) -> None:
    # `adb [-s X] uninstall [flags] PKG`, `adb shell pm clear|uninstall [flags] PKG`,
    # with any flags and values (`--user 0`, `-k`) before the package.
    removes = "uninstall" in args or (
        "pm" in args and ("clear" in args or "uninstall" in args)
    )
    if removes and "dev.yyn192.stufe" in args:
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


def check_git(args: list[str], cwd: str, maintainer: bool) -> None:
    while args[:1] == ["-C"] and len(args) >= 2:
        args = args[2:]
    if not maintainer and "--no-verify" in args:
        block("git hooks are not skipped; fix what the hook reports instead.")
    if args[:1] != ["push"]:
        return
    rest = args[1:]
    flags = [w for w in rest if w.startswith("-")]
    positional = [w for w in rest if not w.startswith("-")]
    refspecs = positional[1:]  # the first positional is the remote
    if refspecs:
        branch = None

        def destination(refspec: str) -> str:
            nonlocal branch
            dest = refspec.lstrip("+").split(":")[-1]
            if dest in ("HEAD", "@", ""):
                # `git push origin HEAD` pushes the current branch to its name.
                if branch is None:
                    branch = current_branch(cwd)
                dest = branch
            return re.sub(r"^refs/heads/", "", dest)

        targets_main = any(destination(r) in ("main", "master") for r in refspecs)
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
            "only Yavor pushes to main. Work on a branch "
            "(`git switch -c area/short-name`), push that branch and open a pull request."
        )


def check(text: str, cwd: str, maintainer: bool, depth: int = 0) -> None:
    # Text fed to a command through a heredoc is data, not a command.
    text = HEREDOC.sub(r"\1", text)
    for words in commands(text):
        prog, args, inner = program(words)
        if inner is not None:
            if depth < 3:
                check(inner, cwd, maintainer, depth + 1)
            continue
        if not prog:
            continue
        name = os.path.basename(prog)
        if name == "flutter":
            check_device_runs(args)
        elif name == "adb":
            check_app_data(args)
        elif name == "git":
            check_git(args, cwd, maintainer)
        if not maintainer and prog.endswith("tool/release.sh"):
            block("releases are signed with Yavor's key on his Mac; only he runs tool/release.sh.")
        # Path-like words only, so a commit message that mentions a file
        # name is not a read of it.
        for word in [prog, *args]:
            if " " not in word:
                check_secrets(word)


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
    check(command, cwd, is_maintainer(project_dir))


if __name__ == "__main__":
    main()
