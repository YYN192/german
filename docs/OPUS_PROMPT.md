# Stufe: optimise and finish (prompt for Claude Opus 5.5, max effort)

> **For Yavor, before you paste this.** Open a new Claude Code session with
> its working directory set to `~/StudioProjects/german_learning_app`.
> Choose **Opus 5.5** and set effort to **max** in the Code tab's model
> picker. Anthropic's docs describe `max` as "no constraints on token
> spending" and recommend `xhigh` for long-running agentic work, so `xhigh`
> is a reasonable fallback if max runs too slowly for you. Plug the Xiaomi in
> over USB with USB debugging on, or start the `Pixel_9_API_36` emulator.
> Stop Android Studio's own `flutter run` first, because it holds Flutter's
> startup lock and every command will stall behind it. Then paste everything
> below the line.

---

You are picking up **Stufe**, an offline German course for Android. It is
built with Flutter, BLoC and Clean Architecture, and it lives in this
repository. It belongs to Yavor, a computer-science student in Sofia who is
learning German from his Bulgarian course handouts and uses this app every
day on a Xiaomi 17 running HyperOS. Your job has two parts. First, make the
app **fast, lean and release-ready on real Android hardware**, proving every
gain with numbers. Second, **finish the build plan**: close every item in
the brief's Definition of Done that is still open, and bring the docs up to
date so the next session can start cold.

This prompt is long on purpose. Read all of it before your first tool call.
Most of it is context you would otherwise have to rediscover, and the rest
states what counts as done.

## 1. Skills: load these first, in this order

These live in `~/.claude/skills/`. Load them with the Skill tool before you
write or review any Dart, Gradle or manifest code:

1. **`flutter-android-perf`** is the governing skill for this task. It owns
   the measure-first loop, the performance budgets, BLoC/drift/isolate cost
   patterns, Android release engineering, and the definition of done for
   performance work. Its `references/` files (`measurement.md`,
   `bloc-and-dart.md`, `android-release.md`) hold the exact commands and code
   shapes; load each one when you reach the phase that needs it. When this
   prompt says "per the skill", it means that skill.
2. **`flutter-bloc`** owns architecture: feature-first folders, the
   domain/data/presentation boundaries, BLoC/Cubit conventions, sealed states,
   and responsive layout. Performance work must never break those
   boundaries. Heavy work moves to the correct layer; it doesn't leak into
   widgets.
3. **`flutter-distinctive-design`** covers anything visual (the launch/splash
   colours, a changed widget). The app already has a committed look (Noto
   Sans + Fraunces, cream `#FAF6EE` background, gender colours plus shapes).
   Keep it.
4. **`flutter-tester`**, only for test structure. Its examples use Riverpod
   and Mockito; this project uses `bloc_test` + `mocktail` with
   Given-When-Then names. Follow the project, not the skill's examples.

If a skill and this prompt disagree, this prompt wins for this repository,
and you record the deviation in `docs/DECISIONS.md`.

## 2. Ground truth: what already exists (verified 2026-09-30)

Treat this section as a head start, not as gospel. Re-verify anything you
act on: open the file before you change it, and run the command before you
quote its output.

**Product.** Stufe teaches Unit 1 of German in English: the alphabet, letter
sounds, der/die/das with plurals, personal pronouns, du/Sie, and
present-tense conjugation. It has 638 content items across 14 JSON files in
`assets/content/lesson01/`, plus `course.json`. Scheduling uses FSRS
(`fsrs` 2.x) behind a scheduler interface. There are 27 exercise types
(E01–E27), a ladder from recognition to typed production, leech handling, a
Sound lab, a Library, Progress statistics, Settings, JSON backup/restore, an
optional daily reminder, on-device TTS (`flutter_tts`) and STT
(`speech_to_text`), and learner-made cards. The design deliberately avoids
gamification (research table in `docs/RESEARCH.md`).

**Docs you must read (in this order).** Read `docs/HANDOFF.md` (status, how
to build, gotchas), `docs/DECISIONS.md` (every deviation and judgement call,
about 3.7k words), and `docs/CONTENT_GUIDE.md`. Read `docs/BRIEF.md` (the
original 24k-word build brief) only where you need it: §1 hard constraints,
§4 engine, §6 architecture, §11 quality gates, §12 milestones, §13
Definition of Done. `docs/RESEARCH.md` explains why the learning design is
the way it is. Don't "optimise" anything that the research table justifies.

