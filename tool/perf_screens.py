#!/usr/bin/env python3
"""Per-screen benchmark: runs integration_test/perf_screens_test.dart in
profile mode N times on a device and prints the median of each step's
tap → content time.

    python3 tool/perf_screens.py DEVICE_ID [RUNS] [--source DIR] [--label L]
    python3 tool/perf_screens.py --compare BEFORE.json AFTER.json

RUNS defaults to 5. --source builds another checkout instead of this one
(e.g. a worktree of an older commit that has the benchmark files copied
in); --label names the result file, build/perf_screens/<label>-<model>.json.

Safe on a phone with real progress. The APK is built with
-P stufe-perf=true, which makes it a separate app, dev.yyn192.stufe.perf:
installing it never replaces Stufe, and it uses its own database file.
The driver attaches with --use-existing-app, so `flutter drive` neither
installs nor uninstalls anything. Remove the benchmark app afterwards with
`adb uninstall dev.yyn192.stufe.perf` (never the package without .perf).
"""
import argparse
import json
import os
import re
import statistics
import subprocess
import sys
import time

PACKAGE = "dev.yyn192.stufe.perf"
ACTIVITY = f"{PACKAGE}/dev.yyn192.stufe.MainActivity"
APK = "build/app/outputs/flutter-apk/app-profile.apk"
TARGET = "integration_test/perf_screens_test.dart"
DRIVER = "test_driver/perf_screens_driver.dart"
RESPONSE = "build/integration_response_data.json"
METRICS = ["visible_ms", "settled_ms", "frames", "over_budget",
           "worst_build_ms", "worst_raster_ms"]


def run(cmd: list[str], **kw) -> subprocess.CompletedProcess:
    result = subprocess.run(cmd, capture_output=True, text=True, **kw)
    if result.returncode != 0:
        sys.exit(f"{' '.join(cmd)} failed:\n{result.stdout[-3000:]}"
                 f"{result.stderr[-3000:]}")
    return result


def adb(device: str, *args: str) -> str:
    return run(["adb", "-s", device, *args]).stdout


def build_and_install(device: str, source: str) -> None:
    run(["flutter", "build", "apk", "--profile",
         "--target-platform", "android-arm64", f"--target={TARGET}",
         "--android-project-arg", "stufe-perf=true",
         # One version code for every checkout: an older commit installs
         # over a newer benchmark build without a downgrade (or uninstall).
         "--build-number=999999"], cwd=source)
    apk = os.path.join(source, APK)
    package = run(["bash", "-c", f'"$(ls -d "${{ANDROID_HOME:-$HOME/Library/'
                   f'Android/sdk}}"/build-tools/* | sort -V | tail -1)/aapt2" '
                   f'dump packagename "{apk}"']).stdout.strip()
    if package != PACKAGE:
        sys.exit(f"the APK is {package}, not {PACKAGE}: not installing")
    out = adb(device, "install", "-r", apk)
    if "Success" not in out:
        sys.exit(f"install failed, nothing changed on the device:\n{out}")


def ensure_screen_on(device: str) -> None:
    """Frames stop while the screen is off: wake it, and stop if locked."""
    if "mWakefulness=Awake" not in adb(device, "shell", "dumpsys", "power"):
        adb(device, "shell", "input", "keyevent", "KEYCODE_WAKEUP")
        time.sleep(1)
    if "isKeyguardShowing=true" in adb(device, "shell", "dumpsys", "window"):
        sys.exit("the device is locked: unlock it and keep the screen on")


def launch(device: str) -> str:
    """Starts the benchmark app and returns a local VM service URL for it."""
    ensure_screen_on(device)
    adb(device, "shell", "am", "force-stop", PACKAGE)
    adb(device, "logcat", "-c")
    adb(device, "shell", "am", "start", "-n", ACTIVITY)
    pattern = re.compile(r"listening on (http://127\.0\.0\.1:(\d+)/\S*)")
    for _ in range(60):
        log = adb(device, "logcat", "-d", "-s", "flutter")
        match = pattern.search(log)
        if match:
            url, port = match.group(1), match.group(2)
            local = adb(device, "forward", "tcp:0", f"tcp:{port}").strip()
            return url.replace(f":{port}/", f":{local}/").rstrip("/") + "/"
        time.sleep(1)
    sys.exit("the benchmark app did not report its VM service")


