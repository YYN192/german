# Stufe: research the best German pronunciation audio (prompt for Claude Opus 5.5)

> **For Yavor, before you paste this.** Open a new Claude Code session in
> `~/StudioProjects/german_learning_app` with **Opus 5.5** and effort
> **xhigh** (or max). Nothing needs to be connected for this session:
> it researches, measures and writes a report, and it does **not** change
> the app. At the end it hands you a listening page to rate voices by ear,
> which is the one thing it cannot do itself. Paste everything below the
> line.

---

You are researching how **Stufe**, an offline German course for Android,
should pronounce German to a learner. Its owner, Yavor, a computer-science
student in Sofia who studies with it every day on a Xiaomi (Android 17,
HyperOS), listened to every German voice his phone offers and judged that
**none of them sounds acceptable**. Your job is to find the option with the
best **price-to-performance** for this app, prove it with evidence, and
write a decision that another session can implement without guessing.

**You do not implement anything in the app.** No changes under `lib/`,
`android/`, `test/`, `assets/` or `pubspec.yaml`. You may write scripts and
sample audio under `build/tts_research/` (gitignored) and the report files
named in §8. Read this whole prompt before your first tool call.

## 1. How the app speaks today (verified 2026-10-01; re-check before relying on it)

- Flutter 3.47.5, Dart 3.13, BLoC, Clean Architecture, feature-first.
  Android only, minSdk 24, targetSdk 36. Release APK is 22.5 MB (arm64,
  obfuscated, subset fonts).
- **One seam for all speech.** Every place that speaks calls
  `SpeechAvailabilityCubit` (`lib/features/speech/presentation/cubit/speech_availability_cubit.dart`):
  `speak(text, {slow})`, `speakVaried(text)` (a random installed German
  voice and a rate from {0.40, 0.50, 0.55}, used for listening practice),
  and `speakSequence(parts)` (letter-by-letter spelling with gaps). It
  calls one domain interface, `TextToSpeech`
  (`lib/features/speech/domain/services/text_to_speech.dart`): `check()`,
  `configure(voice, rate)`, `speak(text, rate, voice)`, `stop()`,
  `openSettings()`. The only implementation is `FlutterTtsService`
  (`lib/features/speech/data/flutter_tts_service.dart`, package
  `flutter_tts`), i.e. the phone's own TTS engine.
- **What gets spoken.** Almost everything comes from the bundled content
  (`assets/content/course.json` + 14 files in `assets/content/lesson01/`,
  638 items): noun lemmas with articles (`der Hund`), plurals, verb
  infinitives, **conjugated forms built at runtime** by the conjugation
  engine (`lib/features/content/domain/services/conjugation.dart`, e.g. the
  cells of a conjugation table: `du liest`), example sentences, the
  sentence bank, error-bank fixes, phrases and greetings, **letter names**
  (A–Z, Ä Ö Ü ß as "Eszett"), **sound-rule example words**, **minimal
  pairs** (e.g. ü/u, ö/o, long/short vowels, ich/ach) for discrimination
  drills, and the Sound lab. A rough count of the JSON gives ~1,100
  distinct German strings and ~10,000 characters; you must compute the
  exact set (§5, step 1), including the runtime-generated forms.
- **Not from content:** learner-made cards ("My cards", any noun and
  sentence the learner types), the Sound lab's "alphabet speller" (speaks
  any typed word letter by letter, so letter names only), and the
  settings preview "Guten Tag!".
- **Where audio matters most** (see `docs/RESEARCH.md`): E08 dictation
  (with a slow replay that counts as a hint), E09 letter names, E10
  sound-rule quiz, E10b long or short vowel, E11 minimal pairs (R7: high
  variability phonetic training needs **several distinct voices** and
  several speech rates), E12 "Say it" (R4: the learner speaks first, then
  the model audio plays), the feedback panel's speaker button and its slow
  variant, intro cards, guides, the word page, the tables.

## 2. Hard constraints (from the project; breaking one disqualifies an option)

1. **Offline at runtime.** The release APK must not request `INTERNET`,
   and the app must not need a network, an account or an API key on the
   phone. A cloud service may only be used **at build time on Yavor's
   Mac** to produce audio files that are bundled into the app.
2. **No secrets in the repository**, and you never create accounts, sign
   up for trials, accept terms, or enter or handle API keys or passwords.
   If evaluating a cloud service needs a key, write the script so it reads
   the key from an environment variable, and list it for Yavor to run.
3. **The learning design is fixed** (no gamification, speaking never
   affects scheduling). Audio is a teaching tool: **wrong pronunciation is
   the worst failure**, worse than robotic but correct audio.
4. **Content stays data.** Adding Lesson 2 must remain JSON plus, at
   most, one documented command that regenerates audio.
5. **Redistribution must be allowed.** The audio ships inside an app Yavor
   may give to others; the licence of every voice, model, recording or
   service output must allow that, with any attribution identified.

## 3. Priorities, in order

