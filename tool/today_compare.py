#!/usr/bin/env python3
"""Did the new Today help? Compares the 28 days before a date with days
15-42 after it, from an exported Stufe backup (Settings -> Export backup).
Runs on the Mac, never in the app; reads nothing but the file.

    python3 tool/today_compare.py stufe-backup-20261201-1900.json 2026-10-07

Prints raw numbers only (docs/TODAY_DECISION.md -> Local measurement).
Times are converted to this computer's time zone; run it in the zone the
learner lives in (Europe/Sofia).
"""
import json
import statistics
import sys
from collections import Counter, defaultdict
from datetime import date, datetime, timedelta

CAVEATS = (
    "Caveats: one learner (n = 1), no control group; the first 2 weeks "
    "after the change are skipped for novelty; seasons and exam weeks "
    "confound; the learner knows what is being measured. A sanity check, "
    "not proof."
)
REVIEW, RELEARNING = 1, 2  # CardState indexes
AGAIN = 0  # Rating.again index


def local(ts: str) -> datetime:
    return datetime.fromisoformat(ts.replace("Z", "+00:00")).astimezone()


def studied_days(logs, sessions):
    """A day counts with >= 10 answers or a finished session (not Sound
    lab) with at least one answer, as in the app."""
    per_day = Counter(local(l["reviewedAt"]).date() for l in logs)
    days = {d for d, n in per_day.items() if n >= 10}
    for s in sessions:
        if s.get("endedAt") and s["itemsDone"] >= 1 and s["kind"] != "soundlab":
            days.add(local(s["endedAt"]).date())
    return days


def window(doc, start: date, end: date, studied):
    """Numbers for local days start <= day < end."""
    inside = lambda ts: start <= local(ts).date() < end
    sessions = [s for s in doc["sessions"] if inside(s["startedAt"])]
    logs = [l for l in doc["reviewLogs"] if inside(l["reviewedAt"])]
    days = sorted(d for d in studied if start <= d < end)
    weeks = (end - start).days / 7
    started = [s for s in sessions if s["kind"] != "soundlab"]
    abandoned = [s for s in started if not s.get("endedAt") or s["itemsDone"] == 0]
    hours = [local(s["startedAt"]).hour + local(s["startedAt"]).minute / 60 for s in started]
    firsts = [l for l in logs if l["firstAttempt"]]
    right = [l for l in firsts if l["evaluation"] != "wrong"]
    review_firsts = [l for l in firsts if l.get("stateBefore") in (REVIEW, RELEARNING)]
    retained = [l for l in review_firsts if l.get("rating") != AGAIN]
    q = statistics.quantiles(hours, n=4) if len(hours) >= 4 else None
    return {
        "days": f"{start} .. {end - timedelta(days=1)}",
        "studied days per week": round(len(days) / weeks, 2),
        "sessions per studied day": round(len(started) / len(days), 2) if days else None,
        "sessions abandoned (share)": round(len(abandoned) / len(started), 3) if started else None,
        "start hour, median": round(statistics.median(hours), 1) if hours else None,
        "start hour, IQR": round(q[2] - q[0], 1) if q else None,
        "first-try accuracy": round(len(right) / len(firsts), 3) if firsts else None,
        "true retention": round(len(retained) / len(review_firsts), 3) if review_firsts else None,
        "sessions by kind": dict(Counter(s["kind"] for s in sessions)),
    }


def main(argv):
    if len(argv) != 3:
        print(__doc__)
        return 2
    with open(argv[1], encoding="utf-8") as f:
        doc = json.load(f)
    change = date.fromisoformat(argv[2])
    studied = studied_days(doc["reviewLogs"], doc["sessions"])
    before = window(doc, change - timedelta(days=28), change, studied)
    after = window(doc, change + timedelta(days=14), change + timedelta(days=42), studied)
    print(f"| Metric | Before | After |\n|---|---|---|")
    for key in before:
        print(f"| {key} | {before[key]} | {after[key]} |")
    print()
    print(CAVEATS)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
