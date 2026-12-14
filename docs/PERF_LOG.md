# Performance log

Every measurement: date, commit, device, mode, metric, value, note.
Values are medians of 5 runs unless the note says otherwise.

**Report with graphs** (#12): [Stufe Performance Report](https://claude.ai/artifact/Vt37YvytxPh43y5ZTrbHFa)
(private artifact, share it from its Share menu). Its source is
`docs/perf_report.html`; after new measurements, update the data at the
bottom of that file and republish it to the same URL.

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

# Frames on a device, profile mode, 1-year data: 3 runs, medians
python3 tool/perf_frames.py DEVICE_ID

# Cold start (TTID) on a device: release build, AOT-compiled, 5 runs
flutter build apk --release --target-platform android-arm64
python3 tool/perf_startup.py DEVICE_ID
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

### Frames (Mac, emulator)

**Emulator** = `Pixel_9_API_36` (arm64, Android 16) on an Apple M5 Pro.
Build (UI thread) numbers are meaningful for relative comparison; raster
runs through the emulator's GLES translation and is not a device number.

The first runs of the frame benchmark measured almost nothing, and the
harness was fixed before any number was logged: `traceAction` recorded
every VM stream, the API stream's `Dart_StringToUTF8` events overflowed
the ring buffer and only the **last 1.0 s** of the 17 s scenario survived
(63 frames); the default frame policy only drew test-pumped frames; and
the in-memory database ran SQL on the UI isolate, unlike the app. Now:
streams `Dart, Embedder, GC`, `--endless-trace-buffer`, `benchmarkLive`
frame policy, a temp-file database opened with `createInBackground`.
The whole scenario is captured (14 s, ~850 frames).

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| 2026-09-30 | e961397 | emulator | profile | frames captured | 851 | median of 3 (`tool/perf_frames.py`) |
| 2026-09-30 | e961397 | emulator | profile | build 90th / 99th / worst | 1.96 / 3.89 / 6.57 ms | median of 3; 0 missed build budget |
| 2026-09-30 | e961397 | emulator | profile | raster 90th / 99th / worst | 16.8 / 19.3 / 28.5 ms | median of 3; **bimodal**: one run 2.2 / 6.6 ms with 3 misses, two runs ≈ 16.8 ms (one vsync) with 247–365 misses. Emulator GPU, judge on the phone |

### Startup

TTID = `am start -S -W` TotalTime, empty database. Measured with
**release** builds: profile APKs are debuggable, so ART never compiles
their Java/Kotlin side (`status=verify` even after `cmd package compile`)
and their cold starts swing between ~0.7 and ~2.5 s with host load.
"before" = `7adb8dd` (no Phase 2 changes).

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| 2026-09-30 | 7adb8dd | emulator | release, `speed` | TTID cold | 1293 / 1258 ms | two rounds, median of 5 each |
| 2026-09-30 | 1a368c5+ | emulator | release, `speed` | TTID cold | 1311 / 1302 ms | parallel reads, no `Isolate.run`, cheap orphan scan: no change on an empty database |
| 2026-09-30 | 1a368c5+ | emulator | profile | engine → first frame | ≈ 520 ms | `--trace-startup`, warm runs: framework init ≈ 100–150 ms, `main()` to first frame ≈ 400 ms |
| 2026-09-30 | 1a368c5+ | Xiaomi 25113PN0EG / Android 17 | release, uncompiled | TTID cold | 352 ms | one launch right after install, real data (27 cards) |
| 2026-09-30 | 1a368c5+ | – | – | content parse in `Isolate.run` | **reverted** | startup awaits the parse before the first frame, so a background isolate cannot make it earlier; no gain on host (stall 4.4 → 4.6 ms) or emulator TTID |

## Phase 2: startup (host, after commit 3252ded)

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| 2026-09-30 | phase 2 | host | test (JIT) | startup orphan scan | 30.2 → **4.4 ms** | distinct item ids instead of every card row |
| 2026-09-30 | phase 2 | host | test (JIT) | content load + parse (wall) | 39.8 → 35.3 ms | parallel reads + `Isolate.run` |
| 2026-09-30 | phase 2 | host | test (JIT) | content load: longest UI-isolate stall | 4.4 → 4.6 ms | no host gain: the old loop already yielded between files; judge by device TTID |
| 2026-09-30 | phase 2 | host | test (JIT) | ProgressCubit.load | 227.9 ms | unchanged, Phase 3 target |
| 2026-09-30 | phase 2 | host | test (JIT) | all four tabs reload together | 378.9 ms | unchanged, Phase 3 (W3) target |

## Phase 3: data path at scale (Mac)

**Mac** = Apple M5 Pro, `flutter test` (JIT), about 5× faster than the
cloud host above; compare Mac rows only with Mac rows. The benchmark's
second test opens the database with `createInBackground`, like the app,
so SQL runs off the UI isolate. "Stall" is the longest stretch the UI
isolate is blocked (timer-gap method): the part that can drop frames.
Budget: < 16 ms.

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| 2026-09-30 | 8c9b5f0 | Mac | test (JIT) | ProgressCubit.load wall / stall | 51.3 / **17.7 ms** | baseline, background SQL; over budget |
| 2026-09-30 | 8c9b5f0 | Mac | test (JIT) | TodayCubit.load wall / stall | 23.4 / 7.9 ms | baseline |
| 2026-09-30 | 8c9b5f0 | Mac | test (JIT) | all four tabs reload wall / stall | 82.8 / **18.8 ms** | baseline; over budget |
| 2026-09-30 | – | Mac | test (JIT) | slim rows + parallel reads (tried) | Progress stall 17.7 → 21, four tabs 18.8 → 42 ms | **reverted**: fewer columns barely help (drift's per-row cost dominates), and parallel reads deliver all rows at once, so the mapping runs back to back |
| 2026-09-30 | – | Mac | test (JIT) | per query (stall) | 9k pace rows 20.7 ms, 3k timestamps 8.1 ms, COUNT aggregate 2.2 ms | located the cost: rows, not columns |
| 2026-09-30 | phase 3.1 | Mac | test (JIT) | ProgressCubit.load wall / stall | 51.3 → **21** / 17.7 → **6.5 ms** | SQL aggregates: per-day counts, retention, median and per-item median pace; parallel reads |
| 2026-09-30 | phase 3.1 | Mac | test (JIT) | TodayCubit.load wall / stall | 23.4 → **13** / 7.9 → **6.2 ms** | same |
| 2026-09-30 | phase 3.1 | Mac | test (JIT) | all four tabs reload wall / stall | 82.8 → **44** / 18.8 → **~15 ms** | still near budget: W3 next |
| 2026-09-30 | phase 3.1 | emulator | debug | SQL `date(…, 'localtime')` vs Dart `toLocal()` | identical days | Sofia, Kolkata (+5:30), Kathmandu (+5:45), Los Angeles, 40 days across the DST changes |
| 2026-09-30 | phase 3.2 | Mac | test (JIT) | after a session (W3): tabs that reload | 4 → **1** (the visible one) | hidden tabs are marked stale and reload once when opened; UI stall of the burst ≈ 15 ms → one tab's ≈ 6 ms (Today) |
| 2026-09-30 | 840115b | Mac | test (JIT) | `attemptsForItem` (W2 index candidate) | 3.1 / 9.8 / 15 ms wall at 1 / 2 / 3 years, UI stall ≈ 2.2 ms | **false alarm for the app**: no production caller (tests only); `SCAN review_logs` confirmed, but the scan runs on the background isolate. No index, no schema v2 |
| 2026-09-30 | 840115b | Mac | test (JIT) | reads that grow with time, on any screen | **none left** | statistics are aggregates; `attemptsSince` and `sessions()` have no production callers; `allCards` is bounded by course size (1,674 cards for Unit 1), not by time |
| 2026-09-30 | 840115b | Mac | test (JIT) | backup export at 1 year | 243 ms wall, **81 ms UI stall**, 11.4 MB | a rare, explicit action: ~5 dropped frames once. Import decode: 55 ms stall. **Fixed 2026-10-06** (see "Backup off the UI isolate") |

## Phase 4: frames on the phone

**Xiaomi** = Xiaomi 25113PN0EG, Android 17 / HyperOS, display at 120 Hz
during the runs (60/90/120 available), Impeller on Vulkan. Profile
build, the 1-year scenario (`tool/perf_frames.py`). At 120 Hz a frame
has 8.3 ms; the summary's "missed budget" counts use 16.7 ms.

`flutter drive` uninstalls the app when a run ends, and if a normal
install fails it uninstalls and reinstalls: either would delete the
phone's real progress. `tool/perf_frames.py` now builds the APK itself,
installs it with plain `adb install -r`, launches it with an endless
trace buffer and attaches with `--use-existing-app` (no install, stop or
uninstall). Proven on the emulator first: an existing `stufe.sqlite`
survived the run. Before the phone run its database was copied to
`~/StudioProjects/stufe-phone-backups/2026-10-01-before-benchmark/`
(49 cards, 53 answers, 13 sessions, integrity ok).

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| 2026-10-01 | 7ef1da9 | Xiaomi | profile | frames captured | 1,274 | median of 3 (870 / 1,748 / 1,274: the refresh rate changes) |
| 2026-10-01 | 7ef1da9 | Xiaomi | profile | build 90th / 99th / worst | 5.0 / 9.1 / 16.3 ms | median of 3; 1 frame over 16.7 ms in the median run |
| 2026-10-01 | 7ef1da9 | Xiaomi | profile | raster 90th / 99th / worst | 1.5 / 3.1 / 16.4 ms | median of 3: the emulator's 16.8 ms raster was its GPU, not the app |
| 2026-10-01 | 7ef1da9 | Xiaomi | profile | frames over 8.3 ms (120 Hz budget) | 20 of 1,274 (1.6%) | run 3; none over 16.7 ms. Clustered once mid-session; worst = layout 6.7 + build 6.0 + glyph atlas 2.2 (first use) + semantics 3.2 (on in the test harness only). Within budget: not worth code |
| 2026-10-01 | 7ef1da9 | emulator | profile | worst build (first run after install) | 89.9 ms | cold shader/glyph warm-up on the emulator; 16.1 ms on the next run, 16.3 on the phone |

## Phase 5: release engineering and size

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| 2026-10-01 | 872bec7 | Mac build | release arm64 | APK size | 24.67 MB | before |
| 2026-10-01 | 872bec7 | Mac build | release arm64, `--obfuscate --split-debug-info` | APK size | **23.30 MB** (−1.38 MB) | `libapp.so` 8.7 → 7.3 MB; symbols 3.9 MB in `build/symbols`. 16 KB aligned, no INTERNET; runs on the emulator over existing data |
| 2026-10-01 | dce7b72+ | Mac build | – | Noto Sans ×4 (uncompressed) | 2,533 → **731 KB** | subset to Latin, IPA, Cyrillic, punctuation; coverage test |
| 2026-10-01 | dce7b72+ | Mac build | release arm64, obfuscated | APK size | 23.30 → **22.47 MB** | total since the start of Phase 5: 24.67 → 22.47 MB (−2.2 MB, −9%). No INTERNET, 16 KB aligned, minSdk 24 / target 36 |
| 2026-10-01 | – | – | – | `timezone` `latest_10y` (W6) | ~190 KB less data | **not worth it**: its transitions end ~2030 (5 years past 2025 data); after that the reminder would drift an hour at DST unless the package is updated |
| 2026-10-01 | c21b112 | Mac build | release, obfuscated | App Bundle | 60.6 MB | builds; all ABIs (Play serves one per device) |

## Phase 7: smaller items (W9)

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| 2026-10-01 | 5804f64 | Mac | test | TTS engine calls when 3 study settings change | 3 → **0** | `listenWhen` on the four voice fields; a slider drag no longer calls the native engine on every step |
| 2026-10-01 | 5804f64 | Mac | test (JIT) | Library search, one keystroke, 692 entries (300 own cards), 1-year data | 3.4–4.4 ms, UI stall ≤ 3.6 ms | **not worth it**: no debounce (it would add lag and code for a few ms) |
| 2026-10-01 | 5804f64 | – | – | the two `Opacity` widgets | static dimming of unchosen options | **not worth it**: not animated, not in a list; phone raster 99th 3.1 ms |

## Pronunciation audio research (2026-10-02)

Research only; nothing in the app changed. Details in `docs/TTS_RESEARCH.md`.

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| 2026-10-02 | 753c4fe | Mac (M5 Pro) | – | Speakable German strings | 1,658 strings, 16,628 chars | all generators × facets × states × 64 seeds; 1.43 M exercises built in 93 s |
| 2026-10-02 | 753c4fe | Mac | – | Full set, 1 voice, speech length | 21.3 min | Piper thorsten-high, untrimmed |
| 2026-10-02 | 753c4fe | Mac | – | Full set, 1 voice, Ogg Opus 24 kbps | **3.94 MB** | trimmed, −18 LUFS; 16 kbps 2.81 MB, 32 kbps 5.07 MB, AAC 32k 6.85 MB, AAC 48k 9.32 MB, MP3 32k 5.40 MB |
| 2026-10-02 | 753c4fe | Mac | release arm64, throwaway app | APK added by just_audio 0.10.6 | **+0.71 MB** | 15,487,490 → 16,194,058 B |
| 2026-10-02 | 753c4fe | Mac | release arm64, throwaway app | APK added by flutter_soloud 5.1.5 | +4.00 MB | → 19,487,750 B |
| 2026-10-02 | 753c4fe | Mac | release arm64, throwaway app | APK added by audioplayers 6.8.1 | +0.17 MB | → 15,652,583 B |
| 2026-10-02 | 753c4fe | Mac (MPS) | – | Render time per clip | Piper 0.01–0.07 s, Qwen3 1.7B 1.6–2.1 s, Chatterbox V3 3.1–3.5 s | 42-item test set |
| 2026-10-02 | 753c4fe | Mac | – | Expected APK with bundled audio | 22.5 → ≈ 29.2 MB (+6.7 MB) | Qwen3 voice ≈ 1.4 × Piper length; estimate, to be measured by the implementation |

## Bundled audio ("Stufe voices", optional) (2026-10-03)

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| 2026-10-03 | 8abd2f6+ | Mac (M5 Pro, MPS) | – | Render, Qwen3-TTS 1.7B Base clone | 1.8 s per clip; 1,734 clips in ~55 min | plus a 12-take retry of 49 failed clips |
| 2026-10-03 | 8abd2f6+ | Mac | – | Audio in the APK | **3.79 MB** (1,712 Ogg Opus 24 kbps clips, 1,640 strings) | Jonas: all strings; Lena: 72 rotation strings; 18 strings held back for the phone voice |
| 2026-10-03 | 8abd2f6+ | Mac build | release arm64, obfuscated | APK size | 22.54 → **27.59 MB** (+5.05 MB) | estimate was +6.7 MB; no INTERNET, 16 KB aligned; CI budget 24.0 → 28.5 MB |
| 2026-10-03 | 8abd2f6+ | Pixel_9_API_36 emulator | release | Clip load → decoder ready | ~30 ms (ExoPlayer init → Opus decoder configured), output starts within ~50 ms | from logcat; Flutter → platform channel not included |
| 2026-10-03 | 8abd2f6+ | Pixel_9_API_36 emulator | release | Players per session | 1 (was 1 per clip) | `pause()` instead of `stop()` before the next clip keeps ExoPlayer alive |

## Release stripping (#20) (2026-10-04)

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| 2026-10-04 | 6ef308d | Mac build | release arm64, obfuscated | gen_snapshot `app.so` → `libapp.so` in the APK | 11,854,608 → **7,734,152 B** | AGP `stripReleaseDebugSymbols` removes `.debug_*`, `.symtab`, `.strtab`; same build ID |
| 2026-10-04 | 6ef308d+ | Mac build | release arm64, obfuscated | APK size with `--extra-gen-snapshot-options=--strip` | 27,590,235 → **27,590,235 B** (±0) | `libapp.so` and split debug info byte-identical; only the DWARF warning goes away |

## Per-screen: tap → content (#11) (2026-10-04)

How long from a tap until the screen's content is on the display, for
every screen, with the 1-year dataset. "Before" is `7adb8dd` (before the
optimisation pass), "after" is `b98ad34`. Both run the same benchmark:
`integration_test/perf_screens_test.dart` and the same seed were copied
into a worktree of `7adb8dd` and compiled there unchanged.

- **Method.** Profile build, 5 fresh launches per commit, medians. Each
  step takes `Timeline.now` before the tap, then polls between frames
  (every 2 ms, never forcing a frame) until the content is built and no
  loading spinner is on screen. "Visible" is the raster end of the first
  frame that contained the content, from the engine's own `FrameTiming`,
  minus the tap. A real finger's touch → Dart latency is not included.
  Every screen is opened once per launch, so these are first opens in a
  fresh process; the last three steps are the reloads after a session.
- **Frames over budget** counts frames in the step (until the screen is
  quiet again, including the tap ripple) whose build or raster took
  longer than one refresh: 8.3 ms on the Xiaomi (120 Hz), 16.7 ms on the
  emulator (60 Hz).
- **Safe on the phone.** `tool/perf_screens.py` builds the benchmark as a
  separate app, `dev.yyn192.stufe.perf`; Stufe and its data were not
  touched.
- Raw runs (every step, every metric): `docs/perf_data/*.json`.
  Re-run: `python3 tool/perf_screens.py DEVICE_ID [--source DIR]`, then
  `python3 tool/perf_screens.py --compare BEFORE.json AFTER.json`.

**Xiaomi 25113PN0EG, Android 17, 120 Hz** (the phone):

| Step | visible ms | change | frames over budget |
|---|---|---|---|
| Today (first frame) | 72.4 → **44.3** | -39% | 1 → 1 |
| Learn | 38.1 → **56.7** | +49% | 0 → 0 |
| Topic | 62.3 → **59.1** | -5% | 0 → 0 |
| Topic → back | 12.7 → **11.5** | -9% | 0 → 0 |
| Library | 71.5 → **60.7** | -15% | 1 → 0 |
| Word page | 40.9 → **28.2** | -31% | 1 → 1 |
| Word page → back | 12.6 → **10.6** | -16% | 0 → 0 |
| Progress | 198.8 → **99.3** | -50% | 0 → 1 |
| Today | 14.4 → **11.3** | -22% | 0 → 0 |
| Settings | 30.2 → **22.6** | -25% | 1 → 1 |
| Settings → back | 9.8 → **8.2** | -17% | 0 → 0 |
| Session start | 82.1 → **81.0** | -1% | 0 → 0 |
| Session summary | 27.9 → **22.1** | -21% | 0 → 0 |
| Today after a session | 10.4 → **9.0** | -13% | 0 → 0 |
| Progress after a session | 14.7 → **13.1** | -11% | 0 → 0 |
| Library after a session | 13.2 → **11.7** | -11% | 0 → 0 |

**Pixel_9_API_36 emulator, 60 Hz:**

| Step | visible ms | change | frames over budget |
|---|---|---|---|
| Today (first frame) | 82.3 → **103.1** | +25% | 8 → 9 |
| Learn | 73.4 → **64.5** | -12% | 21 → 17 |
| Topic | 66.6 → **61.0** | -8% | 8 → 7 |
| Topic → back | 26.8 → **27.6** | +3% | 8 → 5 |
| Library | 38.7 → **50.7** | +31% | 17 → 18 |
| Word page | 46.0 → **40.6** | -12% | 8 → 8 |
| Word page → back | 27.7 → **23.9** | -14% | 7 → 8 |
| Progress | 109.5 → **65.8** | -40% | 22 → 22 |
| Today | 24.6 → **30.0** | +22% | 24 → 22 |
| Settings | 34.7 → **32.3** | -7% | 6 → 6 |
| Settings → back | 30.0 → **29.0** | -3% | 9 → 8 |
| Session start | 77.2 → **78.6** | +2% | 15 → 9 |
| Session summary | 35.5 → **34.9** | -2% | 0 → 11 |
| Today after a session | 12.6 → **26.0** | +107% | 0 → 7 |
| Progress after a session | 20.6 → **22.3** | +8% | 0 → 21 |
| Library after a session | 14.3 → **21.8** | +52% | 0 → 0 |

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| 2026-10-04 | 7adb8dd → b98ad34 | Xiaomi | profile | slowest screen, tap → visible | Progress 198.8 → **99.3 ms** | budget 300 ms; every screen within it on both commits |
| 2026-10-04 | 7adb8dd → b98ad34 | Xiaomi | profile | Today, first frame of content | 72.4 → **44.3 ms** | from `pumpWidget`, after bootstrap |
| 2026-10-04 | 7adb8dd → b98ad34 | Xiaomi | profile | Learn, first open | 38.1 → 56.7 ms | ranges overlap (35–47 vs 26–68 ms). Learn's code is identical in both commits. Traced 2026-10-06 ("Learn, first open: traced"): not a measurable regression |
| 2026-10-04 | 7adb8dd → b98ad34 | Xiaomi | profile | frames over 8.3 ms per step | 0–1 on both commits | worst build 15.4 ms (Today, first frame); raster ≤ 8.2 ms |
| 2026-10-04 | 7adb8dd → b98ad34 | emulator | profile | slowest screen, tap → visible | Progress 109.5 → **65.8 ms** | |
| 2026-10-04 | 7adb8dd → b98ad34 | emulator | profile | Today after a session | 12.6 → 26.0 ms | runs 9–24 vs 20–35 ms. Expected from W3: `7adb8dd` reloaded every tab while the summary was up, now Today reloads when it is shown. Not seen on the phone (10.4 → 9.0 ms); Library (+12 ms here, −11 ms on the phone) is noise |
| 2026-10-04 | 7adb8dd → b98ad34 | emulator | profile | frames over 16.7 ms | 0–24 per step, both commits | all raster (build ≤ 6.6 ms), 0 or ~20 per step from run to run: the emulator's host GPU, not the app |

## E28 and E29: frames (2026-10-06)

`integration_test/perf_grammar_test.dart`: Learn → the accusative topic →
its session, then the Perfekt topic → its session, 15 answers each, with
the 1-year dataset (E28 and E29 come from due cards and the topic
extras; the headless twin checks both are reached). Profile build,
`tool/perf_frames.py … --target`, 3 runs, medians. The general session
benchmark ran right after, same commit and emulator, as the reference.
Emulator raster is its host GPU (see Phase 0); judge build times.

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| 2026-10-06 | fa46822+ | emulator | profile | grammar sessions: frames | 831 | median of 3 (830 / 831 / 850) |
| 2026-10-06 | fa46822+ | emulator | profile | grammar sessions: build 90th / 99th / worst | 2.6 / 6.4 / 16.1 ms | 1 frame over 16.7 ms in the median run (0 in run 3) |
| 2026-10-06 | fa46822+ | emulator | profile | grammar sessions: raster 90th / 99th | 18.4 / 20.1 ms | bimodal by run (one run 6.0 / 17.8): emulator GPU |
| 2026-10-06 | fa46822+ | emulator | profile | reference, general session: build 90th / 99th / worst | 3.7 / 14.9 / 32.3 ms | runs 1–2 noisy (8–13 frames over 16.7 ms), run 3 1.7 / 3.8 / 8.0 ms with none: host load on the Mac, not a regression (e961397: 1.96 / 3.89 / 6.57). Confirm on the phone |
| 2026-10-06 | fa46822+ | – | – | E28 / E29 screenshots (light, dark, 1.6× text, answered) | no overflow, no clipping | `integration_test/grammar_views_test.dart` on the emulator |

## Backup off the UI isolate (2026-10-06)

The Phase 3 row "backup export at 1 year: 81 ms UI stall, not fixed" is
fixed. Export reads and encodes in a short-lived isolate
(`computeWithDatabase`); the file is decoded with `Isolate.run`; restore
works from the file's text, so decoding, row parsing and the inserts run
in the background too (only the string crosses isolates). Measured with
`test/benchmark/one_year_test.dart` (background SQL, 1-year data, median
of 5); the round trip with the app's own `driftDatabase` setup passed on
the emulator (`integration_test/backup_isolate_test.dart`).

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| 2026-10-06 | 421b2ed → this | Mac | test (JIT) | backup export: wall / longest UI stall | 247.9 / 78.7 → **239.3 / 4.2 ms** | same work, now off the UI isolate |
| 2026-10-06 | 421b2ed → this | Mac | test (JIT) | backup import, read the file: wall / stall | 54.5 / 58.0 → **56.2 / 5.0 ms** | `Isolate.run(decode)` |
| 2026-10-06 | 421b2ed → this | Mac | test (JIT) | backup import, restore: wall / stall | 327.1 / 126.8 → **315.8 / 5.8 ms** | before: decode + restore on the UI isolate; now from the text in the background |

## Learn, first open: traced (2026-10-06)

The Xiaomi's per-screen run showed Learn's first open at 38.1 → 56.7 ms
(7adb8dd → b98ad34). Traced without the phone:

- **The code and its data path did not change.** Learn's code is identical
  in both commits. `CourseCubit.load` with a year of data, background
  SQL, median of 10 (Mac), measured with one benchmark compiled at each
  commit: 10.3 ms wall / 6.1 ms UI stall at 7adb8dd, 10.5 / 6.3 at
  b98ad34, 11.0 / 6.7 now (31 accusative and 41 Perfekt cards more). Most
  of it is `repo.allCards` (8.4–8.8 ms), the same at every commit.
- **The phone's frames were cheap in every run:** worst build 2.7–4.4 ms
  (one run 14 ms), raster ≤ 10 ms. The tap → content time is mostly waiting
  for the course reads, so it moves with whatever else the device is
  doing at that moment, not with Learn's own code.
- **The difference is within the noise.** Per-run values: before 35.1 /
  37.6 / 38.1 / 43.6 / 47.5 ms, after 26.4 / 45.9 / 56.7 / 58.6 / 67.7 ms.
  The fastest run of all is an "after" run. Mann–Whitney U = 6 for n = 5 +
  5: p ≈ 0.15, so not significant. The emulator went the other way
  (73.4 → 64.5 ms).
- **Verdict:** no regression shown; within budget (300 ms) either way. No
  code change. A 10-run per-screen pass on the phone would settle it if it
  ever matters (`tool/perf_screens.py PHONE 10`).

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| 2026-10-06 | 7adb8dd / b98ad34 / cbbc7ed | Mac | test (JIT), background SQL | CourseCubit.load wall / stall | 10.3 / 6.1 · 10.5 / 6.3 · 11.0 / 6.7 ms | median of 10, same benchmark at each commit |
| 2026-10-06 | 7adb8dd / b98ad34 / cbbc7ed | Mac | test (JIT), background SQL | repo.allCards wall | 8.4 · 8.5 · 8.8 ms | the bulk of the load |

## Today redesign (2026-10-06, `docs/TODAY_DECISION.md`)

Budget: no more than 10% slower than this baseline, measured the same way.

### Baseline (before any change)

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| 2026-10-06 | 7836e45 | Mac | test (JIT), background SQL | TodayCubit.load wall / stall | **10.8 / 6.0 ms** | `one_year_test.dart`, median of 3 runs (11.9 / 10.7 / 10.8 wall; 6.3 / 6.0 / 6.0 stall); same-isolate wall 11.6–11.8 ms |
| 2026-10-06 | 7836e45 | Mac | test (JIT), background SQL | all four tabs reload wall / stall | 43.8 / 14.3 ms | same runs (median) |
| 2026-10-06 | 7836e45 | emulator (Pixel 9, API 36) | profile | Today (first frame) visible / settled | **62.8** / 351.9 ms | `tool/perf_screens.py emulator-5554 5 --label today-before`, median of 5; worst build 7.6 ms |
| 2026-10-06 | 7836e45 | emulator | profile | Today (tab) visible | **21.4 ms** | same run |
| 2026-10-06 | 7836e45 | emulator | profile | Today after a session visible | **28.3 ms** | same run; worst build 1.4 ms |

### After the redesign: Today's load (Mac, test JIT, background SQL, one-year seed)

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| 2026-10-06 | 9e3b0e1 | Mac | test (JIT) | TodayCubit.load wall / stall | 10.8 → **17.3 / 6.9 ms** | first build of the new page: median of 3; over budget (+60% wall) |
| 2026-10-06 | 9e3b0e1 | Mac | test (JIT) | per part, wall / stall | studiedDays 8.7 / 2.4; allCards 9.3 / 6.7; mean recall 1.4 (Dart); mastery ×19 0.4; each small aggregate 0.2–0.4 | located: `date(reviewed_at, 'localtime')` over every attempt (36k rows, grows each year) |
| 2026-10-06 | – | Mac | test (JIT) | studiedDays alternatives, wall | localtime GROUP BY 7.3; UTC-hour buckets (substr) 3.8; row-count fingerprint 0.1 | hour buckets rejected: still a growing scan, and wrong for half-hour zones |
| 2026-10-06 | this | Mac | test (JIT) | TodayCubit.load wall / stall | 17.3 → 12.7 / 6.9 → 6.3 ms | past studied days cached in the repository (keyed by day and row counts before today); mean recall only computed when welcoming back |
| 2026-10-06 | this | Mac | test (JIT) | TodayCubit.load wall / stall | 12.7 → 12.2 / 6.3 → 6.4 ms | five single-row aggregates merged into one query (`todayCounts`): drift runs queries one after another on its connection; median of 5 |
| 2026-10-06 | 7836e45 vs this | Mac | test (JIT) | TodayCubit.load wall / stall, **interleaved** | **11.5 / 6.4 → 11.8 / 6.3 ms** (+2.6% / −1.6%) | the fair comparison: old and new benchmark run alternately, 5 each (old: 11.6 11.6 11.3 11.5 10.8; new: 12.4 15.2 11.8 11.8 11.5). Within budget |

### After the redesign: per screen on the emulator (profile, median of 5)

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| 2026-10-06 | 7836e45 → dc1afb1 | emulator | profile | Today (first frame) visible | **62.8 → 52.5 ms** (−16%) | runs before 64.7 66.2 45.6 62.8 55.8; after 157.7 58.5 39.9 52.5 36.1 (run 1 was the fresh install's first launch); worst build 7.6 → 5.5 ms |
| 2026-10-06 | 7836e45 → dc1afb1 | emulator | profile | Today (tab) visible | 21.4 → 23.9 ms (+12%) | **noise**: before 21.4 10.9 26.9 15.5 32.6, after 23.9 28.4 20.9 23.8 24.4; ranges overlap, worst build 3.2 → 3.0 ms |
| 2026-10-06 | 7836e45 → dc1afb1 | emulator | profile | Today after a session visible | **28.3 → 25.5 ms** (−10%) | frames over budget 5 → 0; worst build 1.4 → 4.1 ms (the plan's strike-through and the hero cross-fade, 200 ms) |
| 2026-10-06 | 7836e45 → dc1afb1 | emulator | profile | Today settled (first frame / after a session) | 352 → 518 / 315 → 564 ms | longer on purpose: the 150 ms content fade and the 200 ms strike-through and hero cross-fade (§10 motion). Off with reduced motion |

### After the redesign: release APK (arm64, obfuscated, stripped, release key)

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| 2026-10-06 | 7836e45 → dc1afb1 | Mac | release build | APK size | 27,726,786 → **27,808,898 B** (+80 KB, +0.3%) | `quick_actions` (Java plugin + shortcut drawable) and the new Today code; libapp.so 7.93 MB |
| 2026-10-06 | dc1afb1 | Mac | release build | permissions / 16 KB / signer | no INTERNET; aligned; release key `4746e20e…` | ACCESS_NETWORK_STATE comes from `androidx.media3` (just_audio, since 2026-10-03), not from this change; `quick_actions_android` declares no permission |

## Streak and XP (2026-12-01, PR #44)

`StudyRepository.xpTotal` sums every graded first attempt on each Today
and Progress load. Measured with `flutter test --tags benchmark
--run-skipped test/benchmark/one_year_test.dart` (1,754 cards, 36,917
review logs, in-memory DB). One run of the benchmark (each value a median
of 5); not interleaved with the commit before the PR, so the cubit loads
below are a reading, not a before/after comparison.

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| 2026-12-01 | a6f6ed4 | Mac | test (JIT) | repo.xpTotal | **1.3 ms** | one `SUM(CASE …)` over `review_logs` where `first_attempt = 1 AND rating IS NOT NULL`; no cache needed at this size |
| 2026-12-01 | a6f6ed4 | Mac | test (JIT) | TodayCubit.load wall (same isolate / background SQL, UI stall) | 14.6 / 14.4 ms, stall 6.1 ms | now also reads studied days for the streak and `xpTotal` |
| 2026-12-01 | a6f6ed4 | Mac | test (JIT) | ProgressCubit.load wall (same isolate / background SQL, UI stall) | 21.6 / 21.0 ms, stall 6.2 ms | adds studied days and `xpTotal` to its parallel reads |
| 2026-12-01 | a6f6ed4 | Mac | test (JIT) | all four tabs reload together (same isolate / background SQL, UI stall) | 61.1 / 51.5 ms, stall 10.1 ms | |

Not measured (2026-12-02): the background `studiedDays` read that a
session starts at its first item (for the streak in the summary), and the
notification plugin start after the first frame (`onOpened`, without the
time-zone database). Both run off the startup path; time them on the
phone with `tool/perf_screens.py` before quoting a number.

## Typography v2: fonts and APK size (2026-12-09, #69)

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| 2026-12-09 | e6527e4 | Mac build | release arm64, unobfuscated, debug-signed | APK size | 29,394,762 B | before: Noto Sans ×4 + Fraunces ×3 |
| 2026-12-09 | b4d860c | Mac build | release arm64, unobfuscated, debug-signed | APK size | **29,265,242 B** (−129,520 B, −0.4%) | after: Source Serif 4 ×5 + Stufe Sans ×3 |
| 2026-12-09 | e6527e4 → b4d860c | Mac | – | bundled font bytes | 962,292 → 963,604 B | the serif subset is German-only; Noto's Cyrillic is kept only in Stufe Sans |
| 2026-12-09 | 4927cf5 | Mac build | release arm64, unobfuscated, debug-signed | APK size | **29,265,242 B** (−129,520 B vs e6527e4; ±0 vs b4d860c) | final branch tip of this work; same byte count as b4d860c although Dart code changed (cause not investigated); `libapp.so` 9,503,624 B |
| 2026-12-09 | 4927cf5 | Mac | – | bundled font bytes (`cat assets/fonts/*.ttf \| wc -c`; `du -ch`: 964K) | 963,604 B | unchanged since b4d860c |

All three APKs were built in clean git worktrees (no `android/key.properties`,
so the debug key signed them). Frame time and cold start on the phone:
not measured.

## Answer sounds bundled: APK size (2026-12-13)

`assets/sounds/` was missing from `pubspec.yaml` since `c810dbb`, so no
build had the four answer sounds. Both APKs below were built one after
the other in clean git worktrees with the flags of CI's "Release APK
checks" (no `android/key.properties`, so the debug key signed them).

| Date | Commit | Device | Mode | Metric | Value | Note |
|---|---|---|---|---|---|---|
| 2026-12-13 | bb887d5 | Mac build | release arm64, obfuscated, debug-signed | APK size | 27,480,364 B | before: no `assets/sounds/` entry |
| 2026-12-13 | 6e65fe3 | Mac build | release arm64, obfuscated, debug-signed | APK size | **27,533,766 B** (+53,402 B, +0.2%) | four WAV files, 52,654 B of audio files; budget 28.5 MB |
| 2026-12-13 | 6e65fe3 | Pixel 9 emulator, API 36 | release | frames in the answer-sound `AudioTrack` after one right answer | 5,292 | the length of `correct.wav`; from logcat. Nobody listened to it |