1. **Correct German pronunciation for a learner**: vowel length (Staat /
   Stadt, Beet / Bett), ü / ö / ä, ich-Laut vs ach-Laut, final devoicing
   (Tag → [k]), vocalised r (Vater [ɐ]), schwa, glottal stop, word stress,
   and **isolated items**: single words, **single letters** ("A" said as
   [aː], not "a"), letter names, minimal pairs. Many TTS systems are good
   at sentences and bad at isolated words and letters; test exactly that.
2. **Naturalness and intelligibility** at normal speed and at a **slow
   speed** that still sounds natural (not a time-stretched robot).
3. **Several clearly different voices** (at least 3, ideally 4–6: female
   and male, standard German) for the listening drills (R7).
4. **Cost**: free or close to it, one-off or yearly; account for free
   tiers and what happens when Lesson 2, 3 … are added.
5. **App size**: the APK is 22.5 MB today. Estimate the size each option
   adds; prefer options that add < 15 MB for Unit 1, and say how size
   grows per lesson.
6. **Coverage of text that is not known at build time** (learner cards,
   speller): what does each option do there? A fallback to the phone's
   voice is acceptable if clearly the best trade-off; say so honestly.
7. **Latency and reliability on the phone**: tap-to-sound under ~150 ms,
   no stutter, works in airplane mode.
8. **Maintenance**: how hard it is to regenerate audio for new content,
   upgrade voices, and keep the toolchain working on a Mac.

## 4. What to research (the option space)

Cover at least these families, and add any strong candidate you find.
Use current sources (2026); note the date you read each price or licence.

- **A. Pre-rendered audio from cloud neural TTS, bundled as files** (no
  network at runtime): Google Cloud Text-to-Speech (Neural2, Chirp 3 HD,
  Studio voices for de-DE), Microsoft Azure AI Speech (de-DE neural voices,
  incl. multilingual and HD), Amazon Polly (neural / generative de-DE),
  ElevenLabs, OpenAI TTS (gpt-4o-mini-tts and successors), and any newer
  service with strong German. For each: German voice list, quality notes,
  **IPA / SSML phoneme control** (`<phoneme alphabet="ipa">`, lexicons),
  prosody/rate control for natural slow speech, free tier and price per
  character, and **terms on storing and redistributing the output** in an
  app.
- **B. Pre-rendered audio from open models run locally on the Mac** (no
  account at all): Piper (VITS; German voices such as thorsten, kerstin,
  eva_k, karlsson, ramona, pavoque – check each voice's dataset licence),
  Kokoro (check German support), Coqui XTTS-v2 and successors, F5-TTS,
  StyleTTS 2, Matcha-TTS, MMS-TTS (deu), Parler-TTS, Zonos, and any 2026
  model with strong German. For each: quality, speed on an M5 Pro, IPA or
  phoneme input support, voices, and **licence of the code, the weights
  and the training data for redistributing generated audio**.
- **C. On-device neural TTS inside the app** (for text not known at build
  time, or as the whole solution): sherpa-onnx (Flutter plugin; Piper,
  VITS, Kokoro, Matcha models), other Flutter/Android-compatible ONNX or
  TFLite runtimes. Model size per voice, APK impact, cold-start and
  per-utterance latency on a modern Android phone, quality vs. B.
- **D. Human recordings** for isolated words, letters and minimal pairs,
  where TTS is weakest: Wikimedia Commons / Lingua Libre (CC BY-SA),
  Forvo (check whether its terms allow bundling at all), Wiktionary audio,
  open speech corpora (Common Voice is sentences by many speakers – check
  suitability and licence). Coverage of Stufe's actual word list, speaker
  consistency, audio quality, licence and attribution duties.
- **E. The status quo improved**: can the phone's own engine be made
  acceptable (Google's high-quality German network voices, installing
  voice data, SSML)? Include it as the baseline.
- **F. Hybrids**: for example pre-rendered neural audio for all content,
  human recordings for letters and minimal pairs, and the phone's engine
  or an on-device model only for learner-made text.

For pre-rendered options also research the **delivery side**: audio
format and bitrate for short mono speech that every Android 7+ device
decodes (Opus in Ogg vs. AAC in M4A vs. others; check Android media
format support per API level), loudness normalisation (e.g. −16 LUFS),
trimming silence, and a Flutter playback package that plays bundled
assets with low latency, needs no network permission, works with the
app's sealed architecture, and is maintained (just_audio, audioplayers,
flutter_soloud, others). Note whether a package merges permissions into
the manifest (the release manifest strips INTERNET anyway; check others).

## 5. Method

1. **Build the exact list of what the app can say.** Do not grep JSON.
   Write a throwaway Dart/Flutter test or script under `build/` that loads
   the real curriculum (see `test/helpers/content_fixture.dart` and
   `FileContentDataSource`) and walks every item, generator input and the
   conjugation engine to list every speakable string, tagged by kind
   (word, letter name, sentence, minimal-pair word, conjugation cell,
   phrase …) and by whether it needs multiple voices or a slow variant.
   Report the counts, total characters, and characters × voices × speeds.
