"""Markdown coverage summary from an lcov file, for the CI job summary.

Usage: python3 tool/ci/coverage_summary.py coverage/lcov.info
Prints total line coverage and a per-feature table (lib/features/<name>,
lib/core, lib/app, lib/db). Generated files (*.g.dart) are left out.
"""
import collections
import sys


def main(path: str) -> None:
    found = collections.Counter()
    hit = collections.Counter()
    current = None
    for line in open(path, encoding="utf-8"):
        line = line.strip()
        if line.startswith("SF:"):
            f = line[3:]
            parts = f.split("/")
            if f.endswith(".g.dart"):
                current = None
            elif "features" in parts:
                current = "features/" + parts[parts.index("features") + 1]
            elif "lib" in parts and len(parts) > parts.index("lib") + 2:
                current = parts[parts.index("lib") + 1]
            else:
                current = "lib (root)"
        elif current and line.startswith("LF:"):
            found[current] += int(line[3:])
        elif current and line.startswith("LH:"):
            hit[current] += int(line[3:])
    total_f, total_h = sum(found.values()), sum(hit.values())
    pct = lambda h, f: f"{100 * h / f:.1f} %" if f else "–"
    print(f"### Coverage: {pct(total_h, total_f)} of {total_f:,} lines\n")
    print("| Area | Lines | Covered |")
    print("|---|---:|---:|")
    for area in sorted(found, key=lambda a: hit[a] / max(found[a], 1)):
        print(f"| `{area}` | {found[area]:,} | {pct(hit[area], found[area])} |")


if __name__ == "__main__":
    main(sys.argv[1])
