# Performance log

Every measurement: date, commit, device, mode, metric, value, note.
Values are medians of 5 runs unless the note says otherwise.

**Host** = the cloud container (Linux VM, `flutter test`, JIT). Host
numbers are for before/after comparison on the same machine only; they are
not device numbers. In host benchmarks the in-memory database runs on the
same isolate, so SQL time is *included* in "main-isolate" time; on the
phone drift runs SQL on a background isolate, but row mapping and
everything after it still runs on the UI isolate.

## How to re-measure

```bash
# 1-year data path (host or Mac, no device):
flutter test --tags benchmark --run-skipped test/benchmark

# Frames on a device, profile mode, 1-year data (Mac):
flutter drive --profile -d DEVICE_ID \
  --driver=test_driver/perf_driver.dart \
  --target=integration_test/perf_session_test.dart
cat build/session_timeline.timeline_summary.json

# Startup (Mac): see docs/HANDOFF.md → "Measuring startup"
```

The 1-year dataset (`test/helpers/one_year_seed.dart`): a card for every
facet of every schedulable item (1,674 cards), 365 days × 50–150 reviews
(35,924 review logs), one session a day, 5 speech attempts a day, every
item introduced, every guide opened.

## Phase 0: baseline

### Data path at 1-year scale

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| 2026-09-30 | 7adb8dd | host | test (JIT) | content load + parse (bootstrap) | 37.6 ms | 15 JSON files, UI isolate |
| 2026-09-30 | 7adb8dd | host | test (JIT) | repo.allCards | 30.0 ms | 1,674 rows mapped |
| 2026-09-30 | 7adb8dd | host | test (JIT) | repo.attemptsSince(30 d) | 56.6 ms | ~3k rows |
| 2026-09-30 | 7adb8dd | host | test (JIT) | repo.attemptsSince(90 d) | 158.6 ms | ~9k rows |
| 2026-09-30 | 7adb8dd | host | test (JIT) | repo.speechStats | 12.4 ms | loads every row to count two numbers |
| 2026-09-30 | 7adb8dd | host | test (JIT) | repo.attemptsForItem | 8.3 ms | no index on review_logs.item_id |
| 2026-09-30 | 7adb8dd | host | test (JIT) | startup orphan scan | 30.2 ms | full study_cards scan in Dart |
| 2026-09-30 | 7adb8dd | host | test (JIT) | TodayCubit.load | 93.3 ms | 5 serial reads incl. allCards + 30 d logs |
| 2026-09-30 | 7adb8dd | host | test (JIT) | **ProgressCubit.load** | **244.8 ms** | worst: 90 d logs mapped + stats in Dart |
| 2026-09-30 | 7adb8dd | host | test (JIT) | CourseCubit.load | 36.2 ms | |
| 2026-09-30 | 7adb8dd | host | test (JIT) | LibraryCubit.load | 37.0 ms | |
| 2026-09-30 | 7adb8dd | host | test (JIT) | LibraryCubit.setQuery (one keystroke) | 14.3 ms | 638 items + 0 user cards |
| 2026-09-30 | 7adb8dd | host | test (JIT) | BuildSession (general) | 68.1 ms | |
| 2026-09-30 | 7adb8dd | host | test (JIT) | all four tabs reload together (W3) | 390.7 ms | what ProgressChanges triggers after a session |

### Size

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| 2026-09-30 | (Mac) | Mac build | release arm64 | APK size | 24.6 MB | quoted from the prompt §2, built on the Mac |
| 2026-09-30 | 7adb8dd | host | – | bundled fonts (7 TTF) | 2,765 KB | NotoSans ×4 ≈ 2,534 KB, Fraunces ×3 ≈ 231 KB, not subset |
| 2026-09-30 | 7adb8dd | host | – | bundled content JSON | 330 KB | |

### Startup and frames

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| – | – | – | profile | TTID cold, TTFD, frame percentiles | needs Mac | no device in the container; commands in WORKPLAN |

## Phase 2: startup (host, after commit 3252ded)

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| 2026-09-30 | phase 2 | host | test (JIT) | startup orphan scan | 30.2 → **4.4 ms** | distinct item ids instead of every card row |
| 2026-09-30 | phase 2 | host | test (JIT) | content load + parse (wall) | 39.8 → 35.3 ms | parallel reads + `Isolate.run` |
| 2026-09-30 | phase 2 | host | test (JIT) | content load: longest UI-isolate stall | 4.4 → 4.6 ms | no host gain: the old loop already yielded between files; judge by device TTID |
| 2026-09-30 | phase 2 | host | test (JIT) | ProgressCubit.load | 227.9 ms | unchanged, Phase 3 target |
| 2026-09-30 | phase 2 | host | test (JIT) | all four tabs reload together | 378.9 ms | unchanged, Phase 3 (W3) target |
