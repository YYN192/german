---
name: flutter-android-perf
description: >-
  Performance and Android release-quality standard for Flutter + Dart + BLoC +
  Clean Architecture apps. Use whenever the task is about speed, jank, frame
  drops, startup time, cold start, splash, memory, battery, APK/AAB size, R8,
  obfuscation, signing, release builds, profiling, DevTools, Perfetto, Android
  vitals, 16 KB page size, edge-to-edge, "make it faster/smoother/smaller", or
  preparing a Flutter app for a real Android device or Play release. Also use
  when reviewing BLoC/Cubit code for rebuild cost, event concurrency, or heavy
  work on the UI isolate. Enforces measure-first optimisation: baseline in
  profile mode, one change at a time, before/after numbers in a log. Defers to
  `flutter-bloc` for architecture and `flutter-distinctive-design` for visuals.
---

# Flutter on Android: performance and release quality

This skill owns **how fast, how small and how solid** a Flutter app is on
Android. It does not own architecture (`flutter-bloc`), visual design
(`flutter-distinctive-design`) or test style (`flutter-tester`, adapted to
`bloc_test` + `mocktail`). When the rules conflict, architecture wins over
micro-optimisation: never break the domain/data/presentation boundaries for
speed. Move heavy work to the right layer instead.

Deep material lives in `references/`. Load it when you reach that phase:

| File | Load when |
|---|---|
| `references/measurement.md` | Taking any baseline or proving any gain (commands, metrics, thresholds) |
| `references/bloc-and-dart.md` | Touching a Bloc/Cubit, a repository, isolates, drift queries |
| `references/android-release.md` | Gradle, manifest, signing, R8, size, splash, 16 KB, edge-to-edge |

## The one rule: measure, change one thing, measure again

Performance work without numbers is guesswork, and guesswork adds complexity
that someone has to maintain. Every optimisation follows this loop:

1. **Baseline** in `--profile` (or `--release` for size) on the slowest real
   device available, falling back to an emulator only when no device is
   connected. Record which it was. Debug mode numbers are meaningless: debug
   uses JIT and runs asserts.
2. **Locate** the cost with a tool (DevTools timeline, CPU profiler,
   `--trace-startup`, `--analyze-size`, a benchmark test), not by reading code
   and guessing. Reading code tells you where to look; the tool tells you
   what costs.
3. **Change one thing.**
4. **Re-measure** with the same method, same device, 3+ runs, median.
5. **Log it** in the project's performance log (`docs/PERF_LOG.md`): metric,
   before, after, device, commit. If the gain is below noise, revert the
   change. Complexity that buys nothing is a regression.

Static findings (a code pattern known to be slow) may be fixed without a
baseline **only** when the fix is also simpler or equally simple code (e.g.
`Future.wait` instead of five serial awaits, a missing index, a `COUNT(*)`
instead of loading every row). Anything that adds indirection, caching,
isolates or custom render objects needs a measured reason.

## Budgets (what "good" means)

| Area | Target | Source / why |
|---|---|---|
| Frame time, 60 Hz | build ≤ 8 ms + raster ≤ 8 ms | docs.flutter.dev/perf/best-practices |
| Frame time, 120 Hz | total ≤ 8 ms | same; many current Android phones run 120 Hz |
| Slow frame / frozen frame | > 16 ms is slow; > 700 ms is frozen | developer.android.com/topic/performance/issues/render |
| Cold start (TTID) | < 1.5 s mid-range device; report TTID and TTFD separately | Android launch-time guide; app brief |
| ANR rate / crash rate | < 0.47 % / < 1.09 % user-perceived (Play bad-behaviour thresholds) | Android vitals |
| UI-isolate task | anything that can exceed one frame gap (≈ 16 ms) goes off the UI isolate | docs.flutter.dev/perf/isolates |
| Release APK (per ABI) | know the number, track it per release; every MB added must be justified | `flutter build apk --analyze-size` |

