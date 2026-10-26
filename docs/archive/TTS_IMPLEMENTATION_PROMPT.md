# Stufe: implement the chosen German pronunciation audio (prompt for Claude Opus 5.5)

> **For Yavor, before you paste this.** Use this only **after** the
> research session (`docs/archive/TTS_RESEARCH_PROMPT.md`) has produced
> `docs/TTS_RESEARCH.md` and `docs/TTS_DECISION.md`, you have rated the
> listening page, and you agree with the decision. Open a new Claude Code
> session in `~/StudioProjects/german_learning_app` with **Opus 5.5** at
> effort **xhigh** (or max). Start the `Pixel_9_API_36` emulator; keep the
> Xiaomi on wireless debugging if you want it updated at the end. If the
> decision needs a cloud key to render audio, have it ready to type into
> your own terminal; never paste it into the chat. Then paste everything
> below the line.

---

You are implementing new German pronunciation audio in **Stufe**, an
offline German course for Android (Flutter 3.47.5, Dart 3.13, BLoC, Clean
Architecture). Its owner, Yavor, studies with it daily on a Xiaomi and
found the phone's built-in German voices unacceptable. A research session
chose a replacement; **`docs/TTS_DECISION.md` is your contract**. Follow it
literally. Where it is silent, follow this prompt; where the two disagree,
stop and ask Yavor. Read this whole prompt, then `docs/TTS_DECISION.md`,
`docs/TTS_RESEARCH.md`, `docs/HANDOFF.md`, `docs/DECISIONS.md` and
`docs/WORKPLAN.md` before your first change.

## 1. Skills

Load with the Skill tool before writing code: **`flutter-bloc`**
(architecture: domain/data/presentation, sealed states, DI), then
**`flutter-android-perf`** (measure-first, release checks, APK size) and
**`flutter-tester`** for test structure (this project uses `bloc_test` +
`mocktail` and Given-When-Then names; follow the project, not the skill's
Riverpod examples).

## 2. The architecture you are plugging into (verified 2026-10-01)

- **One seam.** All speech goes through `SpeechAvailabilityCubit`
  (`lib/features/speech/presentation/cubit/speech_availability_cubit.dart`):
  `speak(text, {slow})`, `speakVaried(text)` (random voice + a rate from
  `variedRates`, for listening drills; honours `Settings.varyVoices`),
  `speakSequence(parts)` (spelling), `stop()`. Its state
  (`SpeechAvailability`) carries `tts` (`TtsStatus`: `germanAvailable`,
  `voices`) and the recogniser status. It applies `Settings.voiceName`,
  `normalRate`, `slowRate`, `varyVoices` (and only those reach it: see the
  `listenWhen` in `lib/app/app.dart`).
- **The interface:** `TextToSpeech` in
  `lib/features/speech/domain/services/text_to_speech.dart` (`check`,
  `configure`, `speak(text, rate, voice)`, `stop`, `openSettings`), with
  `TtsVoice(name, locale)` and `TtsStatus`. Today's only implementation is
  `FlutterTtsService` (`lib/features/speech/data/flutter_tts_service.dart`).
  `SilentTextToSpeech` exists for missing German. The app gets its
  instance in `lib/main.dart` → `configureDependencies(tts: …)` in
  `lib/app/di.dart` (registered as a singleton); tests inject `FakeTts`
  (`test/helpers/fakes.dart`, records `spoken`, `rates`, `voices`,
  `configured`).
- **Callers never need to change.** Exercises, the feedback panel, intro
  cards, guides, tables, the word page and the Sound lab all call the
  cubit with a German string. Keep it that way: the new audio is a new
  data-layer implementation (or a composite) behind `TextToSpeech`, plus
  whatever the cubit needs for voices and rates. No exercise widget should
  learn where audio comes from.
- **UI that depends on the engine:** the "German voice not installed"
  banner on Today (`lib/features/today/presentation/pages/today_page.dart`)
  and in Settings, the voice picker and "Vary voices in listening drills"
  (`lib/features/settings/presentation/pages/settings_pages.dart`, which
  lists `speech.tts.voices`), the speed sliders (`normalRate`, `slowRate`)
  with their "Guten Tag!" preview, and "Open TTS settings". Decide with
  the decision document what each of these means now (e.g. bundled voices
  in the picker, the banner only when the fallback is needed and missing),
  and keep the strings in `lib/core/l10n/strings.dart`.
