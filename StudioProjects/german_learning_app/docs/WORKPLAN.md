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
| Parallel independent startup reads | todo |
| Content parse in `Isolate.run` | todo |
| Orphan scan as one SQL statement | todo |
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
