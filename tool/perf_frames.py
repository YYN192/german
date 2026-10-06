#!/usr/bin/env python3
"""Frame benchmark: runs integration_test/perf_session_test.dart in profile
mode N times on a device and prints the median of each frame metric.

    python3 tool/perf_frames.py DEVICE_ID [RUNS] [--target FILE]

RUNS defaults to 3. --target picks another frame benchmark, e.g.
integration_test/perf_grammar_test.dart (E28/E29 topic sessions).

Safe on a phone with real progress. `flutter drive` must never install
the app: if a normal install fails it uninstalls and reinstalls, and
when the run ends it uninstalls the app, both of which delete the app's
data. So this script builds the APK itself as a separate app,
dev.yyn192.stufe.perf (-P stufe-perf=true), installs it with plain
`adb install -r`, launches it, and attaches the driver with
`--use-existing-app`, which neither installs, stops nor uninstalls. The
installed Stufe is never replaced, and the benchmark uses its own
database file. Remove the benchmark app afterwards with
`adb uninstall dev.yyn192.stufe.perf` (never the package without .perf).

Rows for docs/PERF_LOG.md are printed at the end.
"""
import json
import re
import statistics
import subprocess
import sys
import time

PACKAGE = "dev.yyn192.stufe.perf"
ACTIVITY = f"{PACKAGE}/dev.yyn192.stufe.MainActivity"
APK = "build/app/outputs/flutter-apk/app-profile.apk"
DEFAULT_TARGET = "integration_test/perf_session_test.dart"
SUMMARY = "build/session_timeline.timeline_summary.json"
KEYS = [
    "frame_count",
    "90th_percentile_frame_build_time_millis",
    "99th_percentile_frame_build_time_millis",
    "worst_frame_build_time_millis",
    "missed_frame_build_budget_count",
    "90th_percentile_frame_rasterizer_time_millis",
    "99th_percentile_frame_rasterizer_time_millis",
    "worst_frame_rasterizer_time_millis",
    "missed_frame_rasterizer_budget_count",
    "90th_percentile_vsync_transitions_missed",
]


def run(cmd: list[str], **kw) -> subprocess.CompletedProcess:
    result = subprocess.run(cmd, capture_output=True, text=True, **kw)
    if result.returncode != 0:
        sys.exit(f"{' '.join(cmd)} failed:\n{result.stdout[-3000:]}"
                 f"{result.stderr[-3000:]}")
    return result


def adb(device: str, *args: str) -> str:
    return run(["adb", "-s", device, *args]).stdout


def build_and_install(device: str, target: str) -> None:
    run(["flutter", "build", "apk", "--profile",
         "--target-platform", "android-arm64", f"--target={target}",
         "--android-project-arg", "stufe-perf=true",
         # The same version code as tool/perf_screens.py (shared package).
         "--build-number=999999"])
    out = adb(device, "install", "-r", APK)
    if "Success" not in out:
        sys.exit(f"install failed, nothing changed on the device:\n{out}")


def launch(device: str) -> str:
    """Starts the app and returns a local VM service URL for it."""
    adb(device, "shell", "am", "force-stop", PACKAGE)
    adb(device, "logcat", "-c")
    # An endless trace buffer, or the ring buffer drops most of the run.
    adb(device, "shell", "am", "start", "-n", ACTIVITY,
        "--ez", "endless-trace-buffer", "true")
    pattern = re.compile(r"listening on (http://127\.0\.0\.1:(\d+)/\S*)")
    for _ in range(60):
        log = adb(device, "logcat", "-d", "-s", "flutter")
        match = pattern.search(log)
        if match:
            url, port = match.group(1), match.group(2)
            local = adb(device, "forward", "tcp:0", f"tcp:{port}").strip()
            return url.replace(f":{port}/", f":{local}/").rstrip("/") + "/"
        time.sleep(1)
    sys.exit("the app did not report its VM service")


def run_once(device: str, target: str) -> dict:
    url = launch(device)
    run(["flutter", "drive", "-d", device, "--no-dds",
         f"--use-existing-app={url}", "--keep-app-running",
         "--driver=test_driver/perf_driver.dart", f"--target={target}"])
    adb(device, "forward", "--remove-all")
    with open(SUMMARY) as f:
        return json.load(f)


def main() -> None:
    args = sys.argv[1:]
    target = DEFAULT_TARGET
    if "--target" in args:
        i = args.index("--target")
        target = args[i + 1]
        del args[i:i + 2]
    if not args:
        sys.exit(__doc__)
    device = args[0]
    runs = int(args[1]) if len(args) > 1 else 3
    build_and_install(device, target)
    results = []
    for i in range(runs):
        summary = run_once(device, target)
        results.append(summary)
        print(f"run {i + 1}: " + ", ".join(
            f"{k.replace('_time_millis', '').replace('_frame', '')}="
            f"{summary.get(k)}" for k in KEYS))
    adb(device, "shell", "am", "force-stop", PACKAGE)
    print()
    for k in KEYS:
        values = [r[k] for r in results if r.get(k) is not None]
        print(f"| {k} | {statistics.median(values):g} | median of {runs} |")


if __name__ == "__main__":
    main()