- **Content is data.** `assets/content/**.json`, parsed by
  `lib/features/content/data/models/content_parser.dart` into a
  `Curriculum`; conjugated forms come from
  `lib/features/content/domain/services/conjugation.dart`. Any phoneme
  hints the decision introduces go into the content JSON or a data file,
  never into Dart, and `docs/CONTENT_GUIDE.md` must explain them.
- **Licences** shown in the app are registered in
  `lib/app/bootstrap.dart` (`registerFontLicenses`, `LicenseRegistry`);
  add the audio's licences the same way, with the text from the decision.

## 3. Hard constraints (breaking one is a failed task)

1. **Offline:** the release APK must not request `INTERNET` (check with
   `aapt2 dump permissions` on every release build). No network, account
   or key at runtime.
2. **No secrets in git.** Render keys come from environment variables on
   Yavor's Mac; never write, echo or log them; never read
   `android/key.properties`. You do not create accounts or enter keys.
3. **Architecture stays** (feature-first, domain → data → presentation,
   sealed `Result`, sealed Equatable states, GetIt + BlocProvider).
4. **The learning design stays.** Same exercises, same moments of
   playback, R4 (speak first, then model audio) and R7 (several voices and
   rates in listening drills) still hold. Speaking never touches FSRS.
5. **Content stays data**, and adding a lesson stays JSON plus the one
   render command from the decision.
6. **Never run `flutter drive` or `flutter test integration_test` against
   the phone**: Flutter's tooling uninstalls the app and deletes Yavor's
   progress. Install on the phone only with `adb install -r` of a release
   build signed with his key (`android/key.properties` exists; the build
   picks it up). Before installing anything that changes stored data, ask
   him to export a backup.

## 4. What to build

Adapt names to the decision, but deliver all of these:

1. **The audio pipeline (tool side).**
   - A speakable-text enumerator that uses the **real** curriculum and
     conjugation engine (not a JSON grep) and lists every string the app
     can speak from content, tagged by kind and by whether it needs
     several voices and a slow variant. Make it runnable as one command
     and reuse it in a test.
   - The render script from the decision under `tool/`, run from the repo
     root, that reads the enumerator's output, renders missing clips only
     (idempotent, cached by a hash of text + voice + speed + engine
     version), normalises loudness, trims silence, encodes to the chosen
     format, and writes the clips plus a manifest into the asset folder
     the decision names. Keys only from environment variables.
   - A shared, documented **normalisation** of the lookup key (NFC,
     trimmed, collapsed whitespace; whatever the decision says) used by
     both the Dart side and the script, with a test that they agree.
2. **The playback side (app).**
   - A data-layer `TextToSpeech` implementation that plays the bundled
     clip for a text (voice and slow/normal per the decision) and, for
     text without a clip (learner cards, the speller if not covered),
     uses the fallback the decision names. Completion semantics must stay
     the same: `speak` completes when playback ends (the session page
     starts its response timer after prompt audio ends).
   - Rates: map the existing `normalRate` / `slowRate` / `variedRates`
     onto the new audio as the decision says (pre-rendered slow clips,
     pitch-preserving playback speed, or both).
   - Voices: expose the bundled voices as `TtsVoice`s so the voice picker
     and rotation keep working; `TtsStatus.germanAvailable` must be true
     whenever bundled audio exists.
   - Register it in `lib/main.dart` / `lib/app/di.dart`; keep
     `FakeTts` working for tests.
   - Add the asset folder to `pubspec.yaml`; add the playback package
     the decision names (one line in DECISIONS: why it, offline, licence).
3. **Settings and banners** updated to match (see §2), with strings in
   `strings.dart`.
4. **Licences** shown under About → Licences, and attribution wherever
   the decision requires it.

## 5. Tests (write them first where practical)

