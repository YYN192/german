# Handoff

A new session, or a new contributor, should be able to continue from this
file. It says what exists, how to build and check it, where the code is
and what trips people up. What to do next is in `docs/WORKPLAN.md`.

## Where to read what

| Question | File |
|---|---|
| What is Stufe for, who is it for, and in what order is it built? | `docs/VISION.md` (2026-12-07) |
| What must the project meet? | The НОИТ 2026–2027 regulation, the central guideline: `docs/noit/regulation-2026-27.pdf`; judge with the `noit-judge` agent. Idea project registered as no. 221 (2026-12-07), `docs/noit/registration.md` |
| Which rule does a change touch, and where is the proof? | `docs/compliance/` (traceability matrix, 6в assessment matrix, evidence index), kept current by the `noit-compliance` skill; `python3 tool/ci/check_docs.py` checks doc links and compliance ids |
| What is next, and by when? | `docs/WORKPLAN.md` → "Build plan to 01.03.2027" (seven parallel streams, 2026-12-07) |
| How do accounts, sync, content packs and Studio work? | `docs/CLOUD_DECISION.md` |
| What was the app built to? | `docs/BRIEF.md` (the original spec, amended in place) |
| Why does something differ from the brief? | `docs/DECISIONS.md` (dated, by topic) |
| Why does the app teach this way? | `docs/RESEARCH.md` |
| Why does the interface look this way? | `docs/research/` (design sources, principle ledger, screen audit) |
| How do I add or change German content? | `docs/CONTENT_GUIDE.md` (§7: changing published content) |
| What was measured? | `docs/PERF_LOG.md`; per release: `docs/VERSIONS.md` |
| Issues, branches, CI, releases | `CONTRIBUTING.md` |
| Setting up a new contributor | `docs/ONBOARDING.md` |
| AI workspace, tools and session contract | `docs/AI_SYSTEM.md`; start every Claude session with the `stufe-session` skill |
| The Today page and the audio | `docs/TODAY_DECISION.md`, `docs/TTS_DECISION.md` (each with its research file) |
| Finished prompts and old plans | `docs/archive/` |

## Status (2026-12-02)

Unit 1 is complete and runs on Yavor's Xiaomi (release key since
2026-10-01). It is offline-only, with no account and no `INTERNET`
permission in release builds; the cloud plan adds optional accounts from
phase C2 (`docs/WORKPLAN.md`).

The latest gate results, with commit and test count, are in
`docs/testing.md` → "Latest results". The integration smoke test passes on
the emulator.

| Milestone | What | Proof in the repo |
|---|---|---|
| M0 | Skeleton, theme, routing, DI | `lib/app/` |
| M1 | All §9 content as JSON, entities, parser | `test/content/` (integrity §8.4 + §9 coverage) |
| M2 | FSRS core, facets, unlocker, drift | `test/features/srs/`, `test/integration/srs_simulation_test.dart` (30 days) |
| M3 | Session engine, E01–E05, E05b, E07 | `session_builder_test`, `test/integration/session_*`, `app_flow_test` |
| M4 | TTS/STT, E08–E12, Sound lab | `speech_availability_cubit_test`, `library_test` |
| M5 | E06, E13–E27, topic extras, article sprint | `grammar_exercises_test`, `test/content/exercise_coverage_test.dart` (every card × stage × plan), `grammar_widgets_test`, `topic_sessions_test` (every topic) |
| M6 | Library, Progress, Settings, Backup, reminder | `backup_test` (identical due dates after import), `settings_flow_test`, `library_flow_test`, `study_stats_test`, `progress_page_test` |
| M7 | My cards, leech flow, a11y, icon, docs, smoke test | `user_cards_test`, `leech_flow_test`, `accessibility_test`, `smoke_test`, `integration_test/app_smoke_test.dart` |

Built since M7 (details in DECISIONS under the same names):

- **Optimisation pass** (2026-09-30 to 10-06): a double-saved answer
  fixed, faster startup, SQL aggregates for Today and Progress, release
  signing and obfuscation, font subsetting, edge to edge. Every number is
  in `docs/PERF_LOG.md`; the report with graphs is `docs/perf_report.html`.
- **Stufe voices** (2026-10-03, v1.1.0): optional bundled Qwen3-TTS
  clips, played with `just_audio`; the phone voice stays the default.
- **The accusative** (E28: den, einen, mich, dich, ihn …) and **the
  Perfekt** (E29), 2026-10-06.
