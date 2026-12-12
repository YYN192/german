"""Checks .claude/hooks/guard.py against sample commands, as the maintainer and not.

Run from anywhere in the repo: python3 .claude/hooks/test_guard.py
"""
import json
import os
import subprocess
import sys
import tempfile

repo = sys.argv[1] if len(sys.argv) > 1 else subprocess.run(
    ["git", "rev-parse", "--show-toplevel"], capture_output=True, text=True,
).stdout.strip()
ON_MAIN = subprocess.run(
    ["git", "-C", repo, "rev-parse", "--abbrev-ref", "HEAD"], capture_output=True, text=True,
).stdout.strip() == "main"
# (command, blocked for a non-maintainer, blocked for the maintainer)
cases = [
    ("flutter test", False, False),
    ("flutter test integration_test/app_smoke_test.dart -d emulator-5554", False, False),
    ("flutter test integration_test/app_smoke_test.dart", True, True),
    ("flutter test integration_test/app_smoke_test.dart -d 192.168.68.112:37000", True, True),
    ("flutter drive -d emulator-5554 --driver=test_driver/x.dart --target=integration_test/y.dart", False, False),
    ("cd /x && flutter drive --target=integration_test/y.dart", True, True),
    ("adb uninstall dev.yyn192.stufe.perf", False, False),
    ("adb -s X uninstall dev.yyn192.stufe", True, True),
    ("adb shell pm clear dev.yyn192.stufe", True, True),
    ("cat android/key.properties", True, True),
    ("keytool -list -keystore ~/stufe-release.jks", True, True),
    ("cat .env", True, True),
    ("grep -rn foo lib", False, False),
    ("git commit -m 'Docs: never read key.properties or run flutter drive on the phone'", False, False),
    ("cat > notes.md <<'EOF'\nflutter drive --target=x\ngit push origin main\nEOF", False, False),
    ("git push origin feature/x", False, False),
    ("git push -u origin HEAD", ON_MAIN, False),  # HEAD is main on a push to main
    ("git push origin main", True, False),
    ("git push origin HEAD:main", True, False),
    ("git push --force origin main", True, True),
    ("git push origin +main", True, True),
    ("git push -f origin feature/x", False, False),
    ("git commit --no-verify -m x", True, False),
    ("tool/release.sh 1.2.0", True, False),
    ("bash tool/release.sh 1.2.0", True, False),
    # A plain push targets main only when the checkout is on main.
    ("git status && git push", ON_MAIN, False),
    # From the Claude review of PR #28:
    ("bash -c 'git push origin main'", True, False),
    ("bash -lc 'git push origin main'", True, False),
    ("sh -c \"adb uninstall dev.yyn192.stufe\"", True, True),
    ("bash -c \"flutter drive --target=integration_test/y.dart\"", True, True),
    ("git commit -m \"fix parser; git push origin main\"", False, False),
    ("git commit -m \"a | flutter drive x && adb uninstall dev.yyn192.stufe\"", False, False),
    ("git -C /tmp/x push origin main", True, False),
    ("bash tool/githooks/install.sh", False, False),
    ("git push origin feature/x\ngit push origin main", True, False),
    ("echo 'unbalanced", False, False),
    # From the second Claude review of PR #28:
    ("git push origin HEAD", ON_MAIN, False),
    ("git push -u origin HEAD:main", True, False),
    ("git push origin HEAD:refs/heads/main", True, False),
    ("git push origin :main", True, False),
    ("cat <<EOF && git push origin main\nbody text\nEOF", True, False),
    ("cat <<'EOF'; flutter drive --target=x\nbody\nEOF", True, True),
    ("cat > f.md <<'EOF'\ngit push origin main\nadb uninstall dev.yyn192.stufe\nEOF\ngit status", False, False),
    ("adb uninstall --user 0 dev.yyn192.stufe", True, True),
    ("adb -s emulator-5554 shell pm uninstall --user 0 dev.yyn192.stufe", True, True),
    ("adb uninstall --user 0 dev.yyn192.stufe.perf", False, False),
    # From the third Claude review of PR #28:
    ("git -c user.name=x push origin main", True, False),
    ("git --no-pager push origin main", True, False),
    ("git --git-dir .git --work-tree . push origin main", True, False),
    ("git -C /tmp/x -c a=b push origin feature/x", False, False),
    ("git push -o ci.skip origin main", True, False),
    ("git push -o ci.skip origin feature/x", False, False),
    ("git push -fu origin main", True, True),
    ("git push -fu origin feature/x", False, False),
    ("git -c core.hooksPath=/dev/null commit --no-verify -m x", True, False),
    ("flutter -v drive --target=integration_test/y.dart", True, True),
    ("flutter --suppress-analytics drive -d emulator-5554 --target=integration_test/y.dart", False, False),
    ("flutter -d emulator-5554 drive --target=integration_test/y.dart", False, False),
    ("flutter -v test integration_test/app_smoke_test.dart", True, True),
    ("env -i git push origin main", True, False),
    ("env -C /tmp git push origin main", True, False),
    ("sudo -u root adb uninstall dev.yyn192.stufe", True, True),
    ("nohup flutter test integration_test/app_smoke_test.dart", True, True),
    ("bash -e tool/release.sh 1.2.0", True, False),
    # From the fourth Claude review of PR #28:
    ("adb shell \"pm clear dev.yyn192.stufe\"", True, True),
    ("adb -s X shell 'pm uninstall --user 0 dev.yyn192.stufe'", True, True),
    ("adb shell \"pm clear dev.yyn192.stufe.perf\"", False, False),
    ("adb shell run-as dev.yyn192.stufe rm -rf databases", True, True),
    ("adb shell \"run-as dev.yyn192.stufe ls databases\"", False, False),
    ("git push --force origin \\\nmain", True, True),
    ("git push origin \\\n  main", True, False),
    ("git push origin \\\n  feature/x", False, False),
    # From the fifth Claude review of PR #28:
    ("adb shell run-as dev.yyn192.stufe rm -r files", True, True),
    ("git commit -n -m x", True, False),
    ("git commit -anm x", True, False),
    ("git -c a=b commit -n -m x", True, False),
    ("git commit -am 'Fix: no -n here'", False, False),
    ("git push -n origin feature/x", False, False),
    # Issue #30: redirections are not arguments, but their targets are still read.
    ("git push 2>&1", ON_MAIN, False),
    ("git push origin 2>&1", ON_MAIN, False),
    ("git push 2>/dev/null", ON_MAIN, False),
    ("git push origin feature/x 2>&1 | tail -1", False, False),
    ("cat < android/key.properties", True, True),
    ("echo x > .env", True, True),
    ("< .env", True, True),
    ("echo '>' && git push origin main", True, False),
    ("git commit -m '>' --no-verify", True, False),
    ("git push origin '>' main", True, False),
    ("git push origin '>' HEAD:main", True, False),
]

bad = 0
with tempfile.TemporaryDirectory() as no_marker:
    for maint in (False, True):
        # The maintainer is set by the environment; the other contributor's
        # project folder is an empty directory, so no marker file is seen
        # and nothing in the checkout is touched.
        env = dict(os.environ, CLAUDE_PROJECT_DIR=repo if maint else no_marker)
        env.pop("STUFE_MAINTAINER", None)
        if maint:
            env["STUFE_MAINTAINER"] = "1"
        for cmd, other, mine in cases:
            want = mine if maint else other
            p = subprocess.run(
                [sys.executable, os.path.join(repo, ".claude/hooks/guard.py")],
                input=json.dumps({"tool_name": "Bash", "tool_input": {"command": cmd}, "cwd": repo}),
                capture_output=True, text=True, env=env,
            )
            got = p.returncode == 2
            if got != want:
                bad += 1
                who = "MAINTAINER" if maint else "OTHER"
                print(f"{who} want={want} got={got}: {cmd!r} :: {p.stderr.strip()}")
print(f"{len(cases) * 2} checks, {bad} mismatches")
sys.exit(1 if bad else 0)
