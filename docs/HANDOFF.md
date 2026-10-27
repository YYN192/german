# Handoff

A future session should be able to continue from this file alone. The full
brief is in `docs/BRIEF.md`; deviations and judgement calls are in
`docs/DECISIONS.md`; the research table is in `docs/RESEARCH.md`; how to
add content (Lesson 2 and later) is in `docs/CONTENT_GUIDE.md`.

## Optimisation pass (read first)

The optimise-and-finish pass in `docs/OPUS_PROMPT.md` is tracked task by
task in `docs/WORKPLAN.md` (its last section says where to start);
every measurement, before and after, is in `docs/PERF_LOG.md`, every
release's size, tests and commits in `docs/VERSIONS.md` (written by
`tool/release.sh`), and every decision in `docs/DECISIONS.md`. The report
with graphs is built only for the final version of the app. As of 2026-10-01 Phases 0–5 are done
and Phase 6's emulator checks are done; left are the hands-on phone
checks (TTS voice, microphone, reminder, TalkBack). The per-screen
benchmark (2026-10-04) and the report with graphs (2026-10-06,
`docs/perf_report.html`, link at the top of PERF_LOG) are done.

**Pronunciation audio (2026-10-02).** The research pass from
`docs/TTS_RESEARCH_PROMPT.md` is done: `docs/TTS_RESEARCH.md` (evidence)
and `docs/TTS_DECISION.md` (proposed contract: bundled Qwen3-TTS audio,
just_audio, phone voice only for own cards). It waits for Yavor's blind
listening ratings (`tool/tts_research/listen.html`); after he approves,
run `docs/TTS_IMPLEMENTATION_PROMPT.md`. Scripts and scores are in
`tool/tts_research/`; models (~19 GB) and renders stay in the gitignored
`build/tts_research/`.

**Today redesign (2026-10-06/07).** Today is a dated notebook page with
one action, a catch-up plan after breaks, the week from Monday, the
course step and the slipping words (`docs/TODAY_DECISION.md`, approved
by Yavor; R10 amended to Variant W). Pure logic is in
`lib/features/today/domain/` (`planToday`, `reminder_plan.dart`,
`study_week.dart`, `today_surface.dart`); the page in
`lib/features/today/presentation/`. Also new: session kinds `catchup`
and `weak`, Settings → Days a week, the `quick_actions` launcher shortcut
"Just 5 minutes", and one-shot reminders with real counts
(`RefreshReminders`, rescheduled after every session). Tests find
Today's button by `TodayPage.primaryKey`, never by its text. Progress is
tracked in WORKPLAN → "Today redesign"; numbers in PERF_LOG → "Today
redesign"; judgement calls in DECISIONS → "Today redesign". To see whether
it helped, after about six weeks: export a backup and run
`python3 tool/today_compare.py <backup.json> 2026-10-07` (raw numbers,
no graphs).

## Status

All milestones M0–M7 are implemented and running on Yavor's Xiaomi
(release key since 2026-10-01). Gates: `dart format` clean, `flutter
analyze` 0 issues, `flutter test` all green (~400 tests: unit, bloc,
widget, app-level flows, accessibility, real-font layout, edge to edge,
font coverage, and the §11 smoke scenario headless). The integration
smoke test passes on the emulator.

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

### Checked on real Android (2026-09-30 / 10-01)

Release APK (22.5 MB, no INTERNET, 16 KB aligned, release key), the smoke
test on the emulator, startup and frames on the Xiaomi (PERF_LOG), edge
to edge with gesture and 3-button navigation, predictive back, 2.0×
text, and a backup round trip through the share sheet and file picker
on the phone. Still by hand with Yavor: real TTS voices, the microphone
permission and recognition, the reminder on HyperOS, TalkBack.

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
#   a crash stack trace from that exact build (README → Crash traces).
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
or wireless debugging (README → "Installing on a phone"), or copy the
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
   (Yavor rejected every phone voice on 2026-10-01; bundled audio is
   proposed in `docs/TTS_DECISION.md`.)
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
flutter analyze                 # must report 0 issues
flutter test                    # all green (CI runs the same three)
python3 tool/make_icon.py && dart run flutter_launcher_icons  # icon changes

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
- `lib/features/{today,learn,library,progress,settings,backup,speech}/`:
  the screens and their cubits.