- **Coverage:** every speakable string from the enumerator has the clips
  the decision requires (voices × speeds); fails naming the missing text.
  It runs in the normal `flutter test`, so CI catches new content without
  audio. (Same spirit as `test/content/font_coverage_test.dart`.)
- **Manifest integrity:** every manifest entry points to an existing
  asset; no orphan files; formats and sample rates as decided.
- **Normalisation:** Dart and the render script map the same strings to
  the same keys (feed a fixed list with umlauts, ß, NFD input, extra
  spaces, punctuation).
- **Playback service** (unit, with the audio player behind a small
  interface you can fake): known text plays the right clip and completes
  after playback; unknown text goes to the fallback; slow and varied
  choose the right variants; `stop` stops.
- **Cubit and UI:** `speakVaried` rotates over bundled voices when
  `varyVoices` is on and uses one otherwise; the Today banner shows only
  in the case the decision defines; the voice picker lists bundled voices.
- Keep every existing test green. Never weaken, skip or delete a test to
  get green; if one is wrong, say why in DECISIONS and fix it.

## 6. Verify on real Android

1. Emulator (`Pixel_9_API_36`): install a release build, then play a
   letter (Tables → Alphabet), a minimal pair (Sound lab), a dictation
   with its slow replay (session), a word page sentence, and a learner
   card (fallback). Check airplane mode: everything except the fallback
   case must still play.
2. Measure and log in `docs/PERF_LOG.md`, in its row format (date, commit,
   device, mode, metric, value, note): APK size before/after, cold start
   (`python3 tool/perf_startup.py emulator-5554`), tap-to-sound latency
   (median of 10, e.g. from logcat timestamps or a small debug-only
   timer), and memory if the decision adds an on-device model.
3. Release checks on the final APK: no INTERNET, 16 KB aligned
   (`zipalign -c -P 16 -v 4`), `apksigner verify --print-certs` shows
   Yavor's key (SHA-256 `4746e20e…4c139`).
4. Then ask Yavor before installing on his phone (`adb install -r`, his
   key, data kept), and ask him to listen to the same five things.

## 7. Documentation

- `docs/DECISIONS.md`: the audio decision in one paragraph (link to the
  research), the playback package, the manifest and normalisation, how
  slow and varied speech work, the fallback, licences.
- `docs/CONTENT_GUIDE.md`: what a content author must do now (run the
  render command after adding JSON; how to add a phoneme hint).
- `docs/HANDOFF.md`: the render command, keys needed (as environment
  variable names only), and the new gotchas.
- `README.md`: one line in "What it does" and the render step in
  "Adding content"; update the APK size.
- `docs/WORKPLAN.md`: add a section for this work with status per task.

## 8. How to work

- Investigate before editing; open every file before changing it.
- Measure before optimising; any added complexity needs a number.
- Commit in coherent units with messages that explain why, ending with the
  attribution line your harness gives you. Run the gates before each
  commit: `dart format --set-exit-if-changed lib test integration_test
  test_driver`, `flutter analyze` (0 issues), `flutter test` (all green).
  Push only if Yavor says so.
- Large binary audio: check the total size before committing; if it is
  more than a few MB, ask Yavor whether to commit the clips or regenerate
  them in CI/on the Mac (and whether to use Git LFS). Do not decide that
  alone.
- Stop only for things only Yavor can do: running a render with his key,
  listening, installing on his phone, or a disagreement with the decision.

## 9. Done means

- [ ] Every content string plays the decided audio offline; learner text
      uses the decided fallback.
- [ ] Voice picker, voice rotation and both speed settings work with the
      new audio; R4 and R7 behaviour unchanged.
- [ ] Coverage, manifest, normalisation, service and cubit tests pass;
      all existing tests pass; analyzer clean; format clean; CI green.
- [ ] Release APK: no INTERNET, 16 KB aligned, Yavor's key, size logged
      against the decision's estimate.
- [ ] PERF_LOG, DECISIONS, CONTENT_GUIDE, HANDOFF, README, WORKPLAN
      updated; licences in the app.
- [ ] A short final message: what changed, the numbers, what Yavor should
      listen for on the phone, and anything left open.