**Code map.** There are about 25k lines of Dart in `lib/`, not counting the
generated `app_database.g.dart`. `lib/app/` holds DI (GetIt), bootstrap,
go_router with a `StatefulShellRoute.indexedStack` (four tabs: Today, Learn,
Library, Progress), and `StufeApp`. `lib/core/` holds Result, Rng, Clock,
text normalisation/diff, theme tokens, shared widgets and the
`ProgressChanges` signal. `lib/db/` is drift, schema version 1, nine tables.
The features are content, srs, practice (the largest), today, learn,
library, progress, settings, backup and speech. Tests mirror `lib/`; the
helpers are in `test/helpers/`.

**Toolchain on this Mac.** Flutter 3.47.5 stable, Dart 3.13.4, DevTools
2.60.0. The Android SDK is at `~/Library/Android/sdk` with build-tools
36.0.0/36.1.0/37.0.0 and one AVD, `Pixel_9_API_36`. AGP is 9.1.0 and Kotlin
2.4.0. `code-review-graph` is installed and a graph of this repo was built
on 2026-09-30.

**Verified state of the gates:**
- `flutter analyze`: **0 issues**.
- `flutter test`: **all 367 pass** (≈ 11 s). Tests that open an in-memory DB
  print a drift warning ("created the database class AppDatabase multiple
  times"), because `test/helpers/fakes.dart:144` opens a new
  `AppDatabase(NativeDatabase.memory())` per app test and nothing closes the
  previous one. It's harmless, but it is noise and it skews timing.
- **The app was originally built in a cloud container with no Android SDK.**
  M0–M7 were all verified headless only. On this Mac, a debug APK was built
  on 2026-09-29 (104 MB). On 2026-09-30 a **release** APK was built
  successfully for the first time:
  `flutter build apk --release --target-platform android-arm64
  --analyze-size` took 1 min 27 s and produced a **24.6 MB** APK. That
  release APK has **no INTERNET permission** (correct), passes the **16 KB
  alignment** check (`zipalign -c -P 16`), has minSdk 24, targetSdk 36, and
  is **signed with the debug key**. It requests RECORD_AUDIO,
  RECEIVE_BOOT_COMPLETED, VIBRATE, POST_NOTIFICATIONS and the AndroidX
  dynamic-receiver permission.
- Size breakdown of that APK: `libflutter.so` 11.7 MB, `libapp.so` (Dart
  AOT) 8.7 MB, `libsqlite3.so` 1.7 MB, **four Noto Sans TTFs at ~630 KB each
  (~2.5 MB)**, three Fraunces TTFs at ~75 KB each, `classes*.dex` ~1 MB. The
  largest Dart packages are `flutter` 3 MB, `stufe` 948 KB, `timezone`
  264 KB (it imports `package:timezone/data/latest.dart`, the full tz
  database) and `fl_chart` 126 KB.
- **Never done on a device:** the integration test
  (`integration_test/app_smoke_test.dart`) on the emulator/phone, any
  profile-mode frame or startup measurement, real TTS voices, real speech
  recognition, the reminder on HyperOS, a backup round trip through the
  Android share sheet and file picker, and TalkBack on a physical device.

## 3. Weak-point register (from a read-only audit; verify each before fixing)

These are findings, not orders. For each one, confirm it in the code, decide
whether it is real at Stufe's scale, fix it if it is, and log the outcome
(fixed / not worth it / false alarm) in `docs/PERF_LOG.md` or
`docs/DECISIONS.md`. They are ordered by how much they matter.

**W1. Cross-event race in `SessionBloc`. Correctness, high.**
`lib/features/practice/presentation/bloc/session_bloc.dart:50-57` registers
each event with its own `transformer: sequential()`. `bloc_concurrency`
transformers apply **per handler**, so `AnswerSubmitted`,
`FeedbackContinued`, `LeechResolved` and `SessionFinishRequested` can
interleave with each other at every `await`. `SpeechAttemptLogged` has no
transformer at all. All of them mutate shared fields (`_queue`,
`_latestCards`, `_done`, `_graded`, `_finished` …). The existing
"double-submit guarded" test only covers two events of the same type.
Write a failing `bloc_test` first: suspend the first handler on a
`Completer` in a fake repository, add a second event of a different type,
and assert the serial state sequence. Then fix it the way the skill
describes (one `on<SessionEvent>` with `sequential()` and an exhaustive
`switch`, or an equivalent guard). Keep the existing behaviour: answers are
saved on Continue, and Finish during feedback still saves the pending
answer.

**W2. Everything loads everything, and it grows forever. Scale, high over
time.** `TodayCubit.load` (`today_cubit.dart:109-115`), `ProgressCubit.load`
(`progress_cubit.dart:127-131`), `CourseCubit` (`course_cubit.dart:100-102`),
`LibraryCubit.load` and several use cases call `allCards()`, which reads
every study card, plus `attemptsSince(30 or 90 days)` in serial awaits.
They map every row into entities on the UI isolate and then count and sort
in Dart. `speechStats()` (`study_repository_impl.dart:350`) loads every
speech attempt to count two numbers. `attemptsForItem` filters
`review_logs.item_id`, which has no index (only `card_id` and `reviewed_at`
are indexed). On day 1 this costs nothing. After a year of daily use there
are roughly 20–40k review logs and 1–2k cards. `DECISIONS.md`'s own 30-day
simulation already reaches ~1,040 cards and 120–130 due reviews a day. Build
the 1-year benchmark from the skill first, measure every load path against
it, then fix what is over budget. Candidates: SQL aggregates, `selectOnly`,
an `idx_logs_item` index with a schema-v2 migration and migration test, and
parallel reads.

**W3. `ProgressChanges` fan-out. Jank at the worst moment, medium.** The
shell uses `indexedStack`, so all four tab cubits stay alive. Each listens to
`ProgressChanges` (`core/events/progress_changes.dart`) and reloads
immediately when a session finishes, which is exactly when the summary is on
screen. That means four full reloads at once (see W2). Measure frames on the
session summary with a 1-year dataset. If they miss budget, make the reloads
lazy (on tab visibility) or coalesced, as the skill describes.

**W4. Startup does all of its work before the first frame. Medium.**
`main.dart` awaits DI, then `bootstrap()` (`app/bootstrap.dart`): settings
load → parse all 15 content JSON files (≈ 350 KB) and build the curriculum
on the UI isolate → load user cards → a full `study_cards` scan to suspend
orphans. Only then does `runApp` run. Until that finishes, the user sees the
launch window, which is **white** (`res/drawable/launch_background.xml`
uses `@android:color/white`) while the app is cream `#FAF6EE`, and there is
no dark variant and no Android 12+ splash theme. Measure TTID/TTFD and
`--trace-startup` first. Then: parallelise the independent reads, move the
content parse into `Isolate.run` (load the strings on the main isolate and
parse them in the isolate), and consider whether the orphan scan can be a
single `UPDATE … WHERE item_id NOT IN (…)` or can run after the first frame.
Fix the launch colours in light and dark (`values-v31`,
`values-night-v31`, `drawable-night`). Re-measure after each step.

**W5. Response timing uses the wall clock. Correctness, medium.**
`session_page.dart:34,51,59,66` measure response time with
`DateTime.now()` differences. Response time drives "slowest items", the
Quick 5 cap and the time estimate. Use a `Stopwatch` (monotonic). Also,
`word_detail_page.dart:349` calls `DateTime.now()` in presentation,
bypassing the injected `Clock` that the rest of the app uses. Route it
through `Clock`.

**W6. Size: fonts and data. Low risk, easy win.** The four Noto Sans TTFs
are the biggest asset we control (~2.5 MB) and are not subset. Flutter only
tree-shakes icon fonts. Check which weights and styles the theme actually
uses (`core/theme/app_theme.dart`) and drop the unused ones. Subset the rest
to the ranges the content and UI need (Latin, Latin-1, Latin Extended-A/B,
IPA Extensions, Spacing Modifier Letters, Combining Diacritical Marks,
general punctuation, arrows used in the UI). Add a **coverage test** that
reads every character from every content JSON file and from
`core/l10n/strings.dart` and asserts each is present in the subset's cmap.
If the test can't parse TTF cmap tables without a new dependency, a
`tool/check_font_coverage.py` run in the gates is acceptable. Record it in
DECISIONS. Also check whether `timezone/data/latest_10y.dart` is enough
(the reminder only needs the local zone). Measure the APK before and after.

**W7. Release engineering is unfinished. Medium, blocks any store upload.**
The release is signed with the debug key (`android/app/build.gradle.kts`,
with a TODO). There is no obfuscation and no split-debug-info, and there is
no documented release recipe for this Mac. Implement the skill's
`key.properties` pattern, falling back to debug signing when the file is
absent so `flutter build apk --release` still works for anyone.
`android/.gitignore` already ignores `key.properties`, `*.jks` and
`*.keystore`; confirm that before the file exists. **Do not generate a keystore or
handle passwords yourself.** Write the exact commands in HANDOFF and let
Yavor run `keytool` and type his own passwords. Add
`--obfuscate --split-debug-info` to the documented release command, with
the symbols kept outside git.

**W8. Stale and contradicting docs. Low, but Yavor treats stale docs as a
hazard.** `DECISIONS.md` → "Toolchain and environment" says the reminder is
scheduled "with the device's current UTC offset … can drift by an hour"
across DST. The M6 section and the code (`local_notification_reminder.dart`
reads the zone id through the `timeZoneId` method channel and uses
`tz.getLocation`) say otherwise. The same section and HANDOFF still describe
the cloud container as the build host and list "do these on the Mac" steps
that you are about to do. Fix all of it once the facts are verified.

**W9. Smaller items (fix only if cheap and measured or clearly simpler).**
- `app.dart:39` has a `BlocListener<SettingsCubit>` with no `listenWhen`,
  so every settings change (theme, retention, anything) calls
  `SpeechAvailabilityCubit.updateSettings`.
- Library search re-runs the full search synchronously on every keystroke
  (`LibraryCubit.setQuery`). That is fine at 638 items; measure it at 1-year
  scale with user cards before adding a debounce.
- The test DB leak in `test/helpers/fakes.dart:144`: add
  `addTearDown(db.close)` or equivalent.
- Two `Opacity` widgets (`exercises/common.dart:315`,
  `vocabulary_exercises.dart:442`). Check whether they animate or sit in a
  hot path. If not, leave them.

The audit found no problems in these areas; don't churn them: the lazy
Library list (`SliverList.builder`), the drift background isolate
(`driftDatabase()` already runs SQL off the UI isolate), the `IntrinsicHeight`
on the two Library shortcut cards, and the architecture boundaries in
general.

## 4. Hard constraints (non-negotiable)

These come from the brief's §1 and from Yavor. Breaking one is a failed
task, whatever else improves.

1. **Offline, free, no accounts.** No backend, cloud, analytics, ads, API
   keys or paid services. The **release** APK must not request `INTERNET`.
   Re-check it with `aapt2 dump permissions` on every release build you
   make.
2. **No crash reporting SDKs or remote performance monitoring**, even free
   ones. They need the network. Measurement happens locally, in DevTools,
   Perfetto, `adb` and benchmark tests.
3. **The learning design is fixed.** No gamification, no timers on answers,
   no streak guilt. Speaking never touches the FSRS schedule. The exercise
   ladder, the FSRS parameters and the retention setting stay as they are.
   Performance work must not change what a learner sees or how they are
   graded, unless you are fixing a bug. In that case, write the test first
   and record it in DECISIONS.
4. **Content stays data.** No German in Dart code (beyond der/die/das and
   pronoun labels). Lesson 2 must still need only JSON.
5. **Architecture stays.** Feature-first, domain → data → presentation,
   sealed `Result`, sealed Equatable states, GetIt + BlocProvider as they
   are. Keep the existing structure; Yavor asked for that explicitly.
6. **Backups stay compatible.** Any schema change needs a drift migration,
   a migration test, and a backup round-trip test showing that a v1 backup
   still imports.
7. **applicationId `dev.yyn192.stufe`**, UI in English.

## 5. How to work

**Investigate before you edit.** Never make claims about code you haven't
opened. Use the `code-review-graph` CLI/MCP for "who calls this / what does
this touch" questions before reaching for Grep or reading whole files.
Yavor prefers it because it saves tokens. Refresh the graph with
`code-review-graph update` after large changes.

**Measure before you optimise.** This is the skill's core rule, and it
applies to every item in §3 except pure correctness fixes (W1, W5, the test
DB leak, the docs) and changes that are both faster and simpler (an index,
a `COUNT(*)`, a `Future.wait`). If a change adds indirection, an isolate, a
cache or a new widget layer, it needs a before/after number that beats
noise. If it doesn't beat noise, revert it and log "not worth it". That
outcome counts as success, not failure.

**Keep scope tight.** Don't refactor code you aren't changing for a reason
in this prompt. Don't add docstrings or comments to untouched code. Don't
add configurability, abstractions or packages "for later". A bug fix doesn't
need its neighbourhood cleaned up. New dependencies need a one-line
justification in DECISIONS, and they must work offline. Dev-only
dependencies such as `flutter_driver` for benchmarks are fine.

**Tests are the contract.** Never weaken, skip or delete an existing test
to get green. Never special-case production code for a test. If a test is
wrong, say why in DECISIONS and then fix it. New behaviour gets a test
first when that's practical (W1 in particular).

**Commit often, with real messages.** One coherent unit of work per commit,
and the message explains *why*. Work on the current branch
(`claude/exciting-lovelace-6izm3h`). **Do not push, force-push, rebase
published history or open PRs** unless Yavor asks in chat. End each commit
message with the attribution line your harness gives you.

**Reversibility.** Local, reversible actions need no permission: edits,
tests, builds, installs on the emulator. Ask first before anything
destructive or outward-facing: deleting files you didn't create,
`git reset --hard`, uninstalling the app from the phone (which wipes
Yavor's real study data), clearing app data, or pushing. **Before
installing a build over the app on the Xiaomi, check whether Stufe is
already installed and holds real progress.** If it does, export a backup
first, or ask. A debug-signed and a release-signed build can't be installed
over each other without uninstalling first, and uninstalling destroys the
data. Prefer the emulator for anything that needs a clean install.

**Keep going until the plan is done.** This is a long, multi-phase task.
Don't end a turn by announcing the next step without taking it. Don't end
it with an offer to continue, or with a list of decisions that don't
actually block you. Put status notes and recommendations in the same
message as your next tool call, and carry on with whatever doesn't depend
on an answer. The stops Yavor does want are these: a decision only he can
make (signing keys and passwords, anything involving his phone's real
data, adding Lesson 2 content without its source PDFs), a destructive
action, or a blocker you can't get past. When you stop, state the blocker
in one line and recommend what to do. This doesn't override the need to
confirm risky actions.

**Context and state.** Your context will be compacted automatically as it
fills, so don't stop early because of context length. Keep the durable state
on disk so any session, including a fresh one, can resume:
- `docs/WORKPLAN.md` is a checklist of every phase and task below, with
  status (`todo / doing / done / skipped – reason`). Create it first and
  update it as you go.
- `docs/PERF_LOG.md` holds every measurement in the skill's row format
  (date, commit, device, mode, metric, value, note), grouped by phase.
- Git history holds the rest.

A fresh session resumes by reading WORKPLAN, PERF_LOG, HANDOFF and
`git log --oneline -20`, then running the gates.

**Progress updates.** Before the first tool call of each phase, write one
line saying what the phase is for. After each phase, write a three-to-five
line recap with the numbers. Keep updates plain and short. Findings go in
the docs, not only in chat.

**Temporary files.** Scratch scripts and datasets go under `build/` or the
session scratchpad, not the repo root. Delete them when you're done unless
they become committed benchmarks.

## 6. The plan

Each phase ends with the **gates**: `dart format --set-exit-if-changed lib
test integration_test`, `flutter analyze` (0 issues), `flutter test` (all
green), and a commit. Phases 2–5 also end with a re-run of the relevant
benchmark and a PERF_LOG entry.

### Phase 0: Orient and baseline (no product changes)

1. Load the skills (§1). Read HANDOFF, DECISIONS and CONTENT_GUIDE. Create
   `docs/WORKPLAN.md` from this plan.
2. Run the gates to confirm the starting state still matches §2.
3. Find the device: `adb devices -l`. If the Xiaomi is connected, use it for
   startup and frame numbers and keep the emulator for clean installs. If
   not, use `Pixel_9_API_36` and label every number "emulator".
4. **Startup baseline:** `flutter run --profile --trace-startup` (record the
   `start_up_info.json` fields) and 5× `adb shell am start -S -W` cold starts
   (median TotalTime).
5. **Frame baseline:** add `flutter_driver` as a dev dependency, then write
   `integration_test/perf_session_test.dart` and `test_driver/perf_driver.dart`
   as the skill shows. Drive: launch → Today → start a session → answer 20
   items with the existing `debugAutoAnswer` hook (see `integration_test/`
   and `test/helpers/session_driver.dart`) → summary → switch through all
   four tabs → scroll the Library. Record the build and raster 90th/99th
   percentiles and the missed-budget counts.
6. **Data-path baseline:** write the tagged 1-year benchmark
   (`test/benchmark/one_year_test.dart`, `@Tags(['benchmark'])`). Seed an
   in-memory DB with cards for all content items (every facet the unlocker
   would create), ~365 days of review logs at 50–150 a day, and daily
   sessions and speech attempts. Use the real repository implementations.
   Time `TodayCubit.load`, `ProgressCubit.load`, `CourseCubit.load`,
   `LibraryCubit.load`, `BuildSession` and the startup orphan scan, with 5
   runs each, reporting the medians.
7. **Size baseline:** the §2 numbers, re-measured (`--analyze-size`).
8. Commit the benchmarks and PERF_LOG. The gates must still pass, because
   benchmarks are excluded from the default run.

### Phase 1: Correctness fixes

Do W1 (test first), W5, and the test DB leak. Then run the smoke
integration test on the emulator
(`flutter test integration_test/app_smoke_test.dart -d <emulator>`), which
is a §13 item that has never been run. Fix whatever it reveals. Gates and
commit.

### Phase 2: Startup

Do W4, one step at a time, re-measuring after each step: parallel reads →
`Isolate.run` content parse → orphan scan → launch/splash colours (light and
dark, pre-12 and 12+). Check on the device that there is no white flash in
either theme. Target: cold TTID < 1.5 s on the Xiaomi (the brief's number),
and a first frame that looks like the app. Log the before and after.

### Phase 3: Data path at scale

Do W2 and W3, driven by the Phase 0 benchmark. Fix the worst offender first
and re-run the benchmark after each fix. An index means schema v2, which
means a migration, a migration test (drift schema dumps; add the tooling if
it is missing) and a v1-backup import test. Stop when every screen's load
path at 1-year scale is within the skill's budget (< 16 ms of main-isolate
work, or clearly off the UI isolate), or when the remaining cost is
provably inside SQLite on the background isolate and doesn't cost frames.

### Phase 4: Frames

Re-run the frame benchmark from Phase 0. Only if a screen misses budget,
find the cause in DevTools (UI thread or raster), fix it with the smallest
change the skill allows, and re-measure. Likely suspects to check, not to
assume: the session page rebuilding the whole exercise when a small part of
the state changes, the feedback panel's slide-up animation, `fl_chart` on
Progress, the Library search while typing. If nothing misses budget, log
that and move on. That is a valid result.

### Phase 5: Release engineering and size

Do W7 and W6 (fonts and timezone). Then build the final release APK with
the documented command and run every check in the skill's release section:
permissions (no INTERNET), 16 KB alignment, badging (min/target SDK),
`apksigner verify --print-certs`, and size. Record everything. Also build
an App Bundle (`flutter build appbundle --release`) once to prove it
works, even though Yavor sideloads.

### Phase 6: Android platform checks on the device

These are the brief's §13 items plus modern-Android behaviours that were
never checked. Use the phone where it is safe (§5, Reversibility) and the
emulator otherwise:
- **Edge-to-edge** (targetSdk 36 on Android 15+): check every screen,
  sheet and dialog for content under the system bars, with gesture
  navigation and 3-button navigation.
- **Predictive back and `PopScope`**: leaving a running session still asks
  first (`session_page.dart` is the only `PopScope` today). Check whether
  back on the "My card" form with unsaved input silently discards it; if it
  does, that is a bug to fix with a test.
- **TTS**: the missing-voice banner shows with no German voice installed,
  voices rotate when several are installed, and the "Open TTS settings"
  button works on HyperOS.
- **STT**: the permission flow, refusal hides the speaking steps, and
  offline recognition works.
- **Reminder**: the permission prompt on Android 13+, it fires at the set
  time, and it survives a reboot. Document HyperOS battery and autostart
  settings in HANDOFF if it gets delayed. Don't add exact alarms.
- **Backup**: export through the share sheet, import through the file
  picker, due dates identical afterwards.
- **Accessibility on device**: TalkBack reads a full session, 1.6× and 2.0×
  font scale don't overflow, light and dark themes.

Fix what breaks, with tests where a test is possible. Things only a human
can judge, such as how natural a TTS voice sounds, go in HANDOFF as
"checked by Yavor: pending".

### Phase 7: Finish and hand off

1. Walk the brief's §13 Definition of Done line by line. For each item,
   record where it is proven (a test, a PERF_LOG row, a device check) or
   why it is still open.
2. Fix W8 and update HANDOFF (status, the new release recipe, benchmark
   commands, device notes), DECISIONS (every new decision, in the right
   section), README (if the commands changed), and WORKPLAN (all done or
   skipped with reasons).
3. Run `code-review-graph update` and delete dead files you created or
   found. Before deleting anything you didn't create, read it and make sure
   its content lives elsewhere.
4. Update Yavor's memory file
   `~/.claude/projects/-Users-yavor/memory/stufe-german-app.md` with the new
   state: where the app lives (`~/StudioProjects/german_learning_app`, not
   `~/StudioProjects/stufe`), release status, and what's next. Keep it to
   facts that aren't obvious from the repo.
5. **Next features.** HANDOFF lists Lesson 2 content, then the accusative,
   then Perfekt. Lesson 2 needs Yavor's next handout PDFs, so don't invent
   German content. Write a short recommendation at the end of HANDOFF
   instead: what the accusative facet would need (entities, generators,
   evaluator rules, content shape), estimated size, and risks. If he
   supplies the PDFs in chat, follow `docs/CONTENT_GUIDE.md`.

## 7. Definition of done for this task

- [ ] Every W-item in §3 is fixed, or logged as "not worth it" or "false
      alarm" with the evidence.
- [ ] `docs/PERF_LOG.md` shows a baseline and a final value for startup
      (TTID, and TTFD if instrumented), frames (build/raster 90th and 99th
      percentiles, missed budget), each load path at 1-year scale, and APK
      size, each with device, mode and commit.
- [ ] Cold start < 1.5 s on the Xiaomi (or the measured number with the
      reason it can't be reached), and no white flash in either theme.
- [ ] No screen misses the frame budget in the benchmark at 1-year scale.
- [ ] Release APK: no INTERNET, 16 KB aligned, signing recipe in place
      (release key if Yavor created one, debug fallback otherwise),
      obfuscated with symbols kept, and smaller than 24.6 MB, or the reason
      it isn't.
- [ ] The integration smoke test passes on the emulator, and the perf
      benchmark runs with one documented command.
- [ ] Gates: `dart format` clean, `flutter analyze` 0 issues, `flutter test`
      all green (and the benchmark tag runs).
- [ ] The brief's §13 checklist is fully accounted for.
- [ ] HANDOFF, DECISIONS, WORKPLAN, README and the memory file are
      current. There are no stale statements (W8).
- [ ] Everything is committed in coherent commits with *why* messages.
      Nothing is pushed.

## 8. Final report (your last message)

Keep it plain and short. Lead with the outcome. Then give a before → after
table (startup, frame percentiles, the worst load path at 1-year scale, APK
size), then the W-items with their outcomes, then what Yavor needs to do by
hand (create the keystore, TTS voice quality, anything else only he can
do), then your recommendation for the next feature. Include links to the
files you changed most. Don't paste the whole PERF_LOG; link to it.
