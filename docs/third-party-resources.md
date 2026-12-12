# Third-party resources

Every resource in Stufe that its authors did not create from scratch:
code libraries, fonts, images, audio, text and AI-generated material,
with its source and licence. Stufe itself is licensed under the GNU
General Public License, version 3 ([`../LICENSE`](../LICENSE)), as the
НОИТ regulation requires (IV.1). Each entry below says whether its
licence allows redistribution inside a GPL-3.0 project.

Checked on 2026-12-02 against `pubspec.lock` on branch `ui/overhaul`
(175 packages: 167 from pub.dev, 8 from the Flutter SDK). Rechecked
2026-12-07 on `docs/noit-documentation` (`9ea663c`): `pubspec.lock` has
not changed since 2026-12-02, so the list below still holds. The fonts section was updated on
2026-12-09 (Source Serif 4 and Stufe Sans replace Noto Sans and Fraunces).
Licences were
read from each package's own `LICENSE` file in the local pub cache
(`~/.pub-cache/hosted/pub.dev/<name>-<version>/`), not from pub.dev
summaries. GPL compatibility follows the Free Software Foundation's list,
https://www.gnu.org/licenses/license-list.en.html (read 2026-12-02).

## Summary

- **No dependency or asset was found whose licence forbids GPL-3.0
  redistribution.** Every licence below is listed by the FSF as
  compatible with GPL-3.0, or is a public-domain dedication.
- **Open problems** (each must be resolved before the upload; see the
  end of this file): the source and permission for the course handouts
  the German content was built from, and the legal status of
  AI-generated audio.

## Fonts (bundled, shipped in the app)

| Font | Files | Source | Licence | GPL-3.0 |
|---|---|---|---|---|
| Stufe Serif, from Source Serif 4 by Adobe (Text: Regular, Italic, SemiBold; Display: Medium, SemiBold), instances at optical size 18 and 60, subset | `assets/fonts/StufeSerif*.ttf`, `site/fonts/` | https://github.com/google/fonts (`ofl/sourceserif4`); upstream https://github.com/adobe-fonts/source-serif; font version 4.004 | SIL OFL 1.1, `assets/fonts/OFL-SourceSerif4.txt` | Compatible (FSF: OFL 1.1). The name table of the original reserves "Source" (Adobe's licence; Google's `OFL.txt` copy omits the line), so the modified instances are renamed "Stufe Serif" |
| Stufe Sans (Regular, Italic, SemiBold), from Source Sans 3 by Adobe, subset | `assets/fonts/StufeSans-*.ttf`, `site/fonts/` | https://github.com/google/fonts (`ofl/sourcesans3`); upstream https://github.com/adobe-fonts/source-sans; font version 3.052 | SIL OFL 1.1, `assets/fonts/OFL-SourceSans3.txt` (starts with "Based on Source Sans 3 by Adobe") | Compatible. The licence reserves the name "Source", so the modified instances are renamed "Stufe Sans" |

