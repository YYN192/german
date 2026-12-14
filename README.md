# Stufe

**One step ahead of forgetting.**

*die Stufe*: step, level.

[![Latest release](https://img.shields.io/github/v/release/YYN192/german)](https://github.com/YYN192/german/releases/latest)
[![CI](https://github.com/YYN192/german/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/YYN192/german/actions/workflows/ci.yml)
[![Licence: GPL-3.0](https://img.shields.io/badge/licence-GPL--3.0-blue.svg)](LICENSE)

> **За журито на НОИТ (рег. № 221):** започнете от
> [`docs/noit/jury-guide.md`](docs/noit/jury-guide.md). Другите читатели:
> [`docs/README.md`](docs/README.md) показва кой документ за какво е.

Stufe is an offline German course for Android, taught through English. It
combines spaced repetition (FSRS) with 29 short, targeted exercise types.
They take you from recognising a word to typing it, conjugating it and
using it in a sentence. It covers **Unit 1**: the alphabet, letter sounds,
der/die/das with plurals, personal pronouns, du/Sie, the present tense,
the accusative (den, einen) and the Perfekt (habe gemacht, bin gekommen).

There is no account, no ads and no analytics, and the only gamification
is a forgiving streak and XP for first attempts.

<p align="center">
  <img src="docs/screenshots/today.png" width="19%" alt="Today: the date, the streak and XP, today's plan, one Begin button and the course step">
  <img src="docs/screenshots/learn.png" width="19%" alt="Learn: the Unit 1 topics as numbered steps, the next one marked Next">
  <img src="docs/screenshots/session.png" width="19%" alt="A session: a listening question with key-like answer buttons and the XP counter">
  <img src="docs/screenshots/library.png" width="19%" alt="Library: every word with its article badge">
  <img src="docs/screenshots/progress.png" width="19%" alt="Progress: streak, best streak, XP and mastered cards, then reviews per day and true retention">
</p>

## Download

Get the APK from the
[latest release](https://github.com/YYN192/german/releases/latest). It
needs Android 7.0 or newer on a 64-bit ARM phone.
[Installing and uninstalling](docs/installation.md) has the steps, and the
[user guide](docs/user-guide.md) explains the app. Updating keeps your
progress; uninstalling deletes it, so export a backup first.

Website: <https://stufe-app.vercel.app>. Questions and problems:
[`SUPPORT.md`](SUPPORT.md).

## What it does

| Screen | What you get |
|---|---|
| **Today** | A dated notebook page: one sentence says what today holds, one button starts it, and the plan is crossed off as you go. **Just 5 minutes** is always there, also as a launcher shortcut. Below: this week against the days you chose, your step in the course, and the words that keep slipping. After a break, a paced catch-up plan replaces the backlog. |
| **Learn** | The Unit 1 topics in course order, with mastery rings. Each topic has a short guide: 1–2 "try first" questions, then the rule, then practice for that topic alone. |
| **Session** | Exercises chosen per card and per stage. Feedback shows the correct form, a letter-by-letter diff, the rule, audio and your memory hook. "I knew it" can override a harsh verdict. |
| **Library** | Every entry, searchable in German or English (*ae* finds *ä*), with filters. Tables (alphabet, sounds, verbs, pronouns) and the **Sound lab** for minimal pairs and spelling. |
| **Word page** | Article badge, plural, example, rule, audio, your memory hook, and every card's schedule. A card can be paused. |
| **Progress** | Reviews per day, **true retention**, a 14-day forecast, mastery per topic, slowest items and leeches. |
| **My cards** | Your own nouns, with the same badges and exercises as the course. |
| **Settings** | Daily new items, days a week, retention target, theme, gender colours, voice, a daily reminder, and **backup/restore** as a JSON file. |

Stufe speaks with the phone's own German voice, or with the optional
**Stufe voices** recorded into the app
([how they were made](docs/TTS_DECISION.md)). Without a German voice,
listening exercises step aside and a banner says how to install one.

## How learning works

The design follows the research in [`docs/RESEARCH.md`](docs/RESEARCH.md);
the interface follows [`docs/research/`](docs/research/README.md).

- **Retrieval, not re-reading.** Every exercise asks for an answer before
  it shows anything, and every answer gets corrective feedback.
- **Spaced repetition with FSRS.** Each item is split into facets
  (meaning, gender, plural, verb forms and so on). Each facet is a card
  with its own schedule. The retention target is 0.90 by default.
- **A ladder per card.** An intro card, then multiple choice, then typed
  production. Multiple choice is never the end point.
- **Gender with colour, shape and text,** so colour is never the only cue:
  der is a blue rounded square, die a red circle, das a green pointed chip,
  and plural-only words a neutral "die (pl.)" pill.
- **Rules plus transfer.** Gender and verb rules are practised on unseen
  words, with exception traps.
- **Speaking never touches the schedule.** Speech recognisers are too
  noisy to grade with.
- **Leeches get help, not punishment.** A card forgotten 4 times offers a
  memory hook or a pause.
- **Light, honest gamification.** A streak that forgives one rest day a
  week, and XP for graded first attempts. No hearts, leagues, gems, flames
  or answer timers.

## The 29 exercise types

Three of them have a second variant (E05b, E08b, E10b).

- **Meaning and recall:** E01 flashcard, E02 multiple choice, E03 typed
  production, E07 cloze in context, E27 translate the sentence.
- **Nouns:** E04 article sprint, E05 plural forge, E05b number check,
  E06 gender-rule detective, E22 capitalisation fix, E23 nominalise,
  E24 animal families, E25 country chunks.
- **Sounds and spelling:** E08 dictation, E08b spelling dictation,
  E09 letter names, E10 sound-rule quiz, E10b long or short, E11 minimal
  pairs, E12 say it (speech, practice only).
- **Verbs and sentences:** E13 conjugation grid, E14 quick conjugate,
  E15 verb group sort, E16 spot the error, E17 pronoun swap, E18 who could
  it be, E19 du or Sie, E26 sentence builder, E28 accusative, E29 Perfekt.
- **Sequences:** E20 sequences and time, E21 compass.

The catalogue lives in
[`exercise_type.dart`](lib/features/practice/domain/entities/exercise_type.dart).

## Course content

**Unit 1: First Steps**, in 16 JSON files under
[`assets/content/lesson01/`](assets/content/lesson01/): the alphabet and
sound rules; nouns with gender and plural; days, months, directions,
weather and countries; personal pronouns; du and Sie; the present tense,
including vowel-changing verbs and *sein*, *haben*, *wissen*; the
accusative; and the Perfekt. The accusative and Perfekt sentences were
written for Stufe.

The content was built from Bulgarian course handouts, with the errors in
them corrected. Every correction is listed in
[`docs/DECISIONS.md`](docs/DECISIONS.md#source-corrections-90).

Course words and sentences are JSON, not Dart (apart from grammar forms
and a few fixed samples, see DECISIONS), so a new lesson needs no Dart for
the existing exercise types. See
[`docs/CONTENT_GUIDE.md`](docs/CONTENT_GUIDE.md), then run
`flutter test test/content` and `tool/tts/render.sh`.

## Getting started

You need Flutter **3.50.3** (stable, Dart 3.14) and the Android SDK with
an emulator or a phone. The app targets API 36.

```bash
git clone https://github.com/YYN192/german.git
cd german
flutter pub get
flutter run                 # on an emulator or a connected phone
dart format lib test integration_test test_driver tool
flutter analyze --fatal-infos                             # must report 0 issues
flutter test
dart run build_runner build --delete-conflicting-outputs  # after changing lib/db/
```

> **Never run integration tests or `flutter drive` against a phone with
> real progress:** Flutter's tooling uninstalls the app when the run ends.

More: [testing and latest results](docs/testing.md),
[performance measurements](docs/PERF_LOG.md)
([report with graphs](https://claude.ai/artifact/Vt37YvytxPh43y5ZTrbHFa)),
[release builds and signing](docs/HANDOFF.md#signing).

## Architecture

Flutter with BLoC and Clean Architecture, organised by feature: `domain/`
(no Flutter, no drift), `data/` and `presentation/`. Storage is `drift`
(SQLite on a background isolate), scheduling is `fsrs` behind an interface,
and speech uses `flutter_tts`, `just_audio` and `speech_to_text`. CI runs
format, analyze, tests, release APK checks and secret and dependency scans.
[`docs/architecture.md`](docs/architecture.md) has the diagram, the module
table and how a session flows.

## Privacy and permissions

Stufe sends nothing: there is no backend, account, analytics or crash
reporting, and the release build does not request `INTERNET`. One thing
can leave the phone: "Say it" uses the phone's own speech recogniser,
which Stufe asks to work offline first and retries online if that attempt
fails, even on silence. Some phones may go online on the first try.
Optional accounts are [planned](#roadmap); only learners who sign in would
have their progress copied to a server in the EU
([design](docs/CLOUD_DECISION.md#accounts-and-privacy)).

| Permission | Why |
|---|---|
| `RECORD_AUDIO` | "Say it" and speaking steps. Asked on first use; refusing turns the speaking steps off and changes nothing else. |
| `POST_NOTIFICATIONS` | The optional daily reminder (Android 13+). Asked only when you turn it on. |
| `RECEIVE_BOOT_COMPLETED` | Keeps the reminder after a restart. |
| `VIBRATE` | Reminder notification. |

Backups are plain JSON files that you export and import yourself.

## AI development system

Stufe is developed with a documented agent workspace, mainly Claude Code,
with Linear and GitHub for organisation. The agents are development tools
and are not included in the app. Gemini in Google Antigravity did the
branch integration of 2026-12-02 (merge commits `dde6a24` and `58503c8`).
See
[`docs/AI_SYSTEM.md`](docs/AI_SYSTEM.md) and the
[AI declaration](docs/noit/ai-declaration.md).

## Contributing

Questions, bug reports and German mistakes are welcome:
[open an issue](https://github.com/YYN192/german/issues/new/choose).
Stufe is a competition entry, so code from outside the team is normally
not merged during НОИТ: ask first.
[`CONTRIBUTING.md`](CONTRIBUTING.md) explains issues, branches, CI and
releases, and [`docs/README.md`](docs/README.md) maps every document.
[`CHANGELOG.md`](CHANGELOG.md) lists what changed in each release. Everyone follows the [code of conduct](CODE_OF_CONDUCT.md).
Report security problems as [`SECURITY.md`](SECURITY.md) says.

## Roadmap

The order of work to 1 March 2027 ([`docs/VISION.md`](docs/VISION.md)):
onboarding, then optional accounts and sync, a content system before a
full curriculum, a native iOS app, one ladder home screen in place of
Today and Learn, and an AI tutor (Stufe Plus, the one paid feature;
everything else stays free). The goal is two tracks to A2: Cambridge IGCSE
German, and the first stage on the road to TestDaF. Dates are in
[`docs/WORKPLAN.md`](docs/WORKPLAN.md).

**Authors:** Yavor Nikolov (maintainer) and Viktor Devanathan (co-author
since 2026-10-25; interface and visual design). Stufe is a НОИТ 2026/27
project („Софтуерни приложения“, VIII–X).

## Licences

Stufe is free software under the GNU General Public License, version 3
([`LICENSE`](LICENSE)), as the НОИТ regulation requires.
Copyright © 2026 Yavor Nikolov and Viktor Devanathan. Stufe comes with no
warranty, to the extent the law allows; see the licence. Every
third-party library, font and asset, with its source and licence, is
listed in [`docs/third-party-resources.md`](docs/third-party-resources.md).
The bundled fonts, Stufe Serif (from Adobe's Source Serif 4) and Stufe
Sans (from Source Sans 3), are under the SIL Open Font License 1.1
([`assets/fonts/`](assets/fonts/)) and appear in the app under About →
Licences. The Stufe voices were rendered with Qwen3-TTS (Apache-2.0),
credited there as well; see
[`docs/TTS_DECISION.md`](docs/TTS_DECISION.md#licences-and-attribution).