- **Today redesign** (2026-10-06/07): a dated notebook page with one
  action, a catch-up plan after breaks, the week from Monday, the course
  step and the slipping words; session kinds `catchup` and `weak`;
  Settings → Days a week; the launcher shortcut "Just 5 minutes";
  one-shot reminders with real counts. Pure logic is in
  `lib/features/today/domain/`. R10 is amended to Variant W.
- **Streak, XP and UI overhaul, part 1** (2026-12-01, branch
  `ui/overhaul`): R10 amended by Yavor for a streak (one rest day a week
  forgiven) and XP (first attempts only), both computed from existing
  data: the streak in `lib/features/progress/domain/services/streak.dart`,
  XP as `xpFor` (`srs/domain/entities/attempt_log.dart`) summed by
  `StudyRepository.xpTotal`, with no schema change. New tokens (ink on
  paper, one saffron accent, shaded cards), `StatChip`, key-like
  `ChoiceButton`, and redesigned Today, session, feedback, summary and
  Progress.
- **UI overhaul, part 2** (2026-12-02, same branch): twelve design
  sources read and recorded in `docs/research/`; Learn shows the course
  as numbered steps with the next one marked, the topic page has one
  primary action, and Library, word pages and Settings follow the same
  rules (DECISIONS → "UI overhaul, part 2").
- **UI overhaul, parts 3 & 4** (2026-12-02, `c810dbb`): motion, Android
  confirm/reject haptics, synthesised answer sounds (`assets/sounds/`),
  and *Tapworthy* (S14) thumb-zone layout fixes ("Don't know" above the
  field, anchored choice options, full-width Continue, 8 dp grade gaps,
  red destructive dialog buttons).
- **Unit-test refactor** (2026-10-27, merged `58503c8`): one behaviour
  per unit test with I/O isolated; whole-app tests in `test/integration/`
  and content sweeps in `test/content/exercise_coverage_test.dart`.
- **Team setup** (2026-10-25): the shared Claude Code configuration in
  `CLAUDE.md` and `.claude/`, and `docs/ONBOARDING.md`.

### Checked on real Android

