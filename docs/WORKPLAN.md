# Workplan: optimise and finish (docs/OPUS_PROMPT.md)

Status: `todo` · `doing` · `done` · `skipped – reason` · `needs Mac – reason`.

This pass ran in the **cloud container** (no Android SDK, no emulator, no
KVM, no phone). Everything that needs `adb`, an emulator, a device or an
APK build is marked **needs Mac** with the exact command to run.
Host numbers in `docs/PERF_LOG.md` are for before/after comparison only.

A fresh session resumes by reading this file, `docs/PERF_LOG.md`,
`docs/HANDOFF.md` and `git log --oneline -20`, then running the gates.

## Phase 0: Orient and baseline

| Task | Status |
|---|---|
| Load skills, read HANDOFF / DECISIONS / CONTENT_GUIDE, create WORKPLAN | done |
| Gates confirm the starting state | done – 0 issues, 367 pass, 40 drift warnings |
| Find device (`adb devices -l`) | needs Mac – no adb here |
| Startup baseline (`--trace-startup`, 5× `am start -S -W`) | needs Mac |
| Frame benchmark written (`integration_test/perf_session_test.dart`, `test_driver/perf_driver.dart`) | done – path proven headless by `test/benchmark/perf_scenario_test.dart` |
| Frame baseline run | needs Mac – `flutter drive --profile …` (PERF_LOG) |
| 1-year data-path benchmark (`test/benchmark/one_year_test.dart`) | done – baseline in PERF_LOG |
| Size baseline | done for fonts/content; APK size quoted from the Mac build |

## Phase 1: Correctness

| Task | Status |
|---|---|
| W1 cross-event race in SessionBloc (test first) | done – real bug: Continue + Finish saved the answer twice; one sequential handler |
| W5 Stopwatch for response time; Clock in word detail | done – no `DateTime.now()` left in `lib/` outside `core/time` |
| Test DB leak in `test/helpers/fakes.dart` | done – drift warnings 40 → 0 |
| Smoke integration test on the emulator | needs Mac |

## Phase 2: Startup (W4)

| Task | Status |
|---|---|
| Parallel independent startup reads | done – settings and content load together (`bootstrap.dart`) |
| Content parse in `Isolate.run` | done – files read in parallel on the UI isolate, decode+parse in `Isolate.run`. Host stall unchanged (4.4 → 4.6 ms: the old loop already yielded between files); the win should show on a slow phone. Measure TTID on the Mac and revert if no gain |
| Orphan scan as one SQL statement | done – distinct item ids only, second query only when something is orphaned: 30.2 → 4.4 ms; new test in `srs_usecases_test.dart` |
| Launch/splash colours, light + dark, pre-12 + 12+ | todo |
| TTID before/after on device, no white flash | needs Mac |

## Phase 3: Data path at scale (W2, W3)

| Task | Status |
|---|---|
| Fix load paths over budget (benchmark-driven) | todo |
| `idx_logs_item` + schema v2 migration + migration test + v1 backup import test | todo |
| W3 ProgressChanges fan-out | todo |

## Phase 4: Frames

| Task | Status |
|---|---|
| Re-run frame benchmark, fix misses | needs Mac |

## Phase 5: Release engineering and size (W6, W7)

| Task | Status |
|---|---|
| W7 key.properties signing with debug fallback | todo |
| W7 documented release command with `--obfuscate --split-debug-info` | todo |
| W6 fonts: drop unused weights, subset, coverage test | todo |
| W6 timezone data file | todo |
| Final release APK + checks (permissions, 16 KB, badging, apksigner, size), App Bundle | needs Mac |

## Phase 6: Android platform checks

| Task | Status |
|---|---|
| "My card" back with unsaved input (code + test) | todo |
| Edge-to-edge, predictive back, TTS, STT, reminder, backup via share sheet, TalkBack, font scale on device | needs Mac |

## Phase 7: Finish and hand off