## Rules by area

### Startup
- Nothing before `runApp` that the first frame does not need. Show a real
  first frame (branded, same background as the launch theme) quickly, then
  load. Every `await` before `runApp` is splash time.
- Independent startup reads run in parallel (`Future.wait` / records of
  futures), not as serial awaits.
- JSON decode + entity mapping larger than a few ms goes through
  `Isolate.run` (return immutable data; `Isolate.run` hands the result back
  without a copy via `Isolate.exit`).
- Fire-and-forget work (reminder re-registration, TTS voice probing) is
  `unawaited` and must not block the first frame. It must also not race the
  first frame's own platform-channel traffic in ways that stall it; measure.
- Launch theme and the first Flutter frame use the **same background colour**
  in light and dark, or users see a white flash. On Android 12+ the system
  splash (icon on background) is always shown; theme it via
  `values-v31/styles.xml` rather than fighting it.

### Frames and rebuilds (BLoC)
- Rebuild the smallest subtree that changed: `BlocSelector` or
  `context.select` for one field, `buildWhen` for a coarse filter, a separate
  `BlocListener` for side effects. Do not wrap a whole page in a
  `BlocBuilder` when one line of text changes. But only restructure a
  builder when the timeline shows rebuild cost; a 2 ms page rebuild on a
  user tap is fine.
- `const` constructors everywhere they compile. Extract static subtrees into
  `const` widgets (classes, not helper functions returning widgets).
- Never do sorting, filtering, grouping, date maths or string formatting of
  collections inside `build()`. Do it once in the cubit/use case and put the
  result in state.
- Lazy lists (`ListView.builder`, `SliverList.builder`) whenever children can
  exceed one screen. A `ListView(children: …)` of 10 fixed tiles is fine.
- `Opacity`, `ShaderMask`, `ColorFilter`, `BackdropFilter`,
  `Clip.antiAliasWithSaveLayer` trigger `saveLayer`. Prefer a colour with
  alpha, `AnimatedOpacity`/`FadeTransition` for animated fades, and
  `borderRadius` over clipping. `IntrinsicHeight/Width` cause an extra layout
  pass; harmless on two cards, costly inside long lists.
- `AnimatedBuilder`/`*Transition`: pass the static subtree as `child`.
- Never override `operator ==` on widgets.
- States must be cheap to compare: `Equatable` props over large lists compare
  element by element on every emit. For big collections, keep an identity or
  version field in props, or emit a new list instance only when it changed.

### Event concurrency (correctness first, then speed)
- `bloc_concurrency` transformers apply **per `on<E>` handler**, not across
  the bloc. Three handlers each marked `sequential()` can still interleave
  with each other. If event types share mutable state (queues, counters,
  "current item"), register **one** handler for the sealed base event with
  `sequential()` and dispatch inside with a `switch`, or guard shared state
  explicitly. Test the cross-type interleaving, not just double-taps of one
  event.
- Search-as-you-type: `restartable()` (Bloc) or a debounce (Cubit) once the
  search costs more than a frame. Measure first.

### Data layer (drift / SQLite)
- drift's `driftDatabase()` / `NativeDatabase.createInBackground` already
  runs SQL on a background isolate. Row → entity mapping and everything after
  it still runs on the UI isolate. Large result sets cost frames even when
  SQL is fast.
- Push aggregation into SQL (`COUNT`, `GROUP BY`, `MIN/MAX`, date buckets)
  instead of loading every row into Dart to count it. Select only needed
  columns (`selectOnly`) for statistics.
- Every `WHERE` column on a table that grows without bound (logs, attempts,
  sessions) has an index. Verify with `EXPLAIN QUERY PLAN`.
- Growth-proof the app: seed a realistic **1-year** dataset in a benchmark
  test and time every screen's load path against it. A screen that is fast on
  day 1 and slow on day 300 is a bug that no day-1 test catches.
