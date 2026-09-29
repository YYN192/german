# Decisions

This file records every deviation from the build brief (`docs/BRIEF.md`) and
every judgement call the brief left open. Newest decisions are appended at the
bottom of each section.

## Toolchain and environment

| Item | Value |
|---|---|
| Flutter | 3.47.5 (stable, framework 6a19cca564, 2026-09-17) |
| Dart | 3.13.4 |
| Build host | Linux cloud container (Ubuntu 24.04), not the Mac described in §12 |

- **Where the project lives.** The learner asked for the
  `StudioProjects/german_learning_app` folder (the one set up with Flutter and
  the Android SDK on their machine), not `~/StudioProjects/stufe` as in §12.
  The build happened in a cloud container whose only persistent storage is
  the `german` git repository, so the project is at
  `german/StudioProjects/german_learning_app` (with `~/StudioProjects`
  symlinked to it during the build). The folder name differs from the Dart
  package name (`stufe`) and the applicationId (`dev.yyn192.stufe`), which
  follow the brief; Flutter does not need them to match. There is **no
  separate `git init`**: the repository itself is the project's git history.
- **No Android SDK in the build container.** The container's network policy
  blocks `dl.google.com`, so the Android SDK, emulator and `aapt2` could not
  be installed. Everything that runs on the host was verified here
  (`dart format`, `flutter analyze`, `flutter test`, including widget and bloc
  tests). The APK build, the emulator smoke test and the on-device checks
  (TTS voices, letter names, glyph rendering) are listed in `HANDOFF.md` as
  steps to run on the Mac.
- **Local skills unavailable.** `~/.claude/skills/flutter-bloc` and
  `flutter-distinctive-design` live on the learner's Mac and were not present
  in the container. The architecture follows §6 of the brief (feature-first,
  three layers, sealed `Result`, sealed immutable states with `Equatable`),
  and the visual design follows §10.

## Packages and tooling

- **Lints:** `flutter_lints` plus the stricter rules listed in §6.1
  (strict-casts, strict-inference, strict-raw-types,
  `prefer_const_constructors`, `require_trailing_commas`,
  `always_declare_return_types`, `avoid_dynamic_calls`, `unawaited_futures`)
  instead of `very_good_analysis`, whose public-API doc requirement would add
  noise to an app (not a library).
- **UI strings:** kept in one Dart file (`lib/core/l10n/strings.dart`) instead
  of ARB + `gen-l10n`. The UI is English-only and single-locale; a constants
  class keeps every string in one place without generated code or
  `AppLocalizations.of(context)!` at every call site. Migrating to ARB later
  is mechanical.
- **`flutter_local_notifications` 22.x** requires core library desugaring, so
  `android/app/build.gradle.kts` enables it (`desugar_jdk_libs`).
- **Daily reminder time zone:** the reminder is scheduled with the device's
  current UTC offset (no `flutter_timezone` dependency). Across a daylight
  saving change it can drift by an hour until the learner re-saves the
  setting. Acceptable for a single optional reminder.
- **drift timestamps** are stored as ISO-8601 text
  (`store_date_time_values_as_text` in `build.yaml`) so FSRS timestamps keep
  full precision and their UTC marker (card → row → card equality).
- **Release manifest:** `android/app/src/release/AndroidManifest.xml` removes
  `INTERNET` with `tools:node="remove"`, so even a plugin cannot merge it into
  the release APK. Debug and profile manifests keep it for hot reload.
- **`bloc_concurrency`** was added for the `sequential()` transformer (§6.3).
- **`flutter_launcher_icons`** is a dev dependency for the app icon (§10).

## Fonts

- **Noto Sans** (text and IPA) and **Fraunces** (display face for the big
  German prompt word), both SIL OFL 1.1, bundled as assets. They were taken
  from the `@expo-google-fonts/noto-sans` and `@expo-google-fonts/fraunces`
  npm packages (the container could reach npm but not GitHub). Coverage was
  checked with fontTools: Noto Sans has every IPA symbol in §9.3 plus
  ä ö ü ß Ä Ö Ü ẞ; Fraunces has the German letters but not IPA, so IPA is
  always rendered in Noto Sans.