| Task | Status |
|---|---|
| §13 Definition of Done walk | todo |
| W8 stale docs; HANDOFF, DECISIONS, README, WORKPLAN | todo |
| W9 smaller items | todo |
| `code-review-graph update` | skipped – not installed in the container |
| Memory file `~/.claude/projects/-Users-yavor/memory/stufe-german-app.md` | needs Mac – the file lives on the Mac |
| Next-feature recommendation (accusative) in HANDOFF | todo |

## Next session (on the Mac): start here

The cloud session ran out of budget partway through Phase 2. State at the
last commit: gates green (format, analyze, full `flutter test`), Phase 0
and Phase 1 done, three of the four Phase 2 code items done.

1. `git pull`, then `flutter pub get`, `dart format --set-exit-if-changed lib test integration_test test_driver`,
   `flutter analyze`, `flutter test` (expect 0 issues, all tests passing).
2. Re-run the host benchmark and compare against `docs/PERF_LOG.md`:
   `flutter test --tags benchmark --run-skipped test/benchmark`.
3. **Device baselines** (Phase 0 rows marked *needs Mac*): startup TTID
   (`flutter run --profile --trace-startup`, then 5× `adb shell am start -S -W -n dev.yyn192.stufe/.MainActivity`),
   frames (`flutter drive --profile -d DEVICE_ID --driver=test_driver/perf_driver.dart --target=integration_test/perf_session_test.dart`,
   read `build/session_timeline.timeline_summary.json`). Log both in PERF_LOG.
   Note: these baselines are now *after* Phase 1–2; for a true "before",
   check out commit `7adb8dd` first.
4. Continue in order with the `todo` rows above:
   - Phase 2: launch/splash colours (`android/app/src/main/res/drawable*/launch_background.xml`,
     `values*/styles.xml`, plus `values-v31` / `values-night-v31` with
     `android:windowSplashScreenBackground`) — light `#FAF6EE`, dark to match the app's dark
     surface in `lib/core/theme/app_theme.dart`. Check no white flash on device.
   - Phase 3 (biggest remaining wins, see PERF_LOG): ProgressCubit.load 228 ms and the
     four-tab reload 379 ms (W3). Plan: stats as SQL aggregates (COUNT/GROUP BY by day
     instead of mapping 9k rows), `speechStats` as COUNT, independent reads with `.wait`,
     `idx_logs_item` index = schema v2 → drift migration + migration test + test that a
     v1 backup still imports. W3: reload only the visible tab on `ProgressChanges`, mark
     the others stale and reload when shown (coalesce).
   - Phase 5: W7 `key.properties` signing with debug fallback in
     `android/app/build.gradle.kts` (confirm `android/.gitignore` ignores `key.properties`,
     `*.jks`, `*.keystore`; do **not** generate a keystore — put the `keytool` command
     in HANDOFF for Yavor); release command
     `flutter build apk --release --obfuscate --split-debug-info=build/symbols`.
     W6: fonts are 2.7 MB — check which NotoSans/Fraunces weights and styles
     `app_theme.dart` really uses, drop the rest, subset with `pyftsubset`
     (Latin + German + IPA/punctuation used in content) and add a coverage test that every
     character in `assets/content/*.json` is in the subset fonts; timezone package: use
     `latest_10y.dart` instead of `latest.dart` in `local_notification_reminder.dart`.
     Then build the release APK and check: `aapt2 dump permissions` (no INTERNET),
     `aapt2 dump badging`, `apksigner verify`, 16 KB page alignment, size vs 24.6 MB.
   - Phase 6: "My card" form — does Back with unsaved input discard silently? If so add a
     `PopScope` confirm, with a widget test first. Then the on-device checklist.
   - Phase 7: §13 Definition of Done walk; W8 stale docs (DECISIONS toolchain section,
     reminder UTC-offset claim, HANDOFF cloud-host statements); W9 (app.dart `listenWhen`
     for SpeechAvailability `updateSettings`, Library search timing, Opacity widgets);
     update HANDOFF/README; accusative as the next-feature recommendation; memory file.
5. Commit each coherent unit with a "why" message; push only when Yavor says so.
