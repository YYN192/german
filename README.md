# Stufe

**One step ahead of forgetting.**

*die Stufe*: step, level.

[![CI](https://github.com/YYN192/german/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/YYN192/german/actions/workflows/ci.yml)
[![Licence: GPL-3.0](https://img.shields.io/badge/licence-GPL--3.0-blue.svg)](LICENSE)

> **За журито на НОИТ (рег. № 221):** започнете от
> [`docs/noit/jury-guide.md`](docs/noit/jury-guide.md). Другите читатели:
> [`docs/README.md`](docs/README.md) показва кой документ за какво е.

Stufe is an offline German course for Android. It combines spaced
repetition (FSRS) with 29 short, targeted exercise types. They take you
from recognising a word to typing it, conjugating it and using it in a
sentence. It covers **Unit 1**: the alphabet, letter sounds, der/die/das
with plurals, personal pronouns, du/Sie, the present tense, the
accusative (den, einen) and the Perfekt (habe gemacht, bin gekommen).

There is no account, no ads and no analytics, and the only gamification
is a forgiving streak and XP for first attempts. The release build does
not even request the `INTERNET` permission. Stufe is a НОИТ 2026/27
project; the next version adds **optional** accounts that sync progress
across devices, and Stufe Studio for publishing lessons (see
[Roadmap](#roadmap)). Without an account, it will keep working exactly
as it does now.

Where it is going (`docs/VISION.md`, 2026-12-07): two tracks to A2
(Cambridge IGCSE German, and the first stage on the road to TestDaF), a
native iOS app, and one paid feature, Stufe Plus, an AI tutor.
Everything else stays free.

<p align="center">
  <img src="docs/screenshots/today.png" width="19%" alt="Today: the date, the streak and XP, today's plan, one Begin button and the course step">
  <img src="docs/screenshots/learn.png" width="19%" alt="Learn: the Unit 1 topics as numbered steps, the next one marked Next">
  <img src="docs/screenshots/session.png" width="19%" alt="A session: a listening question with key-like answer buttons and the XP counter">
  <img src="docs/screenshots/library.png" width="19%" alt="Library: every word with its article badge">
  <img src="docs/screenshots/progress.png" width="19%" alt="Progress: streak, best streak, XP and mastered cards, then reviews per day and true retention">
</p>

---

## Contents

- [What it does](#what-it-does)
- [How learning works](#how-learning-works)
- [The 29 exercise types](#the-29-exercise-types)
- [Course content](#course-content)
- [Getting started](#getting-started)
- [Installing on a phone](#installing-on-a-phone)
- [Project structure](#project-structure)
- [Architecture](#architecture)
- [Testing](#testing)
- [Performance](#performance)
- [Pronunciation audio](#pronunciation-audio)
- [Release builds](#release-builds)
- [Privacy and permissions](#privacy-and-permissions)
- [Adding content](#adding-content)
- [Tech stack](#tech-stack)
- [AI development system](#ai-development-system)
- [GitHub workflow](#github-workflow)
- [Documentation](#documentation)
- [Roadmap](#roadmap)
- [Licences](#licences)

---

## What it does

| Screen | What you get |
|---|---|
| **Today** | A dated notebook page: one sentence says what today holds ("12 reviews and 5 new words. About 6 minutes."), one button starts it, and the plan is crossed off as you go. **Just 5 minutes** is always there, also as a launcher shortcut. Below: this week from Monday against the days you chose, your step in the course, and the words that keep slipping. After a break, a paced catch-up plan replaces the backlog. |
| **Learn** | The Unit 1 topics in course order, with mastery rings. Each topic has a short guide: 1–2 "try first" questions, then the rule, then practice for that topic alone. |
| **Session** | Exercises chosen per card and per stage. Feedback shows the correct form, a letter-by-letter diff, the reason (the rule), audio and your memory hook. "I knew it" can override a harsh verdict. |
| **Library** | All 392 entries, searchable in German or English (umlaut-folding: *ae* finds *ä*). Filters by topic, word type, gender and study state. Tables (alphabet, sounds, verbs, pronouns) and the **Sound lab** for minimal pairs and spelling. |
| **Word page** | Article badge, plural, example, rule, audio, your memory hook, and every card's schedule. A card can be paused. |
| **Progress** | Reviews per day, **true retention** (first-try answers on cards in review against your target), a 14-day due forecast, mastery per topic, slowest items and leeches. |
| **My cards** | Your own nouns, with the same validation, badges and exercises as the course. |
| **Settings** | Daily new items, days a week, retention target (0.80–0.95), theme, gender colours on/off, speech (phone voice or the bundled **Stufe voices**), a daily reminder, and **backup/restore** as a JSON file. |

Everything works without a German text-to-speech voice. Listening
exercises simply step aside, and a banner explains how to install one.
It speaks with the phone's own German voice, or, if you choose
"Stufe voices" in Settings, with recordings bundled in the app (see
[Pronunciation audio](#pronunciation-audio)).

## How learning works

The design follows the research in [`docs/RESEARCH.md`](docs/RESEARCH.md); the interface follows the design research in [`docs/research/`](docs/research/README.md).
The short version:

- **Retrieval, not re-reading.** Every exercise asks for an answer before
  it shows anything, and every answer gets corrective feedback.
- **Spaced repetition with FSRS.** Each item is split into **facets**
  (meaning, production, gender, plural, conjugation, individual verb
  forms, and so on). Each facet is its own card with its own FSRS
  schedule. The retention target is 0.90 by default.
- **A ladder per card.** The first exposure is an intro card. Then
  multiple choice as a stepping stone, then typed production. Multiple
  choice is never the end point.
- **Gender with colour, shape and text.** A der/die/das badge always uses
  all three, so colour is never the only cue:

  | der | die | das | plural only |
  |---|---|---|---|
  | blue rounded square | red circle | green pointed chip | neutral pill, "die (pl.)" |

- **Rules plus transfer.** Gender rules are practised on unseen nouns,
  with about 25% exception traps. Verb rules are practised on unseen
  verbs.
- **Interleaving after blocking.** A topic session is blocked, for
  learning the rule. Scheduled sessions interleave topics and exercise
  types.
- **Speaking never touches the schedule.** Speech recognisers are too
  noisy to grade with, so "Say it" is logged for statistics only.
- **Leeches get help, not punishment.** A card forgotten 4 times offers
  to add a memory hook (shown every time the item comes up) or to pause
  the card.
- **Light, honest gamification.** A streak that forgives one rest day a
  week (never two in a row) and XP for graded first attempts (BRIEF R10,
  amended 2026-12-01). No hearts, leagues, gems, flames or answer timers.
  Response time is recorded only to estimate session length and to list
  the slowest items.

Answers are saved when you tap **Continue**, not on Check. That is what
lets "I knew it" turn a wrong answer into a correct one without undoing a
review.

## The 29 exercise types

| Code | Exercise | Code | Exercise |
|---|---|---|---|
| E01 | Flashcard (self-graded, with interval previews) | E14 | Quick conjugate |
| E02 | Multiple choice | E15 | Verb group sort |
| E03 | Typed production | E16 | Spot the error |
| E04 | Article sprint | E17 | Pronoun swap |
| E05 | Plural forge | E18 | Who could it be? |
| E05b | Number check (singular/plural only) | E19 | du or Sie? |
| E06 | Gender-rule detective | E20 | Sequences & time |
| E07 | Cloze in context | E21 | Compass |
| E08 | Dictation | E22 | Capitalisation fix |
| E08b | Spelling dictation | E23 | Nominalise |
| E09 | Letter names | E24 | Animal families |
| E10 | Sound-rule quiz | E25 | Country chunks |
| E10b | Long or short? | E26 | Sentence builder |
| E11 | Minimal pairs | E27 | Translate the sentence |
| E12 | Say it (speech, practice only) | E28 | Accusative (den, einen, mich) |
| E13 | Conjugation grid | E29 | Perfekt (haben/sein + Partizip II) |

The catalogue lives in
[`exercise_type.dart`](lib/features/practice/domain/entities/exercise_type.dart);
the brief's §5 describes each type.

## Course content

**Unit 1: First Steps.** 638 content items in 16 JSON files under
[`assets/content/lesson01/`](assets/content/lesson01/):

- The German alphabet · A–Z words · Letters & sounds · Sound-rule words
- Nouns: capitals, gender, plural · Which nouns are der / die / das
- Days, months, seasons, times of day · Directions & weather
- Countries & "Ich komme aus…" · Personal pronouns
- du or Sie? Greetings & small talk
- Regular present tense · Stems in -s/-ß/-z, -t/-d, -eln ·
  Vowel-changing verbs · sein, haben, wissen
- The accusative: den, einen (35 sentences with lesson nouns, written for
  Stufe; a third of them are feminine, neuter or plural objects that do
  not change) and the object pronouns mich, dich, ihn … (18 sentences)
- Perfekt: haben or sein + Partizip II, for the 41 verbs with principal
  parts

The content was built from Bulgarian course handouts, with the errors in
them corrected. Every correction is listed in
[`docs/DECISIONS.md`](docs/DECISIONS.md#source-corrections-90).

## Getting started

**Requirements**
- Flutter **3.50.3** (stable), with Dart 3.14
- The Android SDK (Android Studio or the command-line tools) with an
  emulator or a phone. The minimum is Android 7.0 (API 24); the app
  targets API 36.

```bash
git clone https://github.com/YYN192/german.git
cd german
flutter pub get
flutter run                 # on an emulator or a connected phone
```

**Everyday commands**

```bash
dart format lib test integration_test test_driver tool   # format
flutter analyze                                     # must report 0 issues
flutter test                                        # the whole suite (~10 s)
dart run build_runner build --delete-conflicting-outputs   # after changing lib/db/
```

`lib/db/app_database.g.dart` is generated but committed, so a fresh clone
builds without running `build_runner`.

## Installing on a phone

Build a release APK for a 64-bit ARM phone (any phone from the last
several years):

```bash
flutter build apk --release --target-platform android-arm64 \
  --obfuscate --split-debug-info=build/symbols \
  --extra-gen-snapshot-options=--strip
# → build/app/outputs/flutter-apk/app-release.apk  (~27.6 MB)
```

**Over USB:** enable Developer options → USB debugging, then:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

**Over Wi-Fi (Android 11+):** Developer options → Wireless debugging.
Pair once with "Pair device with pairing code":

```bash
adb pair PHONE_IP:PAIRING_PORT      # asks for the 6-digit code
adb connect PHONE_IP:PORT           # the port on the Wireless debugging screen
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

If the IP shown on the phone doesn't answer, `adb mdns services` lists
the address the phone actually announces.

> **Keep your progress.** `adb install -r` updates in place and keeps the
> app's data, but only if the new APK is signed with the **same key** as
> the installed one. Builds from different machines use different debug
> keys, so a mismatch is refused (your data is safe, but the update
> doesn't install). Never uninstall to "fix" that: uninstalling deletes
> your progress. Export a backup first (Settings → Export backup).

## Project structure

```text
.
├── lib/
│   ├── main.dart               # DI → bootstrap → runApp
│   ├── app/                    # GetIt setup, bootstrap, go_router, shell, StufeApp
│   ├── core/                   # shared by every feature; only the gender badge uses a content entity
│   │   ├── events/             # ProgressChanges: "stored progress changed" signal
│   │   ├── l10n/strings.dart   # most English UI strings (the rest: #81)
│   │   ├── random/ result/ time/   # Rng, Result/Failure, Clock
│   │   ├── text/               # normalisation, diff, tokens
│   │   ├── theme/              # tokens (colours, spacing), light/dark themes
│   │   └── widgets/            # gender badge, umlaut key row, diff text, …
│   ├── db/                     # drift schema (9 tables) + generated code
│   └── features/
│       ├── content/            # JSON parser, entities, Curriculum, conjugation engine
│       ├── srs/                # facets, StudyCard, FSRS adapter, unlocker, repository
│       ├── practice/           # exercises, generators, evaluators, session builder, SessionBloc
│       ├── today/ learn/ library/ progress/ settings/   # the screens
│       ├── backup/             # JSON export/import
│       └── speech/             # TTS and speech recognition
├── assets/
│   ├── content/                # the course: course.json + lesson01/*.json
│   ├── audio/                  # optional bundled "Stufe voices" clips
│   ├── sounds/                 # answer-sound WAVs
│   ├── fonts/                  # Stufe Serif, Stufe Sans (SIL OFL)
│   └── icon/
├── test/                       # app/, content/, core/, db/, features/, integration/, benchmark/, helpers/
├── integration_test/           # on-device smoke, backup and grammar tests; performance benchmarks
├── test_driver/                # drivers for the benchmarks and screenshots
├── tool/                       # benchmarks, release, CI checks, git hooks, audio, fonts, icon, AI log
│   └── tts_research/           # pronunciation-audio research kit + listening page
├── site/                       # the promo website
├── docs/                       # plan, handoff, decisions, research, perf log; archive/
├── android/                    # the shipping platform
└── ios/ macos/                 # Flutter scaffolding only, not supported
```

Each feature has up to three layers:

```text
features/<name>/
├── domain/         # entities, repository interfaces, use cases, services (pure Dart)
├── data/           # repository implementations, drift and platform code
└── presentation/   # cubits/blocs, pages, widgets
```

## Architecture

```mermaid
flowchart TD
    UI["Pages and widgets"] -->|events, calls| SM["Cubits · SessionBloc"]
    subgraph domain["Domain (pure Dart)"]
        UC["Use cases"]
        S["Services and entities<br/>exercises, evaluators, planner"]
        I["Interfaces<br/>repositories · scheduler · phone services"]
    end
    SM --> UC
    SM --> S
    SM --> I
    UC --> S
    UC --> I
    I -.implemented by.-> Repo["Data: repositories"]
    I -.implemented by.-> Adapt["Data: adapters<br/>FSRS · speech · audio · reminders<br/>backup files · shortcuts"]
    Repo --> DB[("drift / SQLite<br/>background isolate")]
    Repo --> Content[["JSON course<br/>assets/content"]]
    Adapt --> Phone["Plugins, package:fsrs<br/>and assets/audio"]
    SM -.notify.-> PC(["ProgressChanges"])
    PC -.reload.-> SM
```

- **Clean layers.** `domain/` imports neither Flutter nor drift. Drift
  row types never leave `data/`. `core/` has one import from a feature:
  the gender badge uses the content `Gender` enum.
- **Errors are values.** Repository methods return a sealed `Result<T>`
  (`Ok` / `Err` with a typed `Failure`), so callers handle expected
  failures without exceptions.
- **State.** Cubits hold immutable `Equatable` states. Today, Learn,
  Progress, the word page, Sound lab and the session use sealed state
  classes (for example Loading / Ready / Failed). Library, "My cards" and
  backup keep one state class with fields. A cubit calls a use case or
  reads a repository directly. The session is a `Bloc`, because order
  matters (submit → feedback → continue). All of its events go through
  **one sequential queue**, so a double tap or a Finish during a save
  can't record an answer twice.
- **Dependency injection.** [GetIt](lib/app/di.dart) is grouped by
  feature. go_router provides each screen's cubit with `BlocProvider`, so
  it closes with its route. The settings and speech-availability cubits
  live as long as the app. The database, content source, clock and phone
  services are passed in, which lets tests swap in fakes.
- **Routing.** A go_router `StatefulShellRoute` keeps the four tabs alive
  and cross-fades between them: a bottom bar on phones, a rail on wide
  screens. Sessions, guides, word pages and settings open above the shell.
- **Time and randomness are injected** (`Clock`, `Rng`), so a test can
  simulate 30 days of study without waiting.
- **Startup.** `main()` registers dependencies, then `bootstrap()` loads
  settings and content in parallel, loads your own cards and suspends
  cards whose item disappeared. Only then does `runApp` draw the first
  frame. The launch screen uses the app's own colours in light and dark
  mode.
- **Content is data.** German words, sentences and guides are JSON. The
  Dart code holds only grammar (articles, pronouns, conjugation endings,
  auxiliaries such as `ist` / `hat`, and explanations that quote them) and
  a few fixed samples such as the voice test phrase
  (`docs/DECISIONS.md`, 2026-12-14). A new lesson
  is JSON files listed in `course.json`, their folder added to
  `pubspec.yaml`, and the audio list updated
  (`test/content/audio_coverage_test.dart` checks it). No new Dart is
  needed for the existing exercise types.

[`docs/architecture.md`](docs/architecture.md) has the module table and
how a study session flows.

Deviations from the original brief and every judgement call are recorded
in [`docs/DECISIONS.md`](docs/DECISIONS.md).

## Testing

**643 tests pass**, and 4 benchmarks are skipped unless asked for
(`flutter test` on the Mac, commit `7289478`, 2026-10-26). The layers:

| Kind | Where | Examples |
|---|---|---|
| Content integrity | `test/content/` | ids, references, plurals, verb tables, cloze gaps; every §9 item of the brief is present |
| Domain | `test/features/*/` | FSRS adapter, facet unlocker, a 30-day study simulation, every generator × stage, evaluators |
| Bloc | `test/features/practice/` | session flow, the leech flow, cross-event concurrency (a gated repository holds a save open) |
| Widget / app flows | `test/app/` | Today → session → summary, Library, Settings, backup round trip with identical due dates |
| Accessibility | `test/app/accessibility_test.dart`, `test/features/today/today_page_a11y_test.dart` | every screen in light and dark at 1.0× and 1.6× text: 48 dp tap targets, labels, contrast |
| Layout with real fonts | `test/core/gender_badge_layout_test.dart` | article badges at 1.0–2.0× text with the real Stufe Sans |
| On device | `integration_test/` | fresh install → session → summary → Progress → backup; frame and per-screen benchmarks |

```bash
flutter test                                                   # everything except benchmarks
flutter test test/content                                      # after editing content JSON
flutter test integration_test/app_smoke_test.dart -d EMULATOR  # on an emulator only
```

> **Never run integration tests or `flutter drive` against a phone with
> real progress:** Flutter's tooling uninstalls the app when the run
> ends. `tool/perf_frames.py` and `tool/perf_screens.py` are the safe way
> to benchmark on a phone: they install the benchmark as a separate app,
> `dev.yyn192.stufe.perf`, and never replace Stufe.

Tests are named Given / When / Then and use `bloc_test` and `mocktail`.
Helpers such as `setUpApp`, the fakes, `pumpUntil` and the session
driver are in [`test/helpers/`](test/helpers/).

## Performance

Performance work is measured before and after every change. Changes that
don't beat noise are reverted, and every number is in
[`docs/PERF_LOG.md`](docs/PERF_LOG.md).

```bash
# Data paths at 1-year scale (1,674 cards, ~36k review logs), no device needed
flutter test --tags benchmark --run-skipped test/benchmark

# Frames on a device, profile mode, with a year of data: 3 runs, medians
python3 tool/perf_frames.py DEVICE_ID
# … the same for the accusative and Perfekt topic sessions (E28, E29)
python3 tool/perf_frames.py DEVICE_ID 3 --target integration_test/perf_grammar_test.dart

# Tap → content for every screen on a device, profile mode, a year of
# data: 5 runs, medians (--source DIR measures another checkout)
python3 tool/perf_screens.py DEVICE_ID

# Cold start (time to first frame) on a device: release build, 5 runs
flutter build apk --release --target-platform android-arm64
python3 tool/perf_startup.py DEVICE_ID
```

Current state (the optimisation pass is complete, see
[`docs/WORKPLAN.md`](docs/WORKPLAN.md)):
- **Frames** on a Xiaomi at 120 Hz with a year of data: 98.4% of frames
  within the 8.3 ms budget, none over 16.7 ms; drawing (raster) 3 ms at
  the 99th percentile.
- **Cold start**: about 1.3 s on the Pixel 9 emulator and about 0.35–0.5 s
  on a Xiaomi (Android 17), against a 1.5 s budget.
- **Data paths at a year of use**: the Progress screen's UI stall went
  from 17.7 to 6.5 ms and Today's from 7.9 to 6.2 ms (SQL aggregates);
  after a session only the visible tab reloads (4 reloads → 1).
- **Size**: release APK 24.67 → 22.47 MB (obfuscation, font subsetting).
- **Tap → content** on the Xiaomi with a year of data: every screen is
  visible within 100 ms of the tap (budget 300 ms). The slowest, Progress,
  went from 199 to 99 ms; frames over 8.3 ms: 0–1 per screen.
- **Report with graphs:** [Stufe Performance Report](https://claude.ai/artifact/Vt37YvytxPh43y5ZTrbHFa)
  (source `docs/perf_report.html`).

## Pronunciation audio

Stufe speaks with the phone's own German voice by default. **Settings →
Speech → Voice → Stufe voices** switches the course to recordings bundled
in the app. They work offline, and the release build still has no
`INTERNET` permission.

- **What is recorded:** the course can speak 1,977 German strings,
  counted by running every exercise generator over the real curriculum.
  1,640 of them have clips. 18 failed the automatic check
  (`tool/tts/fallback.txt`), and 319 sentences added with the accusative,
  the Perfekt and the new Today page are not rendered yet
  (`tool/tts/pending.txt`); both use the phone voice.
- **Two voices:**
  - Jonas speaks everything.
  - Lena joins him for the minimal pairs and letter names, so listening
    drills still rotate voices.
  - Both come from Qwen3-TTS (Apache-2.0), rendered on the Mac. Each voice
    is designed once and every clip is cloned from it.
- **Size:** 3.8 MB of Ogg Opus, played with `just_audio`. The release APK
  goes from 22.5 to 27.6 MB.
- **Your own cards** always use the phone voice.
- **Why it is optional:** in a blind listening test, Qwen3 clearly beat the
  open alternatives. Its sentences scored 5/5, but its letters only about
  3/5, and it was not judged substantially better than a good phone voice.
  - Research: [`docs/TTS_RESEARCH.md`](docs/TTS_RESEARCH.md).
  - Decision: [`docs/TTS_DECISION.md`](docs/TTS_DECISION.md).
- **New content:** run `tool/tts/render.sh`. It renders only what changed,
  and the first run downloads about 13 GB of models into `build/tts/`.
  `flutter test` fails if a string is neither rendered nor listed as
  pending.

## Release builds

```bash
flutter build apk --release --target-platform android-arm64 \
  --obfuscate --split-debug-info=build/symbols \
  --extra-gen-snapshot-options=--strip
BT=~/Library/Android/sdk/build-tools/<version>
$BT/aapt2 dump permissions build/app/outputs/flutter-apk/app-release.apk   # no INTERNET
$BT/zipalign -c -P 16 -v 4 build/app/outputs/flutter-apk/app-release.apk   # 16 KB aligned
$BT/apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk
```

`bash tool/ci/check_release_apk.sh APK 28.5` runs the same checks as CI:
no `INTERNET`, 16 KB alignment, size, and no DWARF or symbol table in
`libapp.so`. Gradle's NDK strip removes those before packaging;
`--extra-gen-snapshot-options=--strip` makes the Dart compiler drop them
too, which only silences its "unobfuscated DWARF" warning (the APK is
byte-identical, see `docs/DECISIONS.md`).

**Crash traces.** An obfuscated build prints stack traces as addresses.
Keep the build's `build/symbols/…/app.android-arm64.symbols` and
translate a trace with it. `flutter symbolize` in Flutter 3.47.5 can't
read these symbols ("Cannot locate isolate instructions section"; not
rechecked on 3.50.3), so use `native_stack_traces` 0.7.0 directly:

```bash
dart pub global activate native_stack_traces 0.7.0
dart pub global run native_stack_traces:decode translate \
  -d build/symbols/v1.1.0/app.android-arm64.symbols -i trace.txt
```

`android/app/src/release/AndroidManifest.xml` removes `INTERNET`, even
if a plugin declares it. Debug and profile builds keep it for hot reload.
Release signing comes from `android/key.properties` (gitignored); without
it the build is signed with the local debug key, which is fine for
sideloading. Creating the key and moving a phone over to it is described
in [`docs/HANDOFF.md`](docs/HANDOFF.md#signing). The bundled fonts are
subset to what the app shows and what a learner may type, checked by
`test/content/font_coverage_test.dart`.

## Privacy and permissions

Nothing leaves the phone: there is no backend, account, analytics or
crash reporting. This changes only for learners who choose to sign in,
once accounts arrive (phase C2 of the [roadmap](#roadmap)): their
progress is then copied to a server in the EU, and they can delete it
with their account. The design is in
[`docs/CLOUD_DECISION.md`](docs/CLOUD_DECISION.md#accounts-and-privacy).
What the release APK asks for today, and why:

| Permission | Why |
|---|---|
| `RECORD_AUDIO` | "Say it" and speaking steps. Asked on first use; refusing turns the speaking steps off and changes nothing else. |
| `POST_NOTIFICATIONS` | The optional daily reminder (Android 13+). Asked only when you turn it on. |
| `RECEIVE_BOOT_COMPLETED` | Keeps the reminder after a restart. |
| `VIBRATE` | Reminder notification. |

Backups are plain JSON files that you export and import yourself through
the share sheet and the file picker.

## Adding content

New lessons are JSON only: no Dart changes are needed for nouns, verbs,
phrases or guides. See [`docs/CONTENT_GUIDE.md`](docs/CONTENT_GUIDE.md),
then run `flutter test test/content`. The integrity test names the file
and item when something is wrong. Then run `tool/tts/render.sh`, so the
optional Stufe voices cover the new German.

## Tech stack

| Area | Choice |
|---|---|
| UI | Flutter 3.50, Material 3, Stufe Serif + Stufe Sans |
| State | `flutter_bloc` 9, `bloc_concurrency`, `equatable` |
| DI and routing | `get_it`, `go_router` |
| Storage | `drift` (SQLite on a background isolate), timestamps as ISO-8601 UTC text |
| Scheduling | `fsrs` 2.x behind a `SpacedRepetitionScheduler` interface |
| Speech | `flutter_tts` (phone voices), optional bundled audio (Qwen3-TTS clips played with `just_audio`), `speech_to_text` |
| Other | `flutter_local_notifications` + `timezone`, `share_plus`, `file_picker`, `fl_chart` |
| Tests | `flutter_test`, `bloc_test`, `mocktail`, `integration_test`, `flutter_driver` |
| CI | GitHub Actions: format, analyze, tests with coverage, release APK checks, secret and dependency scans, Claude review; Dependabot (see [GitHub workflow](#github-workflow)) |

## AI development system

Stufe is developed with a documented, auditable agent workspace: Claude Code
in cmux, Linear plus GitHub for organisation, Playwright for web surfaces,
Greptile as an additional PR reviewer, and free local FLUX.1-schnell for
reviewed custom artwork. Paid Mobbin, fal and Higgsfield services are not
used. The agents are development tools and are not included in the app.

See [`docs/AI_SYSTEM.md`](docs/AI_SYSTEM.md) for the session contract, tool
boundaries and attribution. Gemini in Antigravity performed the final branch
integration for the latest development batch; the current HEAD is a later
Claude-assisted documentation sync.

## GitHub workflow

How work is tracked and checked is in
[`CONTRIBUTING.md`](CONTRIBUTING.md). The short version:

- **Issues** come from six forms: bug, German content error,
  pronunciation, feature, performance and task. Every issue carries
  `type:`, `area:`, `priority:` and `size:` labels
  ([`.github/labels.yml`](.github/labels.yml)) and belongs to one
  milestone. Big ones are split into sub-issues.
- **Changes** go through a short-lived branch and a squash-merged PR
  (template with the project rules). Direct pushes to `main` are still
  possible: GitHub branch protection is not turned on (it became
  available when the repo went public on 2026-12-07), and every push is
  rated afterwards.
- **CI** runs only the jobs whose files changed:
  - format and analyze with `--fatal-infos`;
  - tests with a coverage table;
  - a release APK check: no INTERNET, 16 KB aligned, size budget;
  - workflow lint (actionlint, zizmor).

  `CI result` is the single gate.
- **Security:** gitleaks over the whole history, OSV-Scanner on
  `pubspec.lock`, Dependabot alerts and security updates. Every action
  is pinned to a commit SHA and only allow-listed actions can run.
  See [`SECURITY.md`](SECURITY.md).
- **Dependabot** opens grouped PRs every Monday. Dart patch updates
  merge themselves once CI is green.
- **Claude:**
  - reviews every PR;
  - answers `@claude` in issues and PRs;
  - rates every push to `main` (needs the `CLAUDE_CODE_OAUTH_TOKEN`
    secret).
- **Releases:** `tool/release.sh X.Y.Z` bumps the version, tags it and
  builds the signed APK on the Mac. The tag makes a draft release with
  notes grouped for learners; the script publishes it once the APK is
  attached and checked.
- **Local hooks** (`bash tool/githooks/install.sh` once):
  - secret scan and format check before every commit;
  - analyze and tests before every push.

## Documentation

| File | What's in it |
|---|---|
| [`docs/HANDOFF.md`](docs/HANDOFF.md) | Status, build and run, a map of the code, gotchas: start here |
| [`docs/VISION.md`](docs/VISION.md) | What Stufe is for, who it is for, the tracks, Stufe Plus and the order of work to 1 March 2027 |
| [`docs/AI_SYSTEM.md`](docs/AI_SYSTEM.md) | The agent workspace, mandatory session workflow, free design tooling and AI attribution |
| [`docs/WORKPLAN.md`](docs/WORKPLAN.md) | What is next and by when: the cloud plan, milestones, the НОИТ timeline |
| [`docs/CLOUD_DECISION.md`](docs/CLOUD_DECISION.md) | Optional accounts, sync, content packs and Stufe Studio: the approved design |
| [`docs/BRIEF.md`](docs/BRIEF.md) | The original build brief, amended where decisions changed it |
| [`docs/DECISIONS.md`](docs/DECISIONS.md) | Every deviation from the brief and every judgement call, dated |
| [`docs/compliance/`](docs/compliance/traceability-matrix.md) | Every НОИТ 2026–2027 rule with its source page, status and evidence; the Приложение 6в assessment matrix; the evidence index |
| [`docs/RESEARCH.md`](docs/RESEARCH.md) | The learning research behind the design, with sources |
| [`docs/research/`](docs/research/README.md) | The design research library: every source read, the principle ledger, the screen-by-screen audit |
| [`docs/CONTENT_GUIDE.md`](docs/CONTENT_GUIDE.md) | How to add a lesson and how to change published content |
| [`docs/PERF_LOG.md`](docs/PERF_LOG.md), [`docs/VERSIONS.md`](docs/VERSIONS.md) | Every performance measurement; size and tests per release |
| [`docs/TODAY_DECISION.md`](docs/TODAY_DECISION.md), [`docs/TODAY_RESEARCH.md`](docs/TODAY_RESEARCH.md) | The Today page: the design contract and the research behind it |
| [`docs/TTS_DECISION.md`](docs/TTS_DECISION.md), [`docs/TTS_RESEARCH.md`](docs/TTS_RESEARCH.md) | The Stufe voices: what was built, and the research and listening test |
| [`tool/tts_research/README.md`](tool/tts_research/README.md) | The audio research scripts, test set, scores and the blind listening page |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | Issues, labels, branches, commits, releases and every workflow |
| [`docs/ONBOARDING.md`](docs/ONBOARDING.md), [`docs/prompts/`](docs/prompts/) | Joining the project with Claude Code; ready-to-paste prompts |
| [`SECURITY.md`](SECURITY.md) | Reporting, leaked secrets, what guards the repository |
| [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md) | How people treat each other here, and how to report a problem |
| [`docs/archive/`](docs/archive/) | Finished prompts and the task tables of earlier plans |

## Roadmap

Stufe is a НОИТ 2026/27 project („Софтуерни приложения“, VIII–X).

**Authors:** Yavor Nikolov (maintainer) and Viktor Devanathan
(co-author since 2026-10-25; interface and visual design).

The product vision (`docs/VISION.md`, 2026-12-07) sets the order of
work to 1 March 2027: onboarding first, then accounts and sync, a
content system before a full curriculum, a native iOS app, one ladder
home screen in place of Today and Learn, and the AI tutor (Stufe Plus).
`docs/WORKPLAN.md` → "Build plan to 01.03.2027" splits this into seven
parallel workstreams; the cloud phases cover accounts, sync and the
content system.

The plan to the submission (documentation on paper by 25.02.2027, upload
by 01.03.2027), with dates and hours, is in [`docs/WORKPLAN.md`](docs/WORKPLAN.md):

1. **Local groundwork** (C1): a database schema ready for sync, and
   content rules that never lose a learner's progress when a lesson is
   corrected.
2. **Optional accounts** (C2, by 06.12.2026): email or Google sign-in on
   Supabase (EU), delete account, a privacy page.
3. **Sync** (C3, by 10.01.2027): progress on the phone, a tablet and a
   laptop, working offline and merging when back online.
4. **Content packs, Stufe Studio and a web version** (C4–C6, by
   07.02.2027): lessons written, reviewed by teachers and published
   without a new app release; Lesson 2 is the first pack.
5. **Pilot** (C7, by 21.02.2027) with school classes and German teachers.

Alongside: listening checks of the Stufe voices (#7), the microphone and
TalkBack checks on the phone (#9, #10), and Lesson 2 (#13).

Done so far: Unit 1 with 29 exercise types, the performance pass and its
report, the release signing key, the optional Stufe voices, the
accusative (E28), the Perfekt (E29) and the redesigned Today page.

## Licences

Stufe is free software under the GNU General Public License, version 3
([`LICENSE`](LICENSE)), as the НОИТ regulation requires.
Copyright © 2026 Yavor Nikolov and Viktor Devanathan. Stufe comes with no
warranty, to the extent the law allows; see the licence. Every
third-party library, font and asset, with its source and licence, is
listed in [`docs/third-party-resources.md`](docs/third-party-resources.md).
The bundled fonts, Stufe Serif (from Adobe's Source Serif 4) and Stufe Sans (from Source Sans 3), are under the SIL Open Font
License 1.1 ([`assets/fonts/`](assets/fonts/)) and appear in the app
under About → Licences. The Stufe voices were rendered with Qwen3-TTS (Apache-2.0),
credited there as well; see
[`docs/TTS_DECISION.md`](docs/TTS_DECISION.md#licences-and-attribution).