- Change signals (a global "progress changed" stream) must not make every
  alive tab reload everything at once. Reload lazily when a tab becomes
  visible, or coalesce, or load only the delta.
- Schema changes need a migration + a migration test (`drift_dev` schema
  dumps). Never bump `schemaVersion` without one.

### Memory and lifecycle
- Every `StreamSubscription`, `Timer`, `AnimationController`,
  `TextEditingController`, `FocusNode` created in a State or Cubit is
  cancelled/disposed in `dispose`/`close`. Leaks show up in DevTools Memory
  as growing instance counts after navigating away and back.
- Singletons registered in GetIt live forever; only register app-wide
  services as singletons. Screen-scoped cubits are factories provided by
  `BlocProvider(create:)` so they close with the route.

### Android platform
- The **release** manifest is the one that matters: dump it from the built
  APK (`aapt2 dump permissions/badging`) instead of trusting the source XML.
  Merged plugin manifests add permissions and receivers.
- targetSdk 35+ means edge-to-edge is enforced on Android 15+: check every
  screen for content under the status/navigation bars on a real device
  (gesture and 3-button navigation).
- Notifications: `POST_NOTIFICATIONS` runtime permission on 13+, inexact
  alarms unless exact timing is essential, re-register after boot/update, and
  expect OEM battery managers (Xiaomi HyperOS, Samsung) to delay or drop
  them. Document it rather than fighting it with exact alarms.
- 16 KB page size: Flutter's engine and plugin `.so` files must be 16 KB
  aligned for Play (updates blocked from 2027-02-01 if not). Verify every
  release with `zipalign -c -P 16 4`.

### App size
- Measure with `--analyze-size` per ABI; open the JSON in DevTools App Size.
- Bundled TTF/OTF fonts are **not** tree-shaken (only icon fonts are). Subset
  them to the Unicode ranges the content actually uses, and add a test that
  scans all content strings for glyphs missing from the subset.
- Ship an App Bundle for Play; for sideloading use `--split-per-abi` (or
  `--target-platform android-arm64` for a known arm64 phone).
- `--obfuscate --split-debug-info=<dir>` for release; keep the symbols dir
  (not in git) to symbolicate crashes.

## Anti-patterns (and the fix)

| Anti-pattern | Why it hurts | Fix |
|---|---|---|
| "Optimising" without a baseline | Adds complexity, gain unknown, often zero | Measure → change → measure → log |
| Profiling in debug mode or only on an emulator | JIT + asserts; emulator GPU/CPU differ | `--profile` on a physical device |
| Serial awaits of independent reads | Latency adds up | `Future.wait` / parallel records |
| Load all rows, count in Dart | O(rows) mapping on UI isolate, grows forever | SQL aggregate + index |
| Global change signal reloads every tab | Burst of work right after the user's action | Lazy/visible-only reload, coalescing |
| Per-handler `sequential()` assumed to be bloc-wide | Cross-event races on shared mutable state | One sequential handler for the base event, or explicit guards |
| `DateTime.now()` for durations | Wall clock jumps (NTP, DST, user change) | `Stopwatch` for elapsed time; injected clock for timestamps |
| Big fonts shipped whole | MBs of unused glyphs | Subset + coverage test |
| Custom `RenderObject` / caching layer for a 1 ms win | Maintenance cost > gain | Revert; log "not worth it" |

## Definition of done for performance work

- [ ] `docs/PERF_LOG.md` has baseline and after numbers for every change, with
      device, mode and commit.
- [ ] No regression in `flutter analyze` (0 issues), `dart format`, and the
      full test suite.
- [ ] A repeatable benchmark exists (integration test in profile mode and/or a
      1-year-data load test) so the next session can re-measure in one command.
- [ ] Release APK/AAB rebuilt; permissions, 16 KB alignment and size
      re-checked and recorded.
- [ ] Every change that did not pay for itself was reverted.
