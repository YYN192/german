#!/usr/bin/env python3
"""Cold-start benchmark (TTID): installs an APK, launches it a few times
(creates the database), compiles it ahead of time (`speed`: close to what
Android's background compilation reaches for an app in daily use, and
deterministic, unlike `speed-profile`, which depends on when ART saves
its usage profile), then cold-starts it N times with `am start -S -W` and prints the median
TotalTime. Right after `adb install` the app runs uncompiled and starts
several times slower; that is not what a daily user sees.

    flutter build apk --release --target-platform android-arm64
    python3 tool/perf_startup.py DEVICE_ID [APK] [RUNS]

Use a release build: profile builds are debuggable, so ART never compiles
their Java/Kotlin side (it stays `verify`) and startup is inflated and
erratic. APK defaults to the release build, RUNS to 5. Installing replaces the app
on the device (`adb install -r`) but keeps its data; never point this at a
phone whose Stufe holds real progress without a backup, because a
differently signed APK cannot be installed over it.
"""
import re
import statistics
import subprocess
import sys
import time

PACKAGE = "dev.yyn192.stufe"
ACTIVITY = f"{PACKAGE}/.MainActivity"


def adb(device: str, *args: str) -> str:
    return subprocess.run(
        ["adb", "-s", device, *args], capture_output=True, text=True, check=True
    ).stdout


def cold_start(device: str) -> int:
    out = adb(device, "shell", "am", "start", "-S", "-W", ACTIVITY)
    match = re.search(r"TotalTime: (\d+)", out)
    if not match:
        sys.exit(out)
    return int(match.group(1))


def main() -> None:
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    device = sys.argv[1]
    apk = (sys.argv[2] if len(sys.argv) > 2
           else "build/app/outputs/flutter-apk/app-release.apk")
    runs = int(sys.argv[3]) if len(sys.argv) > 3 else 5
    adb(device, "install", "-r", apk)
    cold_start(device)  # first launch creates the database
    time.sleep(3)
    adb(device, "shell", "cmd", "package", "compile", "-m", "speed", "-f",
        PACKAGE)
    times = []
    for _ in range(runs):
        times.append(cold_start(device))
        time.sleep(3)  # let the app finish its post-frame work
    adb(device, "shell", "am", "force-stop", PACKAGE)
    print(f"TotalTime ms: {times}")
    print(f"median: {statistics.median(times)} ms")


if __name__ == "__main__":
    main()