2. **Shortlist** from §4 using published evidence (vendor docs, model
   cards, independent benchmarks and MOS studies, licence texts). Drop
   anything that breaks §2.
3. **Render a test set yourself** with every shortlisted option you can
   run without an account (B and C models locally; D recordings by
   download). Use a fixed test set of ~40 items chosen to expose
   weaknesses: 8 single letters and letter names (A, E, I, O, U, Ä, Ö, Ü,
   Eszett, Ypsilon), 10 minimal-pair words (Hüte/Hütte, Staat/Stadt,
   Beet/Bett, lesen/lösen, Bach/Buch-type ich/ach pairs from the content),
   8 isolated nouns with articles including umlauts and final devoicing,
   6 conjugated forms, 6 full sentences from the sentence bank, and 2 slow
   renderings. For cloud options (A), write the render script with the key
   read from an environment variable and **ask Yavor** to run it if he
   wants them included; do not sign up yourself.
4. **Measure what can be measured automatically.** You cannot judge audio
   by ear, so use proxies and say they are proxies: round-trip
   intelligibility (transcribe each clip with an open German ASR such as
   Whisper large-v3 run locally and compare to the text: word error rate),
   phoneme-level checks where possible (a phoneme recogniser vs. the
   content's own IPA, especially vowel length and ü/ö), duration and
   speaking rate, loudness, silence at the ends, file size per format and
   bitrate. Run on the Mac; keep every number.
5. **Prepare a blind listening test for Yavor**: one self-contained HTML
   page in `build/tts_research/listen.html` that plays the test set from
   each option in random order with the option names hidden, lets him
   rate naturalness and correctness 1–5 per clip, and shows a summary he
   can paste back. His ratings decide between options that pass the
   proxies.
6. **Estimate per option**: one-off and yearly cost for Unit 1 and per
   added lesson, APK size added, build time, latency, licence duties, and
   the work needed to integrate it (in files of this app).

## 6. Questions the decision must answer

- Which engine(s) and which exact voices, for which kinds of text?
- Pre-rendered, on-device, or hybrid? What happens for learner-made cards
  and the speller?
- Audio format, bitrate, sample rate, loudness target, file naming and the
  manifest shape that maps a spoken string (after NFC normalisation and
  whitespace trimming) to its clips.
- How many voices, which ones rotate in `speakVaried`, and how the slow
  variant is produced (separate render with SSML rate, or pitch-preserving
  playback speed) and why.
- How IPA or phoneme hints are supplied for letters and tricky words, and
  where those hints live (content JSON fields? a lexicon file?), keeping
  "content stays data".
- The exact render command(s) Yavor runs on his Mac, what accounts or keys
  they need (if any), and what they cost.
- Licence and attribution text that must ship in the app (About →
  Licences) or in the repo.
- The risks, and what would make you change the recommendation.

## 7. Rules while working

- Investigate before claiming; cite a source (URL and date read) for every
  price, limit and licence statement. If two sources disagree, say so.
- Do not install anything globally on the Mac without asking. Use virtual
  environments under `build/tts_research/` and delete large models when
  done unless the decision needs them again (say how to re-fetch).
- Do not touch the phone: no installs, no app changes. The emulator is
  fine for latency experiments with a throwaway Flutter app under
  `build/`, never with Stufe's package id.
- Keep notes on disk as you go (`build/tts_research/notes.md`), so a
  compacted context loses nothing.
- Stop and ask Yavor only for things only he can do: running a cloud
  render with his own key, rating the listening page, or a licence
  question that needs his judgement. Carry on with everything else.

## 8. Deliverables

1. **`docs/TTS_RESEARCH.md`**: the report. Lead with the recommendation in
   three sentences. Then a comparison table (option × priorities in §3,
   with numbers), the evidence and sources, the proxy measurements, the
   listening-test results (or "pending Yavor"), costs, sizes, licences,
   risks, and the options you rejected and why.
2. **`docs/TTS_DECISION.md`**: the implementation contract, in exactly
   these sections so the implementing session can follow it literally:
   `Engines and voices` · `What is pre-rendered and what is not` ·
   `Fallback for unknown text` · `Slow and varied speech` · `Phoneme hints`
   · `Audio format` · `Manifest format` (with a JSON example) · `Render
   command` (exact, with env vars, run from the repo root) · `Playback
   package` (name, version, why) · `Licences and attribution` (exact text)
   · `Expected APK size` · `Acceptance checks` (what must be true when the
   implementation is done) · `Open questions for Yavor`.
3. The render and evaluation scripts you wrote, attached to the report as
   **proposed** files for `tool/` (put them under `build/tts_research/`
   and describe them; the implementing session decides whether to commit
   them).
4. A short final message to Yavor: the recommendation, what it costs, what
   it adds to the APK, what he must do (rate the page, maybe run one
   command with his key), and that `docs/archive/TTS_IMPLEMENTATION_PROMPT.md` is
   ready to use once he approves the decision.

Commit only `docs/TTS_RESEARCH.md` and `docs/TTS_DECISION.md`, with a
message that explains the recommendation. Do not push unless Yavor asks.