- Licences ship in `assets/fonts/OFL-*.txt` and are registered with Flutter's
  `LicenseRegistry`, so they appear under About → Licences.

## Text handling

- **NFC normalisation:** Dart has no Unicode normaliser in the SDK. `toNfc`
  composes base letter + combining diaeresis/acute/grave/circumflex, which
  covers every character Stufe grades.

## Persistence

Additions to the §6.4 tables (all present from schema v1):

- `study_cards.created_at`, `study_cards.leech_prompted_at` (the "Make it
  stick" sheet is one-off per card).
- `review_logs.item_id`, `review_logs.state_before` (true retention needs the
  state at the time of the attempt), `review_logs.first_attempt` (retry-queue
  repeats are logged but never rate FSRS). `review_logs.card_id` and `rating`
  are nullable for practice-only attempts (Sound lab, transfer items).
- `item_intros(item_id, introduced_at)`: drives the daily cap on new **items**
  (§4.3), independent of which facets exist.
- `user_items`: learner-made cards (§6.6).

## Source corrections (§9.0)

These corrections to the Bulgarian handouts are applied in the content files.

| Source says | Correct | Why |
|---|---|---|
| ihr **schaft** (schlafen) | ihr **schlaft** | typo |
| ihr **gibt** (helfen/nehmen/geben table) | ihr **gebt** | typo; vowel change only affects du and er/sie/es |
| er **sicht** | er **sieht** | typo |
| das **Xilophon** | das **Xylophon** | spelling |
| der **Rhytmus** | der **Rhythmus**, pl. Rhythmen | spelling |
| das **Duelt** | das **Duett** | typo |
| das **Kücken** | das **Küken** | modern spelling |
| das **Buchlein** | das **Büchlein** | diminutives take the umlaut |
| der **Vobal** / "der Vokal – vocal" | der **Vokal, -e** — **vowel** | typo and mistranslation |
| die Information, **-nen** | die Information, **-en** | wrong plural |
| das Verb, **-e** | das Verb, **-en** (Verben) | wrong plural |
| der Tag, **a** | der Tag, **-e** | typo |
| das Haus, die **Hauser** | das Haus, die **Häuser** | missing umlaut |
| "-er: unstressed (**stressed**)" | "-er at the end is **unstressed**, sounds like a short 'uh' [ɐ]" | contradictory note |
| -e- insertion for stems "t, d, ffn, zhn, dn, **rn**", "in 2nd, 3rd sg. **and 3rd pl.**" | stems in **-t, -d**, or **consonant + m/n** (not l, r or length-marking h) get -e- in **du, er/sie/es and ihr** | *lernen* → du lernst; the -e- appears in ihr, not in sie (pl) |
| "DER A / DIE BUCHSTABE A" | **der** Buchstabe, but each letter is **das**: das A | the handout text itself says this |
| die Bücherei = "bookshop" | die Bücherei = **(small public) library** | mistranslation (bookshop = die Buchhandlung) |
| die Wissenschaft = "knowledge" | die Wissenschaft = **science** | the handout says "science" |
| der Zwiling | der **Zwilling**, -e | spelling |
| das Klima, "s / ate" | das Klima, **-s** or **Klimate** | formatting |
| Z named [tset] | Z = **Zett** [tsɛt] | spelled properly |
| die Sau, **-en** | die Sau, **Säue** (farm pig); *Sauen* accepted | canonical *Säue* |
| der Kuchen = "muffin" | der Kuchen, – = **cake** | |
| sehen = "to watch" | sehen = **to see** | |
| eben = "even" | eben = **just (now); flat, even** | |
| der Herr, -en | der Herr, **-en** — gentleman; Mr (weak noun, noted for later) | |
| der Ingenieur, -en (deck) | der Ingenieur, **-e** | the correct plural is Ingenieure |
