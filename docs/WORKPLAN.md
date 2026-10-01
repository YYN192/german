# Workplan: optimise and finish (docs/OPUS_PROMPT.md)

Status: `todo` · `doing` · `done` · `skipped – reason` · `needs Mac – reason`.

Phases 0–2 started in the **cloud container** (no Android SDK or device)
and continued on the Mac on 2026-09-30, with the `Pixel_9_API_36`
emulator and Yavor's Xiaomi (wireless adb). Host numbers in
`docs/PERF_LOG.md` are for before/after comparison on the same machine
only.

A fresh session resumes by reading this file, `docs/PERF_LOG.md`,
`docs/HANDOFF.md` and `git log --oneline -20`, then running the gates.

## Phase 0: Orient and baseline

| Task | Status |
|---|---|
| Load skills, read HANDOFF / DECISIONS / CONTENT_GUIDE, create WORKPLAN | done |
| Gates confirm the starting state | done – 0 issues, 367 pass, 40 drift warnings |
| Find device (`adb devices -l`) | done – emulator-5554; Xiaomi 25113PN0EG over wireless adb (see HANDOFF) |
| Startup baseline (`--trace-startup`, 5× `am start -S -W`) | done – release TTID 1.26–1.29 s at `7adb8dd` (emulator); `tool/perf_startup.py` |
| Frame benchmark written (`integration_test/perf_session_test.dart`, `test_driver/perf_driver.dart`) | done – path proven headless by `test/benchmark/perf_scenario_test.dart` |
| Frame baseline run | done – emulator, after fixing the harness (it captured only the last second); `tool/perf_frames.py` |
| 1-year data-path benchmark (`test/benchmark/one_year_test.dart`) | done – baseline in PERF_LOG |
| Size baseline | done for fonts/content; APK size quoted from the Mac build |

## Phase 1: Correctness

| Task | Status |
|---|---|
| W1 cross-event race in SessionBloc (test first) | done – real bug: Continue + Finish saved the answer twice; one sequential handler |
| W5 Stopwatch for response time; Clock in word detail | done – no `DateTime.now()` left in `lib/` outside `core/time` |
| Test DB leak in `test/helpers/fakes.dart` | done – drift warnings 40 → 0 |
| Smoke integration test on the emulator | done – passes |

## Phase 2: Startup (W4)

| Task | Status |
|---|---|
| Parallel independent startup reads | done – settings and content load together (`bootstrap.dart`) |
| Content parse in `Isolate.run` | skipped – reverted: startup awaits the parse before the first frame, so an isolate cannot make it earlier; no gain on host or emulator TTID |
| Orphan scan as one SQL statement | done – distinct item ids only, second query only when something is orphaned: 30.2 → 4.4 ms; new test in `srs_usecases_test.dart` |
| Launch/splash colours, light + dark, pre-12 + 12+ | done – `app_background` colour + `values-v31` / `values-night-v31` |
| TTID before/after on device, no white flash | done – emulator 1.3 s release (no change vs `7adb8dd` on an empty DB), Xiaomi 0.32–0.48 s; frame-by-frame flash check on the phone still to do |

## Phase 3: Data path at scale (W2, W3)

| Task | Status |
|---|---|
| Fix load paths over budget (benchmark-driven) | done – SQL aggregates: Progress UI stall 17.7 → 6.5 ms, Today 7.9 → 6.2 ms (Mac, background SQL) |
| `idx_logs_item` + schema v2 migration + migration test + v1 backup import test | skipped – false alarm: `attemptsForItem` has no production caller; no schema change |
| W3 ProgressChanges fan-out | done – hidden tabs reload when shown (`ReloadWhenShown`); 4 reloads → 1 |

## Phase 4: Frames

| Task | Status |
|---|---|
| Re-run frame benchmark, fix misses | done – Xiaomi at 120 Hz: build 90th/99th 5.0/9.1 ms, raster 1.5/3.1 ms, 1.6% over 8.3 ms, none over 16.7 ms; no code change. `tool/perf_frames.py` made safe (it never lets `flutter drive` install or uninstall) |

## Phase 5: Release engineering and size (W6, W7)

| Task | Status |
|---|---|
| W7 key.properties signing with debug fallback | done – keystore creation is Yavor's (HANDOFF → Signing) |
| W7 documented release command with `--obfuscate --split-debug-info` | done – 24.67 → 23.30 MB; enum names safe |
| W6 fonts: drop unused weights, subset, coverage test | done – all four weights are used; subset 2,533 → 731 KB, cmap coverage test |
| W6 timezone data file | skipped – not worth it: `latest_10y` ends ~2030, then the reminder would drift at DST |
| Final release APK + checks (permissions, 16 KB, badging, apksigner, size), App Bundle | done – 22.47 MB, no INTERNET, 16 KB aligned, min 24 / target 36, debug key until Yavor's key exists; AAB builds |

## Phase 6: Android platform checks

| Task | Status |
|---|---|
| "My card" back with unsaved input (code + test) | done – real bug: Back discarded typed input silently; now "Discard this card?" unless nothing changed |
| Edge-to-edge (3-button and gesture navigation) | done – real bug: last rows of pushed pages under the nav bar; fixed with `withBottomInset`, test + emulator screenshots |
| Backup via share sheet and file picker on the phone | done – Yavor's export → uninstall → import on 2026-10-01: same due count (40) and answers (53) after |
| Predictive back (gesture navigation, Android 16) | done – the back swipe asks "Finish this session?" and "Discard this card?" (after closing the keyboard); no change needed |
| Font scale 2.0 (emulator) | done – real bug: chart date labels clipped (2 px at 1×, half at 2×); now measured. Other screens wrap and grow without overflow |
| TTS voice, STT permission flow, reminder on HyperOS, TalkBack | todo – needs Yavor's hands |

## Phase 7: Finish and hand off

| Task | Status |
|---|---|
| §13 Definition of Done walk | todo |
| W8 stale docs; HANDOFF, DECISIONS, README, WORKPLAN | todo |
| W9 smaller items | done – speech `listenWhen` (3 → 0 TTS calls); Library search 3.4–4.4 ms with 300 own cards: no debounce; `Opacity` static: left |
| `code-review-graph update` | todo |
| Memory file `~/.claude/projects/-Users-yavor/memory/stufe-german-app.md` | todo (project memory for this repo is kept) |
| Next-feature recommendation (accusative) in HANDOFF | todo |

## Done outside the plan (2026-09-30)

Library article badges on one line (`GenderBadge.slotWidth`), "1 entry"
counts, the duplicate y-axis label on Progress charts, README with
screenshots, CI (`.github/workflows/ci.yml`), `main` as the only branch.

## Next session: start here

Read this file, `docs/PERF_LOG.md`, `docs/HANDOFF.md` and
`git log --oneline -20`, then run the gates. Next, in order:

1. **Phase 6** device checks (several need Yavor's hands), then
   **Phase 7** (DoD walk, W8 docs, W9).
2. When Yavor wants it: his release key (HANDOFF → Signing) and the
   one-time backup → uninstall → install → import on the phone.
4. Known risk: `flutter_tts` applies the Kotlin Gradle Plugin, which a
   future Flutter will reject.
5. Optional: backup export freezes the UI ~80 ms (Mac) at 1 year; fixing
   it means snapshot + encode off the UI isolate together.
