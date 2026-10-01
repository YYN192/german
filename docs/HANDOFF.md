# Handoff

A future session should be able to continue from this file alone. The full
brief is in `docs/BRIEF.md`; deviations and judgement calls are in
`docs/DECISIONS.md`; the research table is in `docs/RESEARCH.md`; how to
add content (Lesson 2 and later) is in `docs/CONTENT_GUIDE.md`.

## Optimisation pass in progress (read first)

An optimisation pass per `docs/OPUS_PROMPT.md` is under way. Progress,
what is done and the exact next steps are in `docs/WORKPLAN.md`
(section "Next session (on the Mac): start here"); measurements are in
`docs/PERF_LOG.md`. Done so far: 1-year benchmark and frame benchmark
harness (Phase 0), a real double-save bug on Finish fixed plus
Stopwatch/Clock timing (Phase 1), parallel startup, background content
parse and a 7× faster orphan scan (Phase 2, splash colours still to do).

## Status

All milestones M0–M7 are implemented. Everything that can be checked
without an Android device is checked: `dart format` clean, `flutter
analyze` 0 issues, `flutter test` all green (367 tests: unit, bloc,
widget, app-level flows, accessibility, and the §11 smoke scenario run
headless).

| Milestone | What | Proof in the repo |
|---|---|---|
| M0 | Skeleton, theme, routing, DI | `lib/app/` |
| M1 | All §9 content as JSON, entities, parser | `test/content/` (integrity §8.4 + §9 coverage) |
| M2 | FSRS core, facets, unlocker, drift | `test/features/srs/` (incl. 30-day simulation) |
| M3 | Session engine, E01–E05, E05b, E07 | `test/features/practice/session_*`, `app_flow_test` |
| M4 | TTS/STT, E08–E12, Sound lab | `speech_availability_cubit_test`, `library_test` |
| M5 | E06, E13–E27, topic extras, article sprint | `grammar_exercises_test` (every card × stage × plan), `grammar_widgets_test`, `topic_sessions_test` (every topic) |
| M6 | Library, Progress, Settings, Backup, reminder | `backup_test` (identical due dates after import), `settings_flow_test`, `library_flow_test`, `progress_test` |
| M7 | My cards, leech flow, a11y, icon, docs, smoke test | `user_cards_test`, `leech_flow_test`, `accessibility_test`, `smoke_test`, `integration_test/app_smoke_test.dart` |

### Not verifiable in the cloud container (do these on the Mac)

The container has no Android SDK (`dl.google.com` is blocked) and no KVM,
so no APK build and no emulator. Still to do on a real machine:

1. `flutter build apk --release` and the permission check below.
2. `flutter test integration_test/app_smoke_test.dart` on the emulator.
3. Performance: a smooth (60 fps) session screen and startup under 1.5 s
   on the emulator (`flutter run --profile`, DevTools timeline).
4. Real TTS voices and speech recognition (the tests use fakes).

## Build, run and release (on the Mac)

```bash
cd ~/StudioProjects/german_learning_app
flutter pub get
flutter emulators --launch Pixel_9_API_36   # or start it in Android Studio
flutter run                                 # debug
flutter test integration_test/app_smoke_test.dart -d emulator-5554   # emulator only

# Release: arm64 (the Xiaomi), obfuscated, debug symbols kept out of the APK
flutter build apk --release --target-platform android-arm64 \
  --obfuscate --split-debug-info=build/symbols
# → build/app/outputs/flutter-apk/app-release.apk (~23.3 MB)
# → build/symbols/app.android-arm64.symbols: copy it next to the APK you
#   ship (build/ is wiped by `flutter clean`); `flutter symbolize` needs it
#   to read a crash stack trace from that exact build.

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
Run integration tests on the emulator. For frames on the phone use
`python3 tool/perf_frames.py <phone>`, which installs with plain
`adb install -r` and attaches without installing or uninstalling; then
reinstall the normal app with `adb install -r`.

## What to test by hand on the phone

1. **German voice:** Settings → System → Languages → Text-to-speech →
   Google Speech Services → install German (ideally several voices).
   Without one, Today shows a banner and the app still works silently.
2. **Microphone:** the first "Say it" asks for permission; for offline
   recognition install German in the Google app's offline speech settings.
   Refusing hides the speaking steps; nothing else changes.
3. **One full session:** Today → Start session → intros → answers →
   summary; then Progress, a word in the Library, and Settings → Export
   backup → Import it again.
4. **Reminder:** Settings → Daily reminder (asks for the notification
   permission on Android 13+).

## How to work on the project

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs  # after DB changes
dart format --set-exit-if-changed lib test integration_test
flutter analyze                 # must report 0 issues
flutter test                    # all green
python3 tool/make_icon.py && dart run flutter_launcher_icons  # icon changes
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

## Next steps (most valuable first)

1. **Lesson 2 content** as JSON (see `docs/CONTENT_GUIDE.md`; no code
   changes are needed for nouns, verbs, phrases and guides).
2. **The accusative** (den/einen): a new facet with cloze and translation
   items; the error bank (E16) fits it naturally.
3. **Perfekt** (haben/sein + Partizip II): principal parts are already in
   the verb data (`principalParts`), so a new E14-style form facet is small.