Release APK (no INTERNET, 16 KB aligned, release key), the smoke test on
the emulator, startup, frames and tap → content on the Xiaomi
(PERF_LOG), edge to edge with gesture and 3-button navigation,
predictive back, 2.0× text, a backup round trip through the share sheet
and file picker on the phone (2026-10-01), and the reminder on HyperOS.
Still by hand with Yavor: the letter and minimal-pair clips (#7), the
microphone and offline recognition (#9), TalkBack through a session
(#10).

## Build, run and release (on the Mac)

```bash
cd ~/StudioProjects/german_learning_app
flutter pub get
flutter emulators --launch Pixel_9_API_36   # or start it in Android Studio
flutter run                                 # debug
flutter test integration_test/app_smoke_test.dart -d emulator-5554   # emulator only

# Release: arm64 (the Xiaomi), obfuscated, debug symbols kept out of the APK
flutter build apk --release --target-platform android-arm64 \
  --obfuscate --split-debug-info=build/symbols \
  --extra-gen-snapshot-options=--strip
# → build/app/outputs/flutter-apk/app-release.apk (~27.6 MB)
# → build/symbols/app.android-arm64.symbols: copy it next to the APK you
#   ship (build/ is wiped by `flutter clean`); it is the only way to read
#   a crash stack trace from that exact build ("Crash traces" below).
# --strip only silences gen_snapshot's DWARF warning: AGP already strips
#   libapp.so, and check_release_apk.sh fails if debug info survives.

# Checks on every release build (§13)
BT=~/Library/Android/sdk/build-tools/37.0.0
APK=build/app/outputs/flutter-apk/app-release.apk
$BT/aapt2 dump permissions $APK            # must NOT list android.permission.INTERNET
$BT/zipalign -c -P 16 -v 4 $APK | tail -1  # 16 KB aligned: "Verification successful"
$BT/apksigner verify --print-certs $APK    # which key signed it
```

`android/app/src/release/AndroidManifest.xml` removes INTERNET even if a
plugin declares it; debug and profile builds keep it for hot reload.
Enum names survive `--obfuscate` (the database and backups store them;
`Enum.name` is language-defined), so obfuscation is safe for stored data.

### Crash traces

An obfuscated build prints stack traces as addresses. Keep the build's
`build/symbols/…/app.android-arm64.symbols` and translate a trace with it.
`flutter symbolize` in Flutter 3.47.5 can't read these symbols ("Cannot
locate isolate instructions section"; not rechecked on 3.50.3), so use
`native_stack_traces` 0.7.0 directly:

```bash
dart pub global activate native_stack_traces 0.7.0
dart pub global run native_stack_traces:decode translate \
  -d build/symbols/v1.1.0/app.android-arm64.symbols -i trace.txt
```

### Signing

Without `android/key.properties` the release build is signed with this
Mac's **debug key** (`197cb1b9…6f61`). With it, the release build is
signed with Yavor's **release key**, created 2026-10-01: keystore
`~/stufe-release.jks`, alias `stufe`, certificate "CN=Yavor Nikolov,
C=BG", SHA-256 `4746e20e15d681926ed99989362698c2c96c3f29bc294bc948ee7fc78ea4c139`.
Check any APK with `apksigner verify --print-certs`.
`key.properties`, `*.jks` and `*.keystore` are gitignored; never commit
them, and keep a copy of the keystore and passwords somewhere safe: an
update signed with a different key cannot be installed over the app.

To create the release key (Yavor runs this himself and types the
passwords; nobody else should see them):

```bash
keytool -genkey -v -keystore ~/stufe-release.jks -keyalg RSA \
  -keysize 2048 -validity 10000 -alias stufe
```

Then create `android/key.properties`:

```properties
storePassword=<the store password>
keyPassword=<the key password>
keyAlias=stufe
storeFile=/Users/yavor/stufe-release.jks
```

**Moving the phone to the release key is a one-time switch** that
needs an uninstall, because Android refuses an update signed by a
different key:
1. In Stufe on the phone: Settings → Export backup, and keep the file.
2. Uninstall Stufe (this deletes its data; the backup has it).
3. Install the release-signed APK.
4. Settings → Import backup. Due dates are restored exactly (tested in
   `backup_test.dart`).

**Sideloading on the Xiaomi:** `adb install -r app-release.apk` over USB
or wireless debugging (`docs/installation.md`), or copy the
APK to the phone and open it in the file manager (allow "Install unknown
apps" for that app when asked).

## Never run `flutter drive` or integration tests on the phone

`flutter drive` and `flutter test integration_test/... -d <phone>`
**uninstall the app** when they finish, and if a normal install fails
they uninstall and reinstall. Both delete the progress on the phone.
Run integration tests on the emulator. For benchmarks on the phone use
`python3 tool/perf_frames.py <phone>` (frames) and
`python3 tool/perf_screens.py <phone>` (tap → content per screen). They
build the benchmark as a separate app, `dev.yyn192.stufe.perf`, install
it with plain `adb install -r` and attach without installing or
uninstalling, so Stufe itself is never replaced. Remove the benchmark app
with `adb uninstall dev.yyn192.stufe.perf` (mind the `.perf`).

## What to test by hand on the phone

1. **German voice:** Settings → System → Languages → Text-to-speech →
   Google Speech Services → install German (ideally several voices).
   Without one, Today shows a banner and the app still works silently.
   Settings → Speech → Voice → Stufe voices switches the course to the
   bundled clips (`docs/TTS_DECISION.md`); listen to new letter and
   minimal-pair clips (#7).
2. **Microphone:** the first "Say it" asks for permission; for offline
   recognition install German in the Google app's offline speech settings.
   Refusing hides the speaking steps; nothing else changes.
3. **One full session:** Today → Start session → intros → answers →
   summary; then Progress, a word in the Library, and Settings → Export
   backup → Import it again.
4. **Reminder:** Settings → Daily reminder (asks for the notification
   permission on Android 13+). It now says what is due ("18 reviews
   ready. About 4 minutes."); check it arrives on HyperOS and stops after
   a week without opening the app.
5. **Today:** the launcher shortcut (long-press the icon → "Just 5
   minutes"), and TalkBack on Today (header, hero, plan, Start, week,
   course step in that order).

## How to work on the project

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs  # after DB changes
dart format --set-exit-if-changed lib test integration_test test_driver tool
flutter analyze --fatal-infos   # must report 0 issues
flutter test                    # all green (CI runs the same three)
python3 tool/make_icon.py && dart run flutter_launcher_icons  # icon changes
python3 tool/make_ui_sounds.py   # rewrites assets/sounds/*.wav (answer sounds)

# Performance (docs/PERF_LOG.md has every result)
flutter test --tags benchmark --run-skipped test/benchmark   # 1-year data paths
python3 tool/perf_frames.py DEVICE_ID    # frames; safe on the phone
python3 tool/perf_screens.py DEVICE_ID   # tap → content per screen; safe
python3 tool/perf_frames.py DEVICE_ID 3 --target integration_test/perf_grammar_test.dart

# Screenshots of E28/E29 (light, dark, 1.6× text, answered) → build/screenshots/
# Emulator only: flutter drive uninstalls the app it ran (here the .perf one).
flutter drive -d emulator-5554 --android-project-arg stufe-perf=true \
  --driver=test_driver/screenshot_driver.dart \
  --target=integration_test/grammar_views_test.dart
python3 tool/perf_startup.py DEVICE_ID   # cold start, release build
```

Tools around Claude Code (2026-12-02):

- **cmux** (macOS terminal for agents): in a workspace inside the repo,
  New Workspace (⌘N) opens "Stufe: workspace" (Claude, a shell and
  `flutter run` on the emulator), or switches to it if it is already
  open (`ui.newWorkspace.action`, 2026-12-03). It is also in the command
  palette (⌘⇧P). Commands live in `.cmux/cmux.json`; cmux asks to trust
  them on first use.
- **Greptile** reviews PRs to `main` (free Starter: 50 credits a month,
  one active developer). Rules: `.greptile/config.json`; context files:
  `.greptile/files.json`. It reviews when a PR opens, not on every push;
  comment `@greptileai` on a PR to ask for another review.
- **Dart and Flutter MCP** (`dart`, user scope): with `flutter run -d
  emulator-5554` running, Claude connects with `dtd` and can inspect the
  screen (`widget_inspector`), read runtime errors and hot-reload.
  Experimental; it cannot tap. **Playwright MCP** is for Stufe Studio and
  other web pages, not the app.
- **Images:** skill `stufe-assets` (FLUX.1-schnell via `mflux`, free,
  offline). Drafts go to `build/art/`; shipped art to `assets/images/`
  with a line in `assets/images/CREDITS.md`.

## Map of the code

- `lib/app/`: DI (`di.dart`), bootstrap, router, shell, `StufeApp`.
- `lib/core/`: Result, Rng, Clock, text normalisation/diff/tokens, theme
  tokens, shared widgets (gender badge, umlaut row, markup), and the
  `ProgressChanges` signal.
- `lib/features/content/`: JSON parser, entities, `Curriculum`, the
  conjugation rule engine, user cards (`user_card.dart`).
- `lib/features/srs/`: facets, `StudyCard`, the FSRS adapter (the only
  `package:fsrs` import), unlocker, drift repository.
- `lib/features/practice/`: exercises (sealed, three files), generators,
  evaluators (vocabulary/typed/grammar), ladder picker, session builder,
  `SessionBloc`, exercise widgets, feedback panel.
- `lib/features/today/`: the Today page; its pure logic (`planToday`,
  `reminder_plan.dart`, `study_week.dart`, `today_surface.dart`) is in
  `domain/`.
- `lib/features/{learn,library,progress,settings,backup,speech}/`:
  the other screens and their cubits; `speech/` also plays the bundled
  clips (`BundledSpeech`, `just_audio`).
- `lib/features/tutor/domain/`: the AI tutor's contract in Dart
  (`docs/contracts/tutor-chat.md`): request and reply entities, the
  checks the server also runs, `TutorRepository` and
  `LearnerProfileSource` with in-memory fakes. No screen, no network
  yet; fixtures shared with the server are in `test/fixtures/tutor/`.
- `lib/db/`: the Drift schema (nine tables, version 1) and its generated
  code. Phase C1 adds schema v2 for sync (`docs/CLOUD_DECISION.md` → Sync).
- Tests mirror `lib/`; shared helpers are in `test/helpers/` (`setUpApp`,
  fakes, `pumpUntil`, the session driver and the smoke scenario).
  `test/features`, `test/core` and `test/db` hold unit tests (one
  behaviour each, I/O mocked or an in-memory database) and widget tests;
  tests that start the whole app with `setUpApp` are in
  `test/integration/`; checks over every content item are in
  `test/content/` (DECISIONS 2026-10-27).

## Gotchas

- Flutter is **3.50.3** (#87). On Yavor's Mac the SDK is a git checkout at
  `/opt/homebrew/share/flutter`: upgrade it with `flutter upgrade`, not brew.
  The `material.dart` imports carry an `ignore` until #88.
- **A Flutter upgrade** also raises `environment.sdk` and
  `environment.flutter` in `pubspec.yaml` to the new versions. Dependabot
  never rewrites the lock file's `sdks` section, so a floor below what a new
  package needs fails "pubspec.lock is up to date".
- **"Blocked by the Stufe session contract"** on an edit: the session has not run
  `stufe-session` yet. Run the skill (or type `/stufe-session`) and retry.
  Markers are kept in the gitignored `.claude/state/sessions/` for 14 days.

- `lib/db/app_database.g.dart` is generated and committed.
- In widget tests, real file or DB I/O must run inside `tester.runAsync`
  (or in `setUpAll`); otherwise it never completes under the fake clock.
- `find.byType(Scrollable).first` is the Library list behind a pushed
  page; use `.last` for the pushed page.
- Answers are saved on **Continue**, not on Check; leech prompts and FSRS
  updates happen then.
- App sessions use an unseeded `Rng`; tests that need determinism build
  generators with a seeded one.
- The test font makes every glyph a 1 em square with line height 1.0, so
  widths and heights in widget tests are not real. Layout tests that
  matter load Stufe Sans with a `FontLoader` (see
  `gender_badge_layout_test.dart`, `day_bar_chart_test.dart`). Keep the
  contrast guideline (`textContrastGuideline`) in files that do **not**
  load real fonts: with real fonts it passes on macOS and fails on Linux
  CI (DECISIONS 2026-10-23).
- Tests find Today's button by `TodayPage.primaryKey`, never by its text.
- **Type (2026-12-09, `docs/research/TYPOGRAPHY.md`).** Every German
  string is Source Serif 4, everything else Stufe Sans (Source Sans 3,
  renamed). Use `Theme.of(context).textTheme` for English and
  `context.stufeText` for German; render German with `GermanText`
  (`lib/core/widgets/markup_text.dart`). Never set `fontSize:`,
  `fontFamily:` or `w700` in a widget: `test/core/no_stray_type_test.dart`
  and `german_rule_test.dart` fail. Font files are built by
  `tool/fonts/build_fonts.py` (fonttools in the ignored `.venv`; commands
  in DECISIONS → Typography v2).
- `nb()` and `balanceTail()` put U+00A0 in visible strings, so
  `find.text('10 XP')` does not match. Use `findText` and
  `findTextContaining` from `test/helpers/finders.dart`.
- Scroll views with their own `padding` on pages pushed over the tabs
  need `.withBottomInset(context)`, or their end sits under the system
  navigation bar (edge to edge).
- Tab screens reload on `ProgressChanges` only while shown; hidden ones
  reload when they come back (`ReloadWhenShown`). A new tab page needs the
  wrapper in `router.dart`.
- `flutter_tts` 4.2.5 applies the Kotlin Gradle Plugin, which a future
  Flutter will reject. If a Flutter upgrade fails on it, use the override
  in DECISIONS → "flutter_tts and built-in Kotlin" (#18).
- **GitHub setup** (2026-10-02): read `CONTRIBUTING.md`.
  - Issues use the forms and the labels in `.github/labels.yml`.
  - `CI result` is the gate.
  - A new third-party action must be added to the allow-list (Settings →
    Actions) or it fails.
  - Raise `APK_BUDGET_MB` in `ci.yml` when the APK grows on purpose.
  - Run `bash tool/githooks/install.sh` once per clone.
- **Bundled audio** ("Stufe voices", optional):
  - After any change to German content, run `tool/tts/render.sh`.
    Each run rewrites `tool/tts/pending.txt`, the strings it has not
    rendered yet (a `--limit` run); they use the phone voice until they
    are. `test/content/audio_coverage_test.dart` names any string that is
    neither rendered nor listed there or in `fallback.txt`.
  - The first run downloads about 13 GB of models into `build/tts/`.
  - Never re-design a voice in `tool/tts/voices/` without re-rendering all
    of its clips.
  - Letters cannot be checked automatically: listen to new ones.
- `build/` is deleted by `flutter clean`. The audio research's working
  copy (models, renders) lives in `build/tts_research/`; the committed
  copy of its scripts and results is `tool/tts_research/`.
- `tool/tts/speakable_test.dart` (it lists every string the app can
  speak, for `render.sh`) is analysed by
  `flutter analyze` (keep it lint-clean) but is not run by `flutter test`
  (it is outside `test/`).