- Tests mirror `lib/`; shared helpers are in `test/helpers/` (`setUpApp`,
  fakes, `pumpUntil`, the session driver and the smoke scenario).
  `test/features`, `test/core` and `test/db` hold unit tests (one
  behaviour each, I/O mocked or an in-memory database) and widget tests;
  tests that start the whole app with `setUpApp` are in
  `test/integration/`; checks over every content item are in
  `test/content/` (DECISIONS 2026-10-27).

## Gotchas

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
  matter load Noto Sans with a `FontLoader` (see
  `gender_badge_layout_test.dart`, `day_bar_chart_test.dart`).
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
    `test/content/audio_coverage_test.dart` fails until you do, and names
    the missing text.
  - The first run downloads about 13 GB of models into `build/tts/`.
  - Never re-design a voice in `tool/tts/voices/` without re-rendering all
    of its clips.
  - Letters cannot be checked automatically: listen to new ones.
- `build/` is deleted by `flutter clean`. The audio research's working
  copy (models, renders) lives in `build/tts_research/`; the committed
  copy of its scripts and results is `tool/tts_research/`.
- `tool/tts_research/enumerate/speakable_test.dart` is analysed by
  `flutter analyze` (keep it lint-clean) but is not run by `flutter test`
  (it is outside `test/`).

## Next steps (most valuable first)

**Since 2026-10-23:** optional accounts, sync on Supabase Cloud and Stufe
Studio come first, in the phases of `docs/WORKPLAN.md` → Accounts, sync
and Stufe Studio (design: `docs/CLOUD_DECISION.md`). The list below
continues alongside it.

0. **Pronunciation audio:** Yavor rates `tool/tts_research/listen.html`
   and answers the open questions in `docs/TTS_DECISION.md`; then a new
   session runs `docs/TTS_IMPLEMENTATION_PROMPT.md`.
1. **Lesson 2 content** as JSON (see `docs/CONTENT_GUIDE.md`; no code
   changes are needed for nouns, verbs, phrases and guides).
2. **The accusative** (den/einen): **done 2026-10-06 (#14)**, see
   DECISIONS → "The accusative" and "Accusative pronouns" (mich, dich,
   ihn …, done too). Left: Stufe-voice clips for the new sentences
   (`tool/tts/pending.txt`, `tool/tts/render.sh`). The
   original plan, kept for reference:
   - *What to learn:* only masculine articles change (der → den,
     ein → einen, kein → keinen, mein → meinen); feminine, neuter and
     plural stay. So the facet belongs on masculine nouns, with a few
     feminine/neuter traps so "always add -n" is not rewarded.
   - *Content (JSON only):* a `case_accusative` topic with a short guide
     (try-first questions, then the rule); 30–40 sentences whose object is
     a lesson noun, marked like the cloze sentences (noun id, article
     kind definite/indefinite); 8–10 error-bank entries ("Ich habe der
     Hund." → "den"). The verbs that take the accusative (haben,
     brauchen, sehen, kaufen …) are already lesson verbs.
   - *Code:* an `AccusativeFacet` (key `acc`; card ids are strings, so no
     schema change and no migration), unlocked like gender-rule facets
     when the topic's guide is opened and the noun's gender card is in
     Review; a generator that reuses the cloze (E07) and article-choice
     widgets; an evaluator rule that names the case when the nominative
     article is given ("Masculine object: der → den"); E16 picks up the
     new error entries as they are.
   - *Size:* about 400–600 lines of Dart plus tests, and the JSON; a few
     days, comparable to one M5 exercise group.
   - *Risks:* German correctness of the new sentences (needs Yavor's
     handout or a careful check), weak nouns (der Herr → den Herrn,
     already flagged in DECISIONS) must be left out or handled, and the
     accusative pronouns (mich, dich, ihn …) are a separate step.
3. **Perfekt** (haben/sein + Partizip II): **done 2026-10-06 (#15)**, see
   DECISIONS → "The Perfekt". Left: Stufe-voice clips for its new
   strings, separable verbs.