Noto Sans and Fraunces were removed on 2026-12-09 (PR #71).

Both licences are shown in the app under Settings → About → Licences
(`registerFontLicenses()` in `lib/app/bootstrap.dart`). The font build
commands are recorded in `docs/DECISIONS.md` → Typography v2.

## Images and icons

| Resource | Files | Source | Licence |
|---|---|---|---|
| App icon (three steps in the gender colours) | `assets/icon/icon.png`, `assets/icon/icon_foreground.png`, `android/app/src/main/res/*/ic_launcher*.png` | Drawn by Stufe's own script `tool/make_icon.py` (Pillow), then sized by `flutter_launcher_icons` | Own work, GPL-3.0 |
| Screenshots | `docs/screenshots/*.png`, `site/img/*.webp`, `site/og.png` | Taken from the app itself | Own work, GPL-3.0; the course text they show is under "Course content". The permission for that text is not yet signed, including for the images published on the promo site |
| Android phone mockup on the promo site | `site/android-phone.js` | Magic UI, https://magicui.design/r/android.json, ported from React | MIT |
| Material icons used in the UI | from the Flutter SDK (`uses-material-design: true`) | Google, Material Symbols / Icons | Apache-2.0 (Flutter SDK NOTICES); compatible |
| iOS and macOS app icons | `ios/Runner/Assets.xcassets/`, `macos/Runner/Assets.xcassets/` | Flutter's project template (not shipped yet: Stufe ships on Android only; a native iOS app is planned, `docs/VISION.md`) | Flutter SDK, BSD-3-Clause; compatible |

No photo, illustration or clip-art from another author is in the app.
`assets/images/` does not exist; the local image generator described in
`.claude/skills/stufe-assets/` has not produced any shipped art.

## Audio

| Resource | Files | Source | Licence |
|---|---|---|---|
| "Stufe voices": audio for 1,640 German words and phrases, 1,712 Ogg Opus files in two voices (1,640 Jonas, 72 Lena; `manifest.json`), optional in the app | `assets/audio/de-m1/`, `assets/audio/de-f1/`, `assets/audio/manifest.json` | Generated on the maintainer's Mac with Qwen3-TTS (`Qwen/Qwen3-TTS-12Hz-1.7B-VoiceDesign` and `-Base`, package `qwen-tts` 0.1.1) by `tool/tts/render.sh`; checked with Whisper large-v3 (MLX) | The model is Apache-2.0 (Qwen team, Alibaba Cloud); it is not redistributed. The clips are AI-generated; see "Open problems". Credited in the app under About → Licences |
| Reference voices for the clips | `tool/tts/voices/de-m1.wav`, `de-f1.wav` | Generated with Qwen3-TTS VoiceDesign from text descriptions in `tool/tts/voices.json`; synthetic voices that imitate no real person | As above |
| Answer sounds | `assets/sounds/*.wav` | Synthesised from sine tones by Stufe's own script `tool/make_ui_sounds.py` (standard library only) | Own work, GPL-3.0 (committed in `c810dbb`) |
| Phone voice and speech recognition | – | The phone's own text-to-speech engine and speech recogniser, called through `flutter_tts` and `speech_to_text` | Not distributed with Stufe |

### Research audio (in `tool/tts_research/`, not in the app)

`tool/tts_research/listen.html` embeds 272 short clips used for the
blind listening test on 2026-10-02 (`docs/TTS_RESEARCH.md`). Sources,
from `tool/tts_research/notes.md` and `refs/SOURCES.txt`:

| Clips (code in `listen_codes.json`) | Source | Licence |
|---|---|---|
| `human-commons` (V03) | Wikimedia Commons, "File:De-<letter> Buchstabe.ogg" by user Jeuwre | CC BY-SA 4.0: attribution given here and in `notes.md`. One-way compatible with GPL-3.0 (Creative Commons, 2015) |
| `piper-kerstin-low` (V02), `piper-thorsten-high` (V05) | Piper TTS voices trained on the Kerstin and Thorsten-Voice datasets | Datasets CC0 (`docs/TTS_RESEARCH.md` → Costs, licences and terms) |
| `chatterbox-v3-*` (V01, V07) | Chatterbox Multilingual V3 (Resemble AI), cloned from CC0 reference clips in `tool/tts_research/refs/` | Model MIT; reference clips CC0 |
| `qwen3-vd-*` (V04, V06, V08) | Qwen3-TTS VoiceDesign | Model Apache-2.0 |

The audio files used by the research scripts and the models themselves
are not in the repository (`tool/tts_research/README.md`).

## Course content (German, English, rules)

`assets/content/` (course version 1.4.0): 638 items in 16 JSON files.

- **Source:** the curriculum in `docs/BRIEF.md` §9, which is an English
  translation, with corrections, of the course handouts Yavor received in
  his German course: five PDF handouts and a 218-slide Canva deck
  (file names in `docs/BRIEF.md` §9). Every correction is listed in
  `docs/DECISIONS.md` → Source corrections.
- **Licence of the handouts: unknown.** Their author and whether Stufe
  may use and redistribute content derived from them are not recorded
  anywhere in the repository. They were written by Yavor's German
  teacher; a permission form for the teacher to sign was
  drafted on 2026-12-07 and is kept offline until it is signed. See "Open problems".
- Sentences added for the accusative and the Perfekt were written for
  Stufe (README → Course content; `docs/DECISIONS.md`). Words added
  beyond the course are marked `"added": true` in the JSON.
- Grammar facts and vocabulary themselves (articles, plurals,
  conjugations) are not protected by copyright; the selection,
  order and wording of the handouts may be.

## Text in the documentation

- `docs/research/`, `docs/HOOKED_ANALYSIS.md`,
  `docs/DESIGNING_INTERFACES_ANALYSIS.md`, `docs/RESEARCH.md`,
  `docs/TODAY_RESEARCH.md`, `docs/TTS_RESEARCH.md`, and the three
  *Tapworthy* files in `docs/research/` (S14, added 2026-12-02): summaries of books,
  papers and web pages in the project's own words, each with its
  source. `docs/research/README.md` states that no source text, figure
  or screenshot was copied and that the PDFs are not in the repository.
  A search on 2026-12-02 found no block quotations and no quoted
  passage longer than 200 characters in these files; short quotations
  with attribution are allowed for analysis.
- The НОИТ regulation is kept as text in
  `.claude/skills/noit-grader/references/regulation-2026-27.txt`. It is
  an official document of the olympiad, kept for reference.

## AI-generated material

Code, documentation, research summaries and the audio clips were made
with AI tools. What was made with which tool, and how it was checked,
is declared in [`noit/ai-declaration.md`](noit/ai-declaration.md)
(Приложение 5). The tools' terms allow the use; see "Open problems" for
the copyright question.

## Flutter SDK and engine (shipped in every Flutter app)

Flutter (`flutter`, `sky_engine` and the other 6 SDK packages in
`pubspec.lock`) is BSD-3-Clause. The engine bundles many third-party
libraries; their licences are collected by Flutter into the app's
`NOTICES` file, shown under About → Licences. The NOTICES of the release
build of 2026-12-01 (1,672 entries) were scanned on 2026-12-02. The
licence families found: Unicode, Apache-2.0, BSD, MIT, IJG (libjpeg),
zlib, Khronos (MIT-style), ISC, public domain, libpng, MPL-2.0 (`dbus`)
and the FreeType Project License (`freetype2`). The FSF lists all of
them as GPL-3.0 compatible; the FreeType licence is compatible with
GPL-3.0 but not GPL-2.0.

## Android libraries (inside the release APK)

Found in the release APK built on 2026-12-01
(`build/app/outputs/flutter-apk/app-release.apk`, `META-INF/*.version`
and class names in `classes.dex`):

| Library | Licence | Source of the licence |
|---|---|---|
| AndroidX (activity, core, fragment, lifecycle, media, window and others) | Apache-2.0 | `META-INF/androidx/**/LICENSE.txt` inside the APK |
| AndroidX Media3 / ExoPlayer (through `just_audio`) | Apache-2.0 | `media3-exoplayer-1.4.1.pom` on Google Maven |
| Kotlin standard library, kotlinx.coroutines | Apache-2.0 | `kotlin-stdlib-2.2.20.pom`, `kotlinx-coroutines-core-jvm-1.9.0.pom` on Maven Central (exact versions in the APK not confirmed; the licence is the same across versions) |
| SQLite (`libsqlite3.so`, built by the `sqlite3` package's build hook from sqlite.org sources) | Public domain | `sqlite3-3.5.2/lib/src/hook/assets.dart` |
| `desugar_jdk_libs` 2.1.5 (Java library desugaring, `android/app/build.gradle.kts`) | GPL-2.0 with the Classpath Exception | `desugar_jdk_libs-2.1.5.pom` on Google Maven. The exception allows linking it with independent code under any licence, so a GPL-3.0 app may include it; the library itself stays under its own licence |

## Development tools (used to build Stufe, not distributed)

Flutter SDK and Dart (BSD-3-Clause), Android SDK and Android Studio
(Apache-2.0 / Android SDK licence), Gradle (Apache-2.0), Python 3 and
Pillow (for `tool/make_icon.py`), gitleaks (MIT), OSV-Scanner
(Apache-2.0), GitHub Actions, and the AI tools in the AI declaration.
These licences do not reach the distributed app.

## Dart packages

Every package in `pubspec.lock`, with the licence read from its
`LICENSE` file. "app" means a direct dependency of the app, "dev only" a
development dependency, "transitive" a dependency of another package
(some of these are used only by development tools). Two entries,
`sqlite3_flutter_libs` 0.6.0+eol and `sqlcipher_flutter_libs` 0.7.0+eol,
are empty placeholder releases ("Not used anymore") pulled in by
`drift_flutter`; they contain no native code.

| Package | Version | Use | Licence (from its LICENSE file) | Copyright line |
|---|---|---|---|---|
| [`animations`](https://pub.dev/packages/animations) | 3.0.0 | app | BSD-3-Clause | Copyright 2013 The Flutter Authors |
| [`bloc`](https://pub.dev/packages/bloc) | 9.2.1 | app | MIT | Copyright (c) 2026 Felix Angelov |
| [`bloc_concurrency`](https://pub.dev/packages/bloc_concurrency) | 0.3.0 | app | MIT | Copyright (c) 2024 Felix Angelov |
| [`collection`](https://pub.dev/packages/collection) | 1.19.1 | app | BSD-3-Clause | Copyright 2015, the Dart project authors. |
| [`drift`](https://pub.dev/packages/drift) | 2.35.0 | app | MIT | Copyright (c) 2021 Simon Binder |
| [`drift_flutter`](https://pub.dev/packages/drift_flutter) | 0.3.1 | app | MIT | Copyright (c) 2024 Simon Binder |
| [`equatable`](https://pub.dev/packages/equatable) | 2.1.0 | app | MIT | Copyright (c) 2026 Felix Angelov |
| [`file_picker`](https://pub.dev/packages/file_picker) | 13.1.0 | app | MIT | Copyright (c) 2018 Miguel Ruivo |
| [`fl_chart`](https://pub.dev/packages/fl_chart) | 1.2.0 | app | MIT | Copyright (c) 2022 Flutter 4 Fun |
| [`flutter_animate`](https://pub.dev/packages/flutter_animate) | 4.5.2 | app | BSD-3-Clause | Copyright (c) 2022, Grant Skinner |
| [`flutter_bloc`](https://pub.dev/packages/flutter_bloc) | 9.1.1 | app | MIT | Copyright (c) 2025 Felix Angelov |
| [`flutter_local_notifications`](https://pub.dev/packages/flutter_local_notifications) | 22.3.1 | app | BSD-3-Clause | Copyright 2018 Michael Bui. All rights reserved. |
| [`flutter_tts`](https://pub.dev/packages/flutter_tts) | 4.2.5 | app | MIT | Copyright (c) 2018 Daniel Lutton |
| [`fsrs`](https://pub.dev/packages/fsrs) | 2.0.1 | app | MIT | Copyright (c) 2022 Open Spaced Repetition |
| [`get_it`](https://pub.dev/packages/get_it) | 9.3.0 | app | MIT | Copyright (c) 2018 Thomas Burkhart |
| [`go_router`](https://pub.dev/packages/go_router) | 18.0.2 | app | BSD-3-Clause | Copyright 2013 The Flutter Authors |
| [`intl`](https://pub.dev/packages/intl) | 0.20.3 | app | BSD-3-Clause | Copyright 2013, the Dart project authors. |
| [`just_audio`](https://pub.dev/packages/just_audio) | 0.10.6 | app | MIT; bundles ExoPlayer under Apache-2.0 | Copyright (c) 2019-2020 Ryan Heise and the project contributors. |
| [`path`](https://pub.dev/packages/path) | 1.9.1 | app | BSD-3-Clause | Copyright 2014, the Dart project authors. |
| [`path_provider`](https://pub.dev/packages/path_provider) | 2.1.6 | app | BSD-3-Clause | Copyright 2013 The Flutter Authors |
| [`quick_actions`](https://pub.dev/packages/quick_actions) | 1.1.1 | app | BSD-3-Clause | Copyright 2013 The Flutter Authors |
| [`share_plus`](https://pub.dev/packages/share_plus) | 13.3.1 | app | BSD-3-Clause | Copyright 2017, the Flutter project authors. All rights reserved. |
| [`speech_to_text`](https://pub.dev/packages/speech_to_text) | 7.5.0 | app | BSD-3-Clause | Copyright (c) 2019, Corner Software Development Corp. |
| [`timezone`](https://pub.dev/packages/timezone) | 0.11.2 | app | BSD-2-Clause | Copyright (c) 2014, timezone project authors. |
| [`uuid`](https://pub.dev/packages/uuid) | 4.6.0 | app | MIT | Copyright (c) 2021 Yulian Kuncheff |
| [`bloc_test`](https://pub.dev/packages/bloc_test) | 10.0.0 | dev only | MIT | Copyright (c) 2024 Felix Angelov |
| [`build_runner`](https://pub.dev/packages/build_runner) | 2.16.1 | dev only | BSD-3-Clause | Copyright 2016, the Dart project authors. |
| [`drift_dev`](https://pub.dev/packages/drift_dev) | 2.35.0 | dev only | MIT | Copyright (c) 2021 Simon Binder |
| [`flutter_launcher_icons`](https://pub.dev/packages/flutter_launcher_icons) | 0.14.4 | dev only | MIT | Copyright (c) 2019 Mark O'Sullivan |
| [`flutter_lints`](https://pub.dev/packages/flutter_lints) | 6.0.0 | dev only | BSD-3-Clause | Copyright 2013 The Flutter Authors. All rights reserved. |
| [`mocktail`](https://pub.dev/packages/mocktail) | 1.0.5 | dev only | MIT | Copyright (c) 2026 Felix Angelov |
| [`_fe_analyzer_shared`](https://pub.dev/packages/_fe_analyzer_shared) | 103.0.0 | transitive | BSD-3-Clause | Copyright 2019, the Dart project authors. |
| [`analyzer`](https://pub.dev/packages/analyzer) | 13.3.0 | transitive | BSD-3-Clause | Copyright 2013, the Dart project authors. |
| [`android_file_picker`](https://pub.dev/packages/android_file_picker) | 2.0.0 | transitive | MIT | Copyright (c) 2018 Miguel Ruivo |
| [`archive`](https://pub.dev/packages/archive) | 4.3.0 | transitive | MIT, with BSD-2-Clause and zlib parts | Copyright (c) 2013-2021 Brendan Duncan. |
| [`args`](https://pub.dev/packages/args) | 2.7.0 | transitive | BSD-3-Clause | Copyright 2013, the Dart project authors. |
| [`async`](https://pub.dev/packages/async) | 2.13.1 | transitive | BSD-3-Clause | Copyright 2015, the Dart project authors. |
| [`audio_session`](https://pub.dev/packages/audio_session) | 0.2.4 | transitive | MIT | Copyright (c) 2020 Ryan Heise and the project contributors. |
| [`boolean_selector`](https://pub.dev/packages/boolean_selector) | 2.1.2 | transitive | BSD-3-Clause | Copyright 2016, the Dart project authors. |
| [`build`](https://pub.dev/packages/build) | 4.0.11 | transitive | BSD-3-Clause | Copyright 2016, the Dart project authors. |
| [`build_config`](https://pub.dev/packages/build_config) | 1.3.3 | transitive | BSD-3-Clause | Copyright 2017, the Dart project authors. |
| [`build_daemon`](https://pub.dev/packages/build_daemon) | 4.1.6 | transitive | BSD-3-Clause | Copyright 2019, the Dart project authors. |
| [`built_collection`](https://pub.dev/packages/built_collection) | 5.1.2 | transitive | BSD-3-Clause | Copyright 2015, Google Inc. All rights reserved. |
| [`built_value`](https://pub.dev/packages/built_value) | 8.13.0 | transitive | BSD-3-Clause | Copyright 2015, Google Inc. All rights reserved. |
| [`characters`](https://pub.dev/packages/characters) | 1.4.1 | transitive | BSD-3-Clause | Copyright 2019, the Dart project authors. |
| [`charcode`](https://pub.dev/packages/charcode) | 1.4.0 | transitive | BSD-3-Clause | Copyright 2014, the Dart project authors. All rights reserved. |
| [`checked_yaml`](https://pub.dev/packages/checked_yaml) | 2.0.4 | transitive | BSD-3-Clause | Copyright 2019, the Dart project authors. All rights reserved. |
| [`cli_config`](https://pub.dev/packages/cli_config) | 0.2.0 | transitive | BSD-3-Clause | Copyright 2023, the Dart project authors. |
| [`cli_util`](https://pub.dev/packages/cli_util) | 0.4.2 | transitive | BSD-3-Clause | Copyright 2015, the Dart project authors. |
| [`clock`](https://pub.dev/packages/clock) | 1.1.3 | transitive | Apache-2.0 | – |
| [`code_assets`](https://pub.dev/packages/code_assets) | 1.2.1 | transitive | BSD-3-Clause | Copyright 2025, the Dart project authors. |
| [`convert`](https://pub.dev/packages/convert) | 3.1.2 | transitive | BSD-3-Clause | Copyright 2015, the Dart project authors. |
| [`coverage`](https://pub.dev/packages/coverage) | 1.15.1 | transitive | BSD-3-Clause | Copyright 2014, the Dart project authors. |
| [`cross_file`](https://pub.dev/packages/cross_file) | 0.3.5+5 | transitive | BSD-3-Clause | Copyright 2013 The Flutter Authors |
| [`crypto`](https://pub.dev/packages/crypto) | 3.0.7 | transitive | BSD-3-Clause | Copyright 2015, the Dart project authors. |
| [`cupertino_ui`](https://pub.dev/packages/cupertino_ui) | 1.1.1 | transitive | BSD-3-Clause | Copyright 2013 The Flutter Authors |
| [`dart_style`](https://pub.dev/packages/dart_style) | 3.1.13 | transitive | BSD-3-Clause | Copyright 2014, the Dart project authors. |
| [`dbus`](https://pub.dev/packages/dbus) | 0.7.15 | transitive | MPL-2.0 (no "Incompatible With Secondary Licenses" notice) | – |
| [`diff_match_patch`](https://pub.dev/packages/diff_match_patch) | 0.4.1 | transitive | Apache-2.0 | – |
| [`fake_async`](https://pub.dev/packages/fake_async) | 1.3.3 | transitive | Apache-2.0 | – |
| [`ffi`](https://pub.dev/packages/ffi) | 2.2.0 | transitive | BSD-3-Clause | Copyright 2019, the Dart project authors. |
| [`ffi_leak_tracker`](https://pub.dev/packages/ffi_leak_tracker) | 0.1.2 | transitive | BSD-3-Clause | Copyright (c) 2026, Halil Durmus |
| [`file`](https://pub.dev/packages/file) | 7.0.1 | transitive | BSD-3-Clause | Copyright 2017, the Dart project authors. All rights reserved. |
| [`file_picker_darwin`](https://pub.dev/packages/file_picker_darwin) | 2.1.2 | transitive | MIT | Copyright (c) 2018 Miguel Ruivo |
| [`file_picker_linux`](https://pub.dev/packages/file_picker_linux) | 2.0.0 | transitive | MIT | Copyright (c) 2018 Miguel Ruivo |
| [`file_picker_platform_interface`](https://pub.dev/packages/file_picker_platform_interface) | 4.0.0 | transitive | MIT | Copyright (c) 2018 Miguel Ruivo |
| [`file_picker_web`](https://pub.dev/packages/file_picker_web) | 4.0.0 | transitive | MIT | Copyright (c) 2018 Miguel Ruivo |
| [`fixnum`](https://pub.dev/packages/fixnum) | 1.1.1 | transitive | BSD-3-Clause | Copyright 2014, the Dart project authors. |
| [`flutter_local_notifications_linux`](https://pub.dev/packages/flutter_local_notifications_linux) | 8.0.1 | transitive | BSD-3-Clause | Copyright 2018 Michael Bui. All rights reserved. |
| [`flutter_local_notifications_platform_interface`](https://pub.dev/packages/flutter_local_notifications_platform_interface) | 12.2.0 | transitive | BSD-3-Clause | Copyright 2020 Michael Bui. All rights reserved. |
| [`flutter_local_notifications_web`](https://pub.dev/packages/flutter_local_notifications_web) | 1.0.0 | transitive | BSD-3-Clause | Copyright 2020 Michael Bui. All rights reserved. |
| [`flutter_local_notifications_windows`](https://pub.dev/packages/flutter_local_notifications_windows) | 3.1.1 | transitive | BSD-3-Clause | Copyright 2024 Michael Bui. All rights reserved. |
| [`flutter_shaders`](https://pub.dev/packages/flutter_shaders) | 0.1.5 | transitive | BSD-3-Clause | Copyright 2013 The Flutter Authors |
| [`frontend_server_client`](https://pub.dev/packages/frontend_server_client) | 4.0.0 | transitive | BSD-3-Clause | Copyright 2020, the Dart project authors. |
| [`glob`](https://pub.dev/packages/glob) | 2.2.0 | transitive | BSD-3-Clause | Copyright 2014, the Dart project authors. |
| [`graphs`](https://pub.dev/packages/graphs) | 2.3.2 | transitive | BSD-3-Clause | Copyright 2017, the Dart project authors. |
| [`hooks`](https://pub.dev/packages/hooks) | 2.0.2 | transitive | BSD-3-Clause | Copyright 2025, the Dart project authors. |
| [`http`](https://pub.dev/packages/http) | 1.6.0 | transitive | BSD-3-Clause | Copyright 2014, the Dart project authors. |
| [`http_multi_server`](https://pub.dev/packages/http_multi_server) | 3.2.2 | transitive | BSD-3-Clause | Copyright 2014, the Dart project authors. |
| [`http_parser`](https://pub.dev/packages/http_parser) | 4.1.2 | transitive | BSD-3-Clause | Copyright 2014, the Dart project authors. |
| [`image`](https://pub.dev/packages/image) | 4.10.1 | transitive | Several (Apache-2.0, MIT, BSD-3-Clause) in one LICENSE file | Copyright (c) 2013-2022 Brendan Duncan. |
| [`io`](https://pub.dev/packages/io) | 1.1.0 | transitive | BSD-3-Clause | Copyright 2017, the Dart project authors. |
| [`jni`](https://pub.dev/packages/jni) | 1.0.3 | transitive | BSD-3-Clause | Copyright 2022, the Dart project authors. |
| [`jni_flutter`](https://pub.dev/packages/jni_flutter) | 1.0.3 | transitive | BSD-3-Clause | Copyright 2026, the Dart project authors. |
| [`jni_util`](https://pub.dev/packages/jni_util) | 1.0.0 | transitive | BSD-3-Clause | Copyright 2026, the Dart project authors. |
| [`json_annotation`](https://pub.dev/packages/json_annotation) | 4.12.0 | transitive | BSD-3-Clause | Copyright 2017, the Dart project authors. All rights reserved. |
| [`just_audio_platform_interface`](https://pub.dev/packages/just_audio_platform_interface) | 4.6.0 | transitive | MIT | Copyright (c) 2020 Ryan Heise and the project contributors. |
| [`just_audio_web`](https://pub.dev/packages/just_audio_web) | 0.4.16 | transitive | MIT | Copyright (c) 2020 Ryan Heise and the project contributors. |
| [`leak_tracker`](https://pub.dev/packages/leak_tracker) | 11.0.2 | transitive | BSD-3-Clause | Copyright 2022, the Dart project authors. |
| [`leak_tracker_flutter_testing`](https://pub.dev/packages/leak_tracker_flutter_testing) | 3.0.10 | transitive | BSD-3-Clause | Copyright 2022, the Dart project authors. |
| [`leak_tracker_testing`](https://pub.dev/packages/leak_tracker_testing) | 3.0.2 | transitive | BSD-3-Clause | Copyright 2022, the Dart project authors. |
| [`lints`](https://pub.dev/packages/lints) | 6.1.0 | transitive | BSD-3-Clause | Copyright 2021, the Dart project authors. |
| [`logging`](https://pub.dev/packages/logging) | 1.3.0 | transitive | BSD-3-Clause | Copyright 2013, the Dart project authors. |
| [`matcher`](https://pub.dev/packages/matcher) | 0.12.20 | transitive | BSD-3-Clause | Copyright 2014, the Dart project authors. |
| [`material_color_utilities`](https://pub.dev/packages/material_color_utilities) | 0.13.0 | transitive | Apache-2.0 | – |
| [`material_ui`](https://pub.dev/packages/material_ui) | 1.5.0 | transitive | BSD-3-Clause | Copyright 2013 The Flutter Authors |
| [`meta`](https://pub.dev/packages/meta) | 1.18.3 | transitive | BSD-3-Clause | Copyright 2016, the Dart project authors. |
| [`mime`](https://pub.dev/packages/mime) | 2.1.0 | transitive | BSD-3-Clause | Copyright 2015, the Dart project authors. |
| [`native_toolchain_c`](https://pub.dev/packages/native_toolchain_c) | 0.19.2 | transitive | BSD-3-Clause | Copyright 2023, the Dart project authors. |
| [`nested`](https://pub.dev/packages/nested) | 1.0.0 | transitive | MIT | Copyright (c) 2019 Remi Rousselet |
| [`node_preamble`](https://pub.dev/packages/node_preamble) | 2.0.2 | transitive | MIT and BSD-3-Clause | Copyright (c) 2015 Michael Bullington |
| [`objective_c`](https://pub.dev/packages/objective_c) | 9.5.0 | transitive | BSD-3-Clause | Copyright 2024, the Dart project authors. |
| [`package_config`](https://pub.dev/packages/package_config) | 2.2.0 | transitive | BSD-3-Clause | Copyright 2019, the Dart project authors. |
| [`path_provider_android`](https://pub.dev/packages/path_provider_android) | 2.3.1 | transitive | BSD-3-Clause | Copyright 2013 The Flutter Authors |
| [`path_provider_foundation`](https://pub.dev/packages/path_provider_foundation) | 2.6.0 | transitive | BSD-3-Clause | Copyright 2013 The Flutter Authors |
| [`path_provider_linux`](https://pub.dev/packages/path_provider_linux) | 2.2.2 | transitive | BSD-3-Clause | Copyright 2013 The Flutter Authors |
| [`path_provider_platform_interface`](https://pub.dev/packages/path_provider_platform_interface) | 2.1.3 | transitive | BSD-3-Clause | Copyright 2013 The Flutter Authors |
| [`path_provider_windows`](https://pub.dev/packages/path_provider_windows) | 2.3.0 | transitive | BSD-3-Clause | Copyright 2013 The Flutter Authors. All rights reserved. |
| [`petitparser`](https://pub.dev/packages/petitparser) | 7.0.2 | transitive | MIT | Copyright (c) 2006-2024 Lukas Renggli. |
| [`platform`](https://pub.dev/packages/platform) | 3.2.0 | transitive | BSD-3-Clause | Copyright 2017, the Dart project authors. All rights reserved. |
| [`plugin_platform_interface`](https://pub.dev/packages/plugin_platform_interface) | 2.1.8 | transitive | BSD-3-Clause | Copyright 2013 The Flutter Authors. All rights reserved. |
| [`pool`](https://pub.dev/packages/pool) | 1.5.3 | transitive | BSD-3-Clause | Copyright 2014, the Dart project authors. |
| [`posix`](https://pub.dev/packages/posix) | 6.5.2 | transitive | MIT | Copyright (c) 2020 Brett Sutton |
| [`process`](https://pub.dev/packages/process) | 5.0.6 | transitive | BSD-3-Clause | Copyright 2013, the Dart project authors. |
| [`provider`](https://pub.dev/packages/provider) | 6.1.5+1 | transitive | MIT | Copyright (c) 2019 Remi Rousselet |
| [`pub_semver`](https://pub.dev/packages/pub_semver) | 2.2.1 | transitive | BSD-3-Clause | Copyright 2014, the Dart project authors. |
| [`pubspec_parse`](https://pub.dev/packages/pubspec_parse) | 1.6.0 | transitive | BSD-3-Clause | Copyright 2018, the Dart project authors. |
| [`quick_actions_android`](https://pub.dev/packages/quick_actions_android) | 1.0.33 | transitive | BSD-3-Clause | Copyright 2013 The Flutter Authors |
| [`quick_actions_ios`](https://pub.dev/packages/quick_actions_ios) | 1.2.5 | transitive | BSD-3-Clause | Copyright 2013 The Flutter Authors |
| [`quick_actions_platform_interface`](https://pub.dev/packages/quick_actions_platform_interface) | 1.1.0 | transitive | BSD-3-Clause | Copyright 2013 The Flutter Authors. All rights reserved. |
| [`recase`](https://pub.dev/packages/recase) | 4.1.0 | transitive | BSD-2-Clause | Copyright 2017 Keith Elliott |
| [`record_use`](https://pub.dev/packages/record_use) | 0.6.0 | transitive | BSD-3-Clause | Copyright 2024, the Dart project authors. |
| [`rxdart`](https://pub.dev/packages/rxdart) | 0.28.0 | transitive | Apache-2.0 | – |
| [`share_plus_platform_interface`](https://pub.dev/packages/share_plus_platform_interface) | 7.2.0 | transitive | BSD-3-Clause | Copyright 2017 The Chromium Authors. All rights reserved. |
| [`shelf`](https://pub.dev/packages/shelf) | 1.4.2 | transitive | BSD-3-Clause | Copyright 2014, the Dart project authors. |
| [`shelf_packages_handler`](https://pub.dev/packages/shelf_packages_handler) | 3.0.2 | transitive | BSD-3-Clause | Copyright 2016, the Dart project authors. |
| [`shelf_static`](https://pub.dev/packages/shelf_static) | 1.1.3 | transitive | BSD-3-Clause | Copyright 2015, the Dart project authors. |
| [`shelf_web_socket`](https://pub.dev/packages/shelf_web_socket) | 3.0.0 | transitive | BSD-3-Clause | Copyright 2014, the Dart project authors. |
| [`source_gen`](https://pub.dev/packages/source_gen) | 4.2.4 | transitive | BSD-3-Clause | Copyright 2015, the Dart project authors. |
| [`source_map_stack_trace`](https://pub.dev/packages/source_map_stack_trace) | 2.1.2 | transitive | BSD-3-Clause | Copyright 2015, the Dart project authors. |
| [`source_maps`](https://pub.dev/packages/source_maps) | 0.10.14 | transitive | BSD-3-Clause | Copyright 2014, the Dart project authors. |
| [`source_span`](https://pub.dev/packages/source_span) | 1.10.2 | transitive | BSD-3-Clause | Copyright 2014, the Dart project authors. |
| [`speech_to_text_platform_interface`](https://pub.dev/packages/speech_to_text_platform_interface) | 2.5.0 | transitive | BSD-3-Clause | Copyright (c) 2019, Corner Software Development Corp. |
| [`speech_to_text_windows`](https://pub.dev/packages/speech_to_text_windows) | 1.0.1 | transitive | BSD-3-Clause | Copyright (c) 2019, Corner Software Development Corp. |
| [`sqlcipher_flutter_libs`](https://pub.dev/packages/sqlcipher_flutter_libs) | 0.7.0+eol | transitive | Several (Apache-2.0, MIT, BSD-3-Clause) in one LICENSE file | Copyright (c) 2020 Simon Binder |
| [`sqlite3`](https://pub.dev/packages/sqlite3) | 3.5.2 | transitive | MIT | Copyright (c) 2020 Simon Binder |
| [`sqlite3_flutter_libs`](https://pub.dev/packages/sqlite3_flutter_libs) | 0.6.0+eol | transitive | MIT | Copyright (c) 2020 Simon Binder |
| [`sqlparser`](https://pub.dev/packages/sqlparser) | 0.45.0 | transitive | MIT | Copyright (c) 2019 Simon Binder |
| [`stack_trace`](https://pub.dev/packages/stack_trace) | 1.12.2 | transitive | BSD-3-Clause | Copyright 2014, the Dart project authors. |
| [`stream_channel`](https://pub.dev/packages/stream_channel) | 2.1.4 | transitive | BSD-3-Clause | Copyright 2015, the Dart project authors. |
| [`stream_transform`](https://pub.dev/packages/stream_transform) | 2.1.2 | transitive | BSD-3-Clause | Copyright 2017, the Dart project authors. |
| [`string_scanner`](https://pub.dev/packages/string_scanner) | 1.4.1 | transitive | BSD-3-Clause | Copyright 2014, the Dart project authors. |
| [`sync_http`](https://pub.dev/packages/sync_http) | 0.3.1 | transitive | BSD-3-Clause | Copyright 2017, the Dart project authors. |
| [`synchronized`](https://pub.dev/packages/synchronized) | 3.4.2 | transitive | MIT | Copyright (c) 2016, Alexandre Roux Tekartik. |
| [`term_glyph`](https://pub.dev/packages/term_glyph) | 1.2.2 | transitive | BSD-3-Clause | Copyright 2017, the Dart project authors. |
| [`test`](https://pub.dev/packages/test) | 1.31.1 | transitive | BSD-3-Clause | Copyright 2014, the Dart project authors. |
| [`test_api`](https://pub.dev/packages/test_api) | 0.7.12 | transitive | BSD-3-Clause | Copyright 2018, the Dart project authors. |
| [`test_core`](https://pub.dev/packages/test_core) | 0.6.18 | transitive | BSD-3-Clause | Copyright 2018, the Dart project authors. |
| [`typed_data`](https://pub.dev/packages/typed_data) | 1.4.0 | transitive | BSD-3-Clause | Copyright 2015, the Dart project authors. |
| [`url_launcher_linux`](https://pub.dev/packages/url_launcher_linux) | 3.2.3 | transitive | BSD-3-Clause | Copyright 2013 The Flutter Authors |
| [`url_launcher_platform_interface`](https://pub.dev/packages/url_launcher_platform_interface) | 2.3.2 | transitive | BSD-3-Clause | Copyright 2013 The Flutter Authors. All rights reserved. |
| [`url_launcher_web`](https://pub.dev/packages/url_launcher_web) | 2.4.3 | transitive | BSD-3-Clause | Copyright 2013 The Flutter Authors |
| [`url_launcher_windows`](https://pub.dev/packages/url_launcher_windows) | 3.1.6 | transitive | BSD-3-Clause | Copyright 2013 The Flutter Authors |
| [`vector_math`](https://pub.dev/packages/vector_math) | 2.4.0 | transitive | BSD-3-Clause | Copyright 2013 The Flutter Authors |
| [`vm_service`](https://pub.dev/packages/vm_service) | 15.3.0 | transitive | BSD-3-Clause | Copyright 2015, the Dart project authors. |
| [`watcher`](https://pub.dev/packages/watcher) | 1.2.1 | transitive | BSD-3-Clause | Copyright 2014, the Dart project authors. |
| [`web`](https://pub.dev/packages/web) | 1.1.1 | transitive | BSD-3-Clause | Copyright 2023, the Dart project authors. |
| [`web_socket`](https://pub.dev/packages/web_socket) | 1.0.1 | transitive | BSD-3-Clause | Copyright 2024, the Dart project authors. |
| [`web_socket_channel`](https://pub.dev/packages/web_socket_channel) | 3.0.3 | transitive | BSD-3-Clause | Copyright 2016, the Dart project authors. |
| [`webdriver`](https://pub.dev/packages/webdriver) | 3.2.0 | transitive | Apache-2.0 | – |
| [`webkit_inspection_protocol`](https://pub.dev/packages/webkit_inspection_protocol) | 1.2.1 | transitive | BSD-3-Clause | Copyright 2013, Google Inc. |
| [`win32`](https://pub.dev/packages/win32) | 6.4.0 | transitive | BSD-3-Clause | Copyright (c) 2024, Halil Durmus |
| [`windows_file_picker`](https://pub.dev/packages/windows_file_picker) | 2.0.0 | transitive | MIT | Copyright (c) 2018 Miguel Ruivo |
| [`xdg_directories`](https://pub.dev/packages/xdg_directories) | 1.1.0 | transitive | BSD-3-Clause | Copyright 2013 The Flutter Authors. All rights reserved. |
| [`xml`](https://pub.dev/packages/xml) | 7.0.1 | transitive | MIT | Copyright (c) 2006-2026 Lukas Renggli. |
| [`yaml`](https://pub.dev/packages/yaml) | 3.1.4 | transitive | MIT | Copyright (c) 2014, the Dart project authors. |
| [`yaml_edit`](https://pub.dev/packages/yaml_edit) | 2.2.4 | transitive | BSD-3-Clause | Copyright 2020, the Dart project authors. |

## Open problems

1. **Course handouts: source and permission unknown.** The German
   content was built from five PDF handouts and a Canva deck from
   Yavor's German course (`docs/BRIEF.md` §9). Their author and the terms
   for using them are not recorded. Needed: the author's name, and
   written permission to use content derived from them in a GPL-3.0
   project, or a statement that they are Yavor's own work. Приложение 4
   asks for exactly this ("предоставени от техните автори с
   разрешение").
2. **AI-generated audio.** The 1,712 clips were generated with
   Qwen3-TTS. The model's Apache-2.0 licence does not restrict its
   output, and the clips are declared in the AI declaration. Whether
   generated audio is protected by copyright at all is unsettled; they
   are distributed here as part of the GPL-3.0 project.
3. **Re-check on the submitted commit.** Run the check again when
   `pubspec.lock` changes: new packages need a row here.