def run_once(device: str, source: str) -> dict:
    url = launch(device)
    response = os.path.join(source, RESPONSE)
    if os.path.exists(response):
        os.remove(response)
    run(["flutter", "drive", "-d", device, "--no-dds",
         f"--use-existing-app={url}", "--keep-app-running",
         f"--driver={DRIVER}", f"--target={TARGET}"], cwd=source)
    adb(device, "forward", "--remove-all")
    with open(response) as f:
        return json.load(f)


def medians(result: dict) -> dict[str, dict[str, float]]:
    """Step name → metric → median over the runs (missing values skipped)."""
    out = {}
    for i, step in enumerate(result["runs"][0]["steps"]):
        out[step["name"]] = {
            m: statistics.median(v) if (v := [
                r["steps"][i][m] for r in result["runs"]
                if r["steps"][i][m] is not None]) else None
            for m in METRICS}
    return out


def compare(before_path: str, after_path: str) -> None:
    """Prints before → after rows: median visible ms and frames over budget."""
    with open(before_path) as f:
        before = json.load(f)
    with open(after_path) as f:
        after = json.load(f)
    b, a = medians(before), medians(after)
    print(f"{before['model']}: {before['label']} → {after['label']}, "
          f"median of {len(before['runs'])} / {len(after['runs'])} runs\n")
    print("| Step | visible ms | change | frames over budget |")
    print("|---|---|---|---|")
    def fmt(value: float | None, spec: str) -> str:
        return "–" if value is None else format(value, spec)

    for name in a:
        old = b.get(name, {})  # a step the older checkout didn't have
        x, y = old.get("visible_ms"), a[name]["visible_ms"]
        change = f"{(y - x) / x:+.0%}" if x and y else "–"
        ob = f"{fmt(old.get('over_budget'), 'g')} → " \
             f"{fmt(a[name]['over_budget'], 'g')}"
        print(f"| {name} | {fmt(x, '.1f')} → **{fmt(y, '.1f')}** | "
              f"{change} | {ob} |")


def main() -> None:
    if len(sys.argv) == 4 and sys.argv[1] == "--compare":
        compare(sys.argv[2], sys.argv[3])
        return
    parser = argparse.ArgumentParser(usage=__doc__)
    parser.add_argument("device")
    parser.add_argument("runs", type=int, nargs="?", default=5)
    parser.add_argument("--source", default=".")
    parser.add_argument("--label", default="current")
    args = parser.parse_args()

    model = adb(args.device, "shell", "getprop", "ro.product.model").strip()
    build_and_install(args.device, args.source)
    results = []
    for i in range(args.runs):
        data = run_once(args.device, args.source)
        results.append(data)
        print(f"run {i + 1}: " + ", ".join(
            f"{s['name']}={s['visible_ms']}" for s in data["steps"]),
            flush=True)
    adb(args.device, "shell", "am", "force-stop", PACKAGE)

    os.makedirs("build/perf_screens", exist_ok=True)
    out = f"build/perf_screens/{args.label}-{model.replace(' ', '_')}.json"
    with open(out, "w") as f:
        json.dump({"label": args.label, "model": model, "runs": results},
                  f, indent=1)

    hz = results[0]["refresh_rate_hz"]
    print(f"\n{model}, {hz:g} Hz, median of {args.runs} runs → {out}\n")
    print("| Step | " + " | ".join(METRICS) + " |")
    print("|---|" + "---|" * len(METRICS))
    for i, step in enumerate(results[0]["steps"]):
        cells = []
        for m in METRICS:
            values = [r["steps"][i][m] for r in results
                      if r["steps"][i][m] is not None]
            cells.append(f"{statistics.median(values):.1f}" if values else "–")
        print(f"| {step['name']} | " + " | ".join(cells) + " |")


if __name__ == "__main__":
    main()
