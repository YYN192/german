#!/usr/bin/env python3
"""Frame benchmark: runs integration_test/perf_session_test.dart in profile
mode N times on a device and prints the median of each frame metric.

    python3 tool/perf_frames.py DEVICE_ID [RUNS]    # RUNS defaults to 3

Rows for docs/PERF_LOG.md are printed at the end.
"""
import json
import statistics
import subprocess
import sys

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
]
SUMMARY = "build/session_timeline.timeline_summary.json"


def run_once(device: str) -> dict:
    cmd = [
        "flutter", "drive", "--profile", "--no-dds", "--endless-trace-buffer",
        "-d", device,
        "--driver=test_driver/perf_driver.dart",
        "--target=integration_test/perf_session_test.dart",
    ]
    result = subprocess.run(cmd, capture_output=True, text=True)
    if result.returncode != 0:
        sys.exit(result.stdout[-4000:] + result.stderr[-4000:])
    with open(SUMMARY) as f:
        return json.load(f)


def main() -> None:
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    device = sys.argv[1]
    runs = int(sys.argv[2]) if len(sys.argv) > 2 else 3
    results = []
    for i in range(runs):
        summary = run_once(device)
        results.append(summary)
        print(f"run {i + 1}: " + ", ".join(
            f"{k.replace('_time_millis', '').replace('_frame', '')}="
            f"{summary.get(k)}" for k in KEYS))
    print()
    for k in KEYS:
        values = [r[k] for r in results if r.get(k) is not None]
        print(f"| {k} | {statistics.median(values):g} | median of {runs} |")


if __name__ == "__main__":
    main()
