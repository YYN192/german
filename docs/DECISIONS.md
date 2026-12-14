# Decisions

This file records every deviation from the build brief (`docs/BRIEF.md`) and
every judgement call the brief left open. Newest decisions are appended at the
bottom of each section.

## Toolchain and environment

| Item | Value |
|---|---|
| Flutter | 3.50.3 (stable, framework 493b58a7f9, 2026-12-10); 3.47.5 until 2026-12-12 |
| Dart | 3.14.3 |
| Build hosts | M0–M7 and the start of the optimisation pass: a Linux cloud container (Ubuntu 24.04) with no Android SDK. Since 2026-09-30: Yavor's Mac (Apple M5 Pro) with the Android SDK, the `Pixel_9_API_36` emulator and his Xiaomi over wireless adb |

- **Where the project lives.** The learner asked for the
  `StudioProjects/german_learning_app` folder, not `~/StudioProjects/stufe`
  as in §12. It started as `StudioProjects/german_learning_app/` inside
  the `german` repository (the cloud container's only persistent storage)
  and moved to the repository root on 2026-09-30; the Mac checkout is
  `~/StudioProjects/german_learning_app`. The folder name differs from the
  Dart package name (`stufe`) and the applicationId (`dev.yyn192.stufe`),
  which follow the brief; Flutter does not need them to match. The only
  branch is `main`.
- **Verification history.** Everything up to M7 was verified headless in
  the container (`dart format`, `flutter analyze`, `flutter test`). APK
  builds, the emulator smoke test and the device checks were done on the
  Mac from 2026-09-30 on; see `docs/WORKPLAN.md` and `docs/PERF_LOG.md`.
- **Local skills.** The container did not have the `flutter-bloc` and
  `flutter-distinctive-design` skills, so M0–M7 followed §6 and §10 of the
  brief directly; the optimisation pass on the Mac used them and
  `flutter-android-perf`.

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
- **Daily reminder time zone:** no `flutter_timezone` dependency. The app's
  own method channel returns Android's zone id
  (`TimeZone.getDefault().id`, e.g. `Europe/Sofia`) and the reminder is
  scheduled in that zone with the `timezone` database, so it stays at the
  set local time across daylight-saving changes. An unknown id falls
  back to UTC.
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
  npm packages (the build container could reach npm but not GitHub). Coverage was
  checked with fontTools: Noto Sans has every IPA symbol in §9.3 plus
  ä ö ü ß Ä Ö Ü ẞ; Fraunces has the German letters but not IPA, so IPA is
  always rendered in Noto Sans.
- Licences ship in `assets/fonts/OFL-*.txt` and are registered with Flutter's
  `LicenseRegistry`, so they appear under About → Licences.
- **Noto Sans is subset (W6).** Each of the four files went from about
  630 KB to 180 KB (APK −0.8 MB). Kept: Basic Latin, Latin-1, Latin
  Extended-A/B, IPA Extensions, Spacing Modifier Letters, Combining
  Diacritical Marks, Cyrillic (a learner may write their own cards in
  Bulgarian), Latin Extended Additional (ẞ), General Punctuation,
  currency, letterlike symbols and maths operators; all name records and
  the default OpenType features (kerning, mark positioning for the IPA's
  combining breve). Hinting was kept: dropping it saved nothing. Command
  (fonttools 4.66, originals in git history before this change):
  `pyftsubset NotoSans-<style>.ttf --unicodes="U+0020-007E,U+00A0-024F,`
  `U+0250-036F,U+0400-04FF,U+1E00-1EFF,U+2000-206F,U+20A0-20CF,U+2100-214F,`
  `U+2200-22FF" --name-IDs='*' --name-languages='*'`.
  `test/content/font_coverage_test.dart` reads each file's cmap and fails
  if any character in the content or the Dart source, or in those typing
  blocks, is missing. The arrows, ≥, ▶, ✓, ＋ and the emoji were never in
  Noto Sans; Android draws them with a system font, as before. Fraunces
  (231 KB for three files) is left whole: subsetting it saves ~100 KB.
- **`timezone` keeps the full database.** `latest_10y` would save ~190 KB
  but its transitions end about five years after the package's data
  (2025), after which the reminder would drift by an hour at every
  daylight-saving change until the package is updated.

### Typography v2: Source Serif 4 and Stufe Sans (2026-12-09, #69)

Yavor asked for a typography change (`docs/TYPOGRAPHY_PROMPT.md`). The
plan is in `docs/research/TYPOGRAPHY.md`.

- **Lab first.** Three font sets were compared on the emulator (Today,
  Library, word detail, session, Tables, Sound lab; light and dark) with
  the new theme: baseline (Fraunces + Noto Sans, the app as it was),
  **A** (Source Serif 4 + Source Sans 3) and **B** (Newsreader + Source
  Sans 3, Newsreader sized ×1.12 to match x-height). Scored 0–3 on four
  questions, by eye from screenshots (one reviewer, so a judgement, not a
  measurement). The lab ran on the Phase 1 theme before any screen pass,
  so Today and the session still had their old layout.

  | Question | Baseline | A | B |
  |---|---|---|---|
  | 1. Squint test: can the first three reads be named? | 1 | 2 | 2 |
  | 2. German stands out from the English gloss in Library | 0 | 3 | 2 |
  | 3. 15sp English body is comfortable, light and dark | 2 | 3 | 3 |
  | 4. ä ö ü ß and IPA look at home | 2 | 3 | 3 |
  | **Total** | **5** | **11** | **10** |

  **A wins.** B's Newsreader is lighter at 20sp and needs a size
  correction, so its German reads closer to the gloss. Screenshots are in
  the session scratch area, not the repo; `docs/screenshots/typography/`
  gets the final set.
- **Three Flutter family names for two design families** (against BRIEF
  §1: "bundle 2 families"): `StufeSerifText` (Source Serif 4 at optical
  size 18: 400, 400 italic, 600), `StufeSerifDisplay` (optical size 60:
  500, 600) and `StufeSans` (400, 600, 400 italic). Variable fonts are not
  bundled; static instances avoid depending on how Flutter maps
  `FontWeight` to a variable axis (not tested).
- **Source Sans 3 is renamed "Stufe Sans".** Its OFL names the Reserved
  Font Name "Source", and a subset or instance is a modified version. Name
  IDs 1, 3, 4, 6, 16, 25 are rewritten; copyright, licence and trademark
  records are kept, and `OFL-SourceSans3.txt` starts with "Based on Source
  Sans 3 by Adobe". Correction below (2026-12-09): Source Serif 4 also reserves "Source".
- **Serif subset is German only** (U+0020-007E, U+00A0-017F, combining
  marks, ẞ, punctuation, currency, minus). IPA, arrows and Cyrillic are set
  in Stufe Sans, so Cyrillic typed into a German field falls back to the
  system font. Stufe Sans keeps the old Noto ranges plus U+2190-21FF,
  U+25B6 and U+2713. Layout features kept: `smcp c2sc onum lnum tnum pnum
  case kern liga ss01`. Hinting off. Stufe Sans has no `tnum` tag; its
  default figures are already tabular lining figures (not measured in
  rendered output yet).
- **Build.** `tool/fonts/build_fonts.py SRC OUT` (fonttools 4.69.1,
  `varLib.instancer` then the subsetter) from the `google/fonts` files
  `ofl/sourceserif4/SourceSerif4[opsz,wght].ttf` and `-Italic`,
  `ofl/sourcesans3/SourceSans3[wght].ttf` and `-Italic`. The coverage
  test measures: arrows, ≥, ▶ and ✓ are in Stufe Sans; only `⇄ ＋ 🎤 🐢`
  still come from the system.
- **Removed:** `NotoSans-*.ttf`, `Fraunces-*.ttf` and their licence files,
  after the last reference (tests and the settings page text) was moved.
  Bundled font bytes: 962,292 → 963,604 (measured with `cat | wc -c`).
- **Lemma weight:** the `StufeText.lemma` role is 400. A 500 cut would add
  about 100 KB and the lab did not show a need.
- **Sizes moved from the table:** none. The one table value outside the
  nine steps is `de.body` at 18sp; `type_scale_test.dart` allows it for
  that role only. In dark mode `de.body` line height is 26/18 + 0.02 =
  1.464, a little over the 1.45 ceiling, so the test allows 1.45 + 0.021
  there. The +0.02 height and +0.1 body tracking for dark are a
  convention taken from the books notes, not something measured.
- **Phase 3 (2026-12-09).**
  - *Large titles.* Tab pages Library, Progress and Learn show a 28sp
    page title; Today shows a large date. Library and Progress top
    padding is now 12 dp (`StufeTokens.md`) so their titles sit where
    Learn's app-bar title does. Today keeps its app bar (the settings
    gear) above the date: a judged exception, since the gear row is not a
    title.
  - *Today's date.* Two 28sp lines (date and "You've done N today") did
    not separate in the squint test, so the date is now 20sp
    (`lemma`/`titleLarge`) in the muted ink.
  - *Feedback verdict.* From 1.5x text the XP and speaker buttons drop to
    their own row. At 2.0x the old single row broke the label letter by
    letter and overflowed by 184 px (found by `text_scale_test.dart`).
  - *Alphabet tiles.* Tile height is the sum of the three lines, each
    scaled separately; the old single guess clipped the IPA line by 5.7 px
    at 1.6x.
  - *Contrast.* `contrast_test.dart` checks text pairs at 4.5:1 and
    icon or border pairs at 3:1. Light accent on accentContainer is 4.22:1,
    used only for icons and borders, so it is in the 3:1 list; no token
    was changed.
  - *Scale clamp.* `GermanText` stops the `hero` and `headword` roles at
    1.3x text scale (and the exercise hero text does the same). BRIEF asks
    for text up to 1.6x without clipping. These roles are already 44sp or
    more, so at 1.3x they are at least 57sp; the rest of the screen still
    scales to 1.6x and beyond. A deviation from the brief's wording, not
    from its aim. `text_scale_test.dart` checks 1.0, 1.3 and 2.0.
  - *Screen-reader titles.* Library and Progress no longer have an app
    bar, so their titles carry `Semantics(header: true)` like Today's.
    Not tested with TalkBack (BRIEF 13 pass still open, issue #10).
  - *Faux styles.* Only upright 400 and 600 and italic 400 are bundled.
    Bold inside an italic sentence is synthesised by Flutter. Cosmetic.
  - *Known gaps.* "XP" and "TTS" in running text are not small-capped.
    Straight quotes remain in some course hints under `assets/content/`,
    which this branch does not edit. The intro card shows the hint in the
    name line and again in "Say it like".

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

## Content (M1)

- **Content file layout.** `course.json` lists the content files per lesson
  (`lessons[].files`); topics may also list files. Every content file is a
  JSON object that can hold any of `items`, `guides`, `sentences`, `errors`,
  `pronounSwaps`, `situations`, `subjectContexts`, `animalFamilies`,
  `spellingWords` and `timeBands`. Adding a lesson means adding files and
  listing them; see `docs/CONTENT_GUIDE.md`.
- **No separate DTO classes.** `data/models/content_parser.dart` maps JSON
  straight to domain entities through a small `JsonReader` that produces
  errors like `lesson01/nouns.json › noun-kind: missing "lemma"`. The JSON
  shapes still never leave the data layer.
- **Plural-only nouns have no gender** (`gender` omitted, `number:
  pluralOnly`): die Eltern, die Ferien, die Leute, die USA, die Niederlande.
  They show the neutral "die (pl.)" badge and their article answer is *die*.
- **"(P)" nouns** (months, der Juli/der Mai, the number nouns die Eins …
  die Zwölf, das Essen) have `number: both`, `practisePlural: false` and no
  stored plural, so no plural facet and no E05b. The number nouns' plurals
  (-en) and the months' plurals are not stored: the brief says not to
  practise them, and storing rare forms risks teaching wrong German.
- **das Essen** is `both` (not singular-only): as "meal" it has a plural, so
  "Singular only" in E05b would be false.
- **Transfer nouns** carry no number or plural; they are only used for
  gender (E06, E16 meaning display).
- **das Mädchen** is linked to `rule-die-female-beings` as an exception (a
  girl is female, but -chen wins) and to `rule-das-diminutive` as an example.
  §9.5.9 files the trap under `rule-der-male-beings`, but the natural-gender
  rule it breaks is the female one. Transfer -in/-ant/-ent/-ist/-loge people
  are also linked to the matching natural-gender rule.
- **Buch / Bücher** breaks the "≤ 2 edits" check (u→ü plus -er = 3 edits).
  The pair is kept as the brief lists it and carries `wideEdit: true`; the
  integrity test allows > 2 edits only with that flag.
- **Kebab-case ids everywhere:** `rule-capitalisation`,
  `rule-das-nominalised`, `seq-how-are-you` (the brief also writes
  `rule_capitalisation` and `how_are_you_scale`).
- **Shared items:** the A–Z nouns get their gender topic too (§9.2). Other
  nouns join `gender_*` topics only through their rules (plus der Tag and
  der Montag, which §9.5.3 lists). Calendar nouns stay in `calendar`.
- **Number words** (eins … zwölf) are `word` items in `gender_die` next to
  the number nouns (§9.5.4); zwei/vier/sechs/sieben are also sound words.
- **Example sentences** for nouns come from §9 only: the A–Z table, the
  pronoun-swap bank, the sentence bank and the guide text (e.g. *Der Tee ist
  heiß.*, *Das Obst ist sehr lecker.*). The two sentences the brief marks
  "(added)" (*Das Öl ist sehr heiß.*, *Der König ist alt.*) carry
  `added: true`.
- **Greetings:** *Hallo, Max!* ↔ *Guten Tag, Herr Weber!* (the E19b example)
  and *Hallo, Jörg!* ↔ *Guten Tag, Herr Sauer!* are the transform pairs;
  *Guten Morgen, Herr …!* is accepted for the formal greeting. *Tschüss* is
  accepted next to *Tschüs* (both are standard spellings).
- **Principal parts** are stored only where the handout gives them. For the
  "regular (-te, -t)" list the forms are the regular ones, except *backen*:
  the handout calls it regular, but the participle is *gebacken* (Präteritum
  *backte*). Principal parts are display-only in Unit 1.
- **The *sprechen* handout sentences** (§9.7.3) are stored as extra
  sentences with `clozeOnly: true`: they feed verb cloze (E07) but not the
  52-sentence bank used for translation.

### German added for Stufe (please verify)

Everything below is marked `"added": true` in the JSON.

| Where | German | Why |
|---|---|---|
| transfer_nouns.json | das Reisen (travelling) | E23 lists *reisen* as a transfer verb; this is its nominalisation |
| pronouns.json, subjectContexts | Sie kommt aus Österreich. / Sie wohnen in Berlin. / Wie heißen Sie? / Sie tanzen sehr gut. / Sie spielt im Park. / Sie sind sehr nett. | E18 "which sie?" variant needs several sentences; built only from unit vocabulary and sentences |
| nouns.json | Das Öl ist sehr heiß. / Der König ist alt. | marked "(added)" in §9.2 itself |
| verbs.json (`principalPartsAdded`) | principal parts of lernen, tanzen, reisen, bilden, zeichnen, sammeln, klingeln, lächeln, schlafen, waschen, gefallen, braten, laufen, sprechen, sehen, sein, wissen | the Perfekt (#15); the handouts gave parts for 24 verbs only |
| perfekt.json (the whole file) | 10 error entries (*Ich habe nach Berlin gefahren.* → *bin*), the guide's examples | the Perfekt (#15) |
| accusative.json (pronoun objects) | 18 sentences (*Kennst du mich?* … *Ich höre Sie.*), the object-pronoun table | the accusative pronouns; same lesson verbs and nouns |
| accusative.json (the whole file) | 35 sentences (*Ich sehe den Mond.* … *Wir sehen ein Boot.*), 10 error entries, the guide's examples | the accusative (#14) has no handout yet; built only from lesson nouns and verbs, verb forms checked against verbs.json by the test |

English-only additions: three E19a situations taken from the E19
description ("You meet your friend's grandmother", "A classmate", "Two
police officers").

## Spaced repetition (M2)

- **Facets are generic** (`meaning`, `production`, `gender`, `plural`,
  `number`, `dictation`, `conjugation`, `form:<person>`, `name`, `rule`,
  `discriminate`, `apply`, `produce`, `order`, `recall`) instead of one
  class per item kind (NounMeaning, VerbMeaning, …). The card id
  `"$itemId|$key"` already tells the kinds apart, and one `MeaningFacet`
  shared by nouns, verbs and words keeps the exercise picker simpler.
- **Introduction vs. automatic unlock.** Items enter study through an
  introduction card (counted against the daily new-item cap). Minimal pairs
  (unlock when their sound rule's card is in Review) and gender rules
  (unlock when the topic guide is opened) appear on their own and never
  count against the cap.
- **Verb topics unlock conjugation at once.** §4.2 lets a gender-rule topic
  unlock the gender facet immediately. The same is done for the verb topics:
  in a blocked `verbs_*` practice session, the `conjugation` facet of that
  topic's verbs unlocks straight away. Otherwise a verb topic session could
  only practise meaning, and blocked conjugation practice (R8) would be
  delayed by days.
- **Form facets** unlock together once the verb's `conjugation` card is in
  Review. Unpredictable cells: du + er/sie/es for vowel-change verbs, all six
  for sein/haben/wissen, ihr for stems that insert -e- (by stem shape, so
  *braten* gets du, er and ihr), plus any `overrides` cell.
- **Lapses and reps** are tracked by the adapter (the `fsrs` package has no
  such fields): every rating counts a rep; `again` on a card in Review
  counts a lapse.
- **Interval previews** use an unfuzzed scheduler, so the numbers under the
  E01 buttons do not jitter; real reviews are fuzzed.
- **"Simulate 30 days"** is a unit test (`srs_usecases_test.dart`) with a
  fake clock, 10 new items a day and an 85%-correct learner: due reviews
  grow from ~10 to ~120–130 a day by day 30, with ~650 of ~1,040 cards
  mature (Review, stability ≥ 7 d).
- **Reset progress** deletes cards, attempts, notes, sessions, speech
  attempts, opened guides and introductions. It keeps settings and
  learner-made cards.

## Sessions and exercises (M3–M4)

- **Practice-only exercises have no card.** `Exercise.card` is nullable:
  transfer items, the sentence builder, extra topic practice, Sound lab
  trials and "Say it" are logged but never rate FSRS.
- **Saving happens on Continue.** An answer is graded at Check but written
  (FSRS review + log line) when the learner taps Continue. That lets
  "I knew it" turn a wrong answer into a Good rating without undoing a
  review. Tapping Finish during feedback still saves the pending answer.
- **Multiple choice submits on tap.** For choice exercises (E02, E04, E05
  choice, E05b, E09b, E10, E10b, E11) tapping an option is the answer;
  typed exercises have a Check button. One tap fewer on the stepping stones.
- **Self-graded flashcards** skip the feedback panel: the rating buttons
  (with interval previews) are the feedback, as §3.3 describes.
- **Topic practice is topped up.** A blocked topic session with fewer than
  12 exercises adds the topic's not-yet-due cards as *ungraded* practice
  (weakest first), so a topic can always be practised on demand without
  disturbing the schedule.
- **New items in a topic session** still respect the daily new-item cap
  (the anti-pattern list forbids drowning in new cards). The Today card and
  the session say when the cap is reached.
- **Quick 5** caps the session at five minutes' worth of due reviews at the
  learner's median pace (at least 5 items; 37 at the default 8 s).
- **First-try accuracy** in the summary counts correct, almost and
  overridden first attempts as right, wrong ones as not.
- **Response time** runs from the exercise appearing to Check. If the
  prompt audio auto-plays, the clock starts when playback ends (§4.9).
- **"Say it" (E12)** is offered in the feedback panel after a correct typed
  production answer when speaking is on. It is logged in `speech_attempts`
  and never touches FSRS. `SayItExercise` also exists as a standalone
  exercise (Sound lab / read-aloud).
- **Dictation hints:** replaying at the slow speed counts as a hint; two
  hints cap the rating at Hard (§4.6). The spelling dictation counts more
  than two replays the same way.
- **Sound-rule options never share an IPA symbol** (e.g. [s] for s, ss and
  ß): confusable rules with the same symbol are dropped, so every option is
  distinguishable.
- **SpeakerButton lives in the speech feature**, not `core/widgets`, because
  it needs the speech cubit (core must not depend on features).

## Grammar exercises (M5)

- **Compass order is content.** `sequences.json` carries `compassPoints`
  (eight noun ids clockwise from north) so E21 never hard-codes German.
- **E06 traps ≈ 25%.** A rule card draws an exception with probability 0.25
  (always, if the rule has only exceptions); otherwise a transfer noun half
  the time, else a lesson noun. On a noun's own gender card, E06 uses the
  rule the noun follows, or the one it breaks (a trap).
- **E13 brings cells forward.** The grid is rated by its worst cell (§5).
  Each wrong cell that has its own `form:<person>` card makes that card due
  now, so the table's weak spot comes back in isolation.
- **E15 asks for the form even after a wrong group.** The group buttons show
  right/wrong immediately, then the learner types the cell the rule
  changes. A wrong group is Wrong whatever the form; the right group with a
  wrong form says "Right group" plus the cell rule.
- **E16 grades the fix strictly.** The fix *is* the exercise (*fahrt* →
  *fährt*), so it is compared with strict typing: a transliteration or a
  typo in the fix is Wrong. Formal *Ihnen/Sie* in the fix is case-exact.
- **E17: a lowercase pronoun is Almost.** The brief says the sentence-initial
  capital is checked; *er* for *Er* is right in substance, so it is Almost
  (Hard) with the "start the sentence with a capital" note, not Wrong. The
  whole sentence (*Er ist neu.*) is accepted too.
- **E18 partial = some right.** Picking at least one correct subject but not
  the exact set is Almost (Hard); none right is Wrong.
- **E19c uses the sequence UI.** "Order the answers to *Wie geht's?*" is the
  `seq-how-are-you` set in topic `du_sie`; it is rendered by the ordering
  widget but logged as E19.
- **E20 order uses drag or ↑/↓ buttons.** Dragging alone is hard with
  TalkBack; the arrow buttons make the order exercise fully accessible.
- **E21 shows no letters except N.** Abbreviations such as *SW* would give
  the German away. TalkBack reads the English direction names.
- **E22 is strict** (exact set), as the brief says. Words appear lowercase
  and turn capitalised when tapped.
- **E24 rates the card's own slot.** The exercise shows and marks all three
  slots, but the verdict (and so the FSRS rating) of a member noun's
  production card comes from that noun's slot. Other slots are shown as
  feedback only; their cards are rated when they come up themselves.
- **E26/E27 order in topic practice:** B1 B2 T1 B3 T2 … Tn. Each builder is
  followed by the translation of the same sentence one exercise later, so
  the sentence is not simply copied from the screen. The first word of the
  builder tiles is lowercased unless it is a noun or *Sie* (§9.7.6).
- **Topic extras:** gender-rule topics add 3 unseen transfer nouns (E06);
  `verbs_special_stems` / `verbs_vowel_change` add 3 transfer verbs (E15);
  `verbs_regular` adds the builder/translate pairs. All are practice-only.
- **Article sprint chains:** mature gender cards planned as sprint are taken
  out of the interleaving and put back as runs of up to 10, spread evenly
  through the session. The summary shows their median response time.
- **Stem-vowel errors in sentences are not typos.** In typed sentences the
  practised verb's changed stem vowel is protected like its ending, so
  *Er lest* for *Er liest* is Wrong, with "Verb form: the stem changes
  here".

## Library, Progress, Settings, Backup (M6)

- **Backup includes more than §6.5 lists.** Besides cards, review logs,
  notes, sessions, settings and topic progress, the file carries
  `introductions` (the daily new-item cap depends on them),
  `speechAttempts` and `userItems` (M7), so a restore is complete. The
  extra keys are optional on import.
- **Timestamps in backups are ISO-8601 UTC strings with microseconds**, not
  drift's default milliseconds, so restored due dates are identical.
- **Import is all-or-nothing.** Every row is parsed before anything is
  deleted; the replacement runs in one transaction. A backup from a newer
  app version is refused with a message to update.
- **After an import or reset** settings are reloaded, orphaned cards are
  suspended again (the backup may be from another content version), speech
  and reminder settings are re-applied, and a `ProgressChanges` signal
  makes Today, Learn, Library and Progress reload.
- **Reset progress keeps settings and the learner's own cards.** It deletes
  cards, logs, notes, sessions, introductions and guide progress. Two
  dialogs confirm it.
- **Reminder:** inexact daily scheduling (`inexactAllowWhileIdle`), so no
  exact-alarm permission is needed. The notification permission is asked
  only when the switch is turned on. The time zone comes from Android
  (`TimeZone.getDefault()`) through the app's method channel; UTC is the
  fallback. The reminder is re-registered at every start while enabled.
  Wording: "Your German practice is ready whenever you are." No streaks.
- **Library search** folds umlauts (ä = ae, ß = ss), ignores case and
  punctuation, and matches German and English. German prefix matches come
  first, then German substrings, then English. Transfer-only nouns and
  verbs are not listed (they are for E06/E15 only); letters and sound rules
  live in Tables instead of the Words list.
- **Library filters** sit in a bottom sheet (lesson only when the course
  has more than one), shown as removable chips. "Study state" can be not
  started, learning, in review, mastered, paused or leeches.
- **Pausing a card** in the word screen suspends it and keeps its schedule;
  switching it back on resumes where it was (overdue cards come first).
- **Sound lab** trials use every pair once in random order before any
  repeats, logged as `soundlab` sessions with card-less attempts, so they
  never reach FSRS. The alphabet speller ignores spaces and hyphens and
  refuses characters without a German letter name.

## My cards and polish (M7)

- **User cards are content JSON** in `user_items`, read by the same parser
  as the bundled content, with `topicIds: ["my_cards"]` and
  `userMade: true` (nouns). Ids are `user-<uuid>`; editing keeps the id,
  so the schedule survives.
- **User cards are introduced first**: the learner added them to learn
  them now, so new-item selection starts with `my_cards` and then follows
  the course order. The daily new-item cap still applies.
- **Validation in the form:** an article (or "plural only"), a capitalised
  noun (a typed article is stripped), a capitalised plural if given, the
  English, and an example in both languages or neither. A noun that
  already exists with the same gender (course or own) is refused. The
  plural pattern chip is derived from singular and plural.
- **Deleting a user card** removes it from the curriculum; its study
  cards are paused as orphans, so the answers stay in the statistics.
- **Reset progress keeps user cards**; importing a backup replaces them
  with the backup's cards.
- **Accessibility is tested, not assumed.** `test/app/accessibility_test.dart`
  walks every screen (tabs, settings, topic, guide, word, tables, Sound lab,
  card form, a live exercise and its feedback) in light and dark themes and
  at 1.6× text, and checks Flutter's Android guidelines: 48 dp tap
  targets, labelled tap targets and text contrast. It found the feedback
  panel's button row overflowing when "Rule" and "I knew it" both show; the
  secondary buttons now wrap while Continue keeps its place.

## Optimisation pass (docs/WORKPLAN.md)

- **SessionBloc handles every event in one sequential queue (W1, bug
  fix).** Each `on<E>` had its own `sequential()` transformer, which only
  orders events of the same type. "Continue" still saving the answer when
  "Finish" arrived let both handlers write, so the answer was logged
  twice and counted twice in the summary. One `on<SessionEvent>` handler
  with a `switch` and one `sequential()` transformer queues all events.
  Test first: `test/features/practice/session_concurrency_test.dart`
  (gated repository holds a save open, sends the second event).
- **Durations use `Stopwatch`, timestamps use the injected `Clock`
  (W5).** Response time in the session page was the difference of two
  `DateTime.now()` calls, which jumps with a wall-clock change; it is now a
  `Stopwatch`. The word page's "due in" read `DateTime.now()` directly; it
  now takes `now` from the cubit's `Clock`, so tests control it. No
  `DateTime.now()` remains in `lib/` outside `core/time`.
- **Tests close their database.** `setUpApp` closes the previous test's
  in-memory database before opening the next; drift's "created
  AppDatabase multiple times" warnings went from 40 to 0 (backup tests
  open two on purpose and say so).
- **Startup (W4).** Settings and content load in parallel; content files
  are read in parallel on the UI isolate (the asset bundle needs it) and
  decoded + parsed in `Isolate.run` (a static function, so the closure
  never captures the asset bundle). The orphan scan reads distinct item
  ids instead of every card and only queries cards when something is
  orphaned. It stays before the first frame: an orphaned card must not
  reach Today or a session.
- **Statistics are aggregated in SQL (W2).** Progress and Today used to
  read every attempt of the last 30–90 days (about 9k rows after a year)
  and count in Dart; the row mapping blocked the UI isolate for 18 ms.
  The repository now answers the questions directly: attempts per local
  day (`GROUP BY date(reviewed_at, 'localtime')`), true retention (a
  `COUNT` with filters), the median pace and a median pace per item
  (window functions). The domain keeps the policy (at least two answers,
  top ten, slowest first). The filters (first attempts, 0 < ms < 120 s,
  cards in Review) moved into SQL, so their tests moved to the
  repository level with the same data and expectations. Selecting fewer
  columns was tried first and measured slower: drift's cost is per row.
  SQLite's `localtime` and Dart's `toLocal()` were checked to agree on
  the emulator in four time zones, including +5:30 and +5:45.
- **Hidden screens reload when shown, not on every change (W3).** The
  tab shell keeps all four tabs alive, and every one reloaded the moment
  a session finished: about 15 ms of UI-isolate work in one burst on the
  Mac, more on a phone, right when the summary animates in. A screen
  now reports whether it is shown (`ReloadWhenShown`, from `TickerMode`,
  which the tab shell turns off for inactive tabs and the navigator for
  covered pages); while hidden, a change only marks it stale, and it
  reloads once when shown. A screen that never reports reloads at once,
  as before. Test: `test/app/tab_reload_test.dart` (fails without the
  change: the hidden Progress tab reloaded on every notification).
- **Release signing with a debug fallback (W7).** `android/key.properties`
  (gitignored) selects the release key; without it the release build is
  signed with the local debug key, so a fresh clone still builds. The
  keystore is Yavor's to create (`keytool` recipe in HANDOFF); moving
  the phone to it needs one backup → uninstall → install → import.
- **Release builds are obfuscated with split debug info.** −1.4 MB. The
  stored enum names are safe: `Enum.name` is language-defined, and the
  Flutter docs confirm enums are not obfuscated. The only `runtimeType`
  text on screen is the debug-only content statistics page.
- **The card form asks before discarding (Phase 6, bug fix).** Back (the
  gesture, the button or the app bar arrow) closed "My card" and threw
  away whatever was typed. The page now compares the form with how it
  opened; when something changed, Back asks "Discard this card?" (Keep
  editing / Discard). Typing and deleting again counts as unchanged.
  Test first: `library_flow_test.dart`.
- **Pushed pages end above the system navigation bar (Phase 6,
  edge to edge).** With targetSdk 36 the app draws behind the system
  bars. Pages pushed over the tabs (Settings, About, Tables, Sound lab,
  the word page, two debug pages) used scroll views with their own
  padding, and Flutter adds the bar's inset only when a scroll view has
  none: on the emulator with 3-button navigation, the last Settings row
  and the last alphabet row sat under the bar. `withBottomInset(context)`
  (`core/widgets/system_insets.dart`) adds it, so content still scrolls
  behind the bar but ends above it. The tabs, the session (in a
  SafeArea), the card form and both bottom sheets were already right.
  Test: `test/app/edge_to_edge_test.dart` (48 dp bar; fails without the
  fix for Settings, the word page and the alphabet).
- **Chart labels get the space they need (Phase 6, large text).** The
  Progress bar charts reserved a fixed 22 px under the bars and 32 px
  beside them. Date labels need 16 px at 1.0× (so they lost 2 px on every
  phone) and 32 px at 2.0× (cut in half on the emulator). The reserved
  space is now measured from the widest label at the user's text size,
  plus fl_chart's 8 px gap; the side keeps at least its old 32 px. Test:
  the label's needed height vs. its box, with the real font, at 1× and 2×.

## GitHub setup (2026-10-02)

- **Free plan, private repo, by choice.** Yavor keeps the repository
  private and stays on GitHub Free. Consequences, from GitHub's docs
  (read 2026-10-02):
  - rulesets and branch protection need Pro on private repos;
  - code scanning and secret scanning need an organization with paid
    add-ons;
  - issue types and issue fields are organization-only.

  So `main` cannot be protected. Instead:
  - every gate runs in CI and in local hooks (`tool/githooks/`);
  - every push to `main` is rated afterwards (**Commit rating**);
  - secrets are scanned by gitleaks;
  - dependencies are scanned by OSV-Scanner plus Dependabot alerts;
  - issue "types" are `type:` labels.

  CodeQL would not cover Dart anyway.
- **Merges:** squash only, PR title and body become the commit, branches
  are deleted after merging, and "update branch" is offered. GitHub's
  auto-merge needs branch protection, so Dependabot's patch group is
  merged by a workflow that waits for every check
  (`dependabot-automerge.yml`).
- **Actions:**
  - GitHub-owned actions plus an allow-list of six publishers, every
    one pinned to a full commit SHA (the repository setting enforces
    pinning, also for actions nested inside composite actions);
  - Flutter is installed by a local action
    (`.github/actions/setup-flutter`), because `subosito/flutter-action`
    uses `actions/cache` by tag inside and the pinning policy blocks it;
  - the default token is read-only, and write scopes are granted per job;
  - `ci-ok` aggregates the path-filtered jobs, so a skipped job is not a
    failure;
  - a new third-party action must be added to the allow-list (Settings →
    Actions) or its run fails.
- **Commit style:** "Area: what changed", hard limit 80 characters, with a
  warning past 72 or without an area. Checked against all 47 earlier
  subjects: none is rejected. The area groups the release notes.
- **Releases:** tags `vX.Y.Z` from `tool/release.sh`, which also attaches
  the APK signed on the Mac (and its SHA-256) to the GitHub release. CI never signs:
  Yavor's upload key stays on his Mac, and the CI release check uses the
  runner's debug key only to measure permissions, alignment and size
  (budget `APK_BUDGET_MB` = 24.0 in `ci.yml`; the audio work raises it).
- **AI review:** Claude Code Action with Yavor's subscription token
  (`CLAUDE_CODE_OAUTH_TOKEN`, from `claude setup-token`) instead of an API
  key, so there is no per-token bill. It uses the workflow `GITHUB_TOKEN`,
  so no GitHub App needs installing. The workflows skip when the secret is
  missing.
- **`workflow_run` triggers** (commit rating, Dependabot auto-merge):
  zizmor flags them as dangerous, because they run with a write token
  after another workflow. Both are inline-ignored with a reason:
  - the rating fires only for pushes to `main`, so it checks out `main`
    itself, never PR code;
  - the auto-merge never checks out code, and the branch name reaches its
    script only through an environment variable.

  The rating runs after CI whatever CI's result, because a push that broke
  CI is the one most worth reviewing. `claude-code-action` refuses `push`
  events, which is why the rating needs this trigger at all.

## Bundled audio, optional (2026-10-03)

- **Phone voice stays the default; "Stufe voices" is an option.** Yavor
  rated the blind listening page, and Qwen3-TTS won (Correct 3.8 / Natural
  3.8 for the male voice; sentences 5.0). He still judged it not
  substantially better than a phone voice and wanted to keep room for a
  more online app, so it ships switched off.
  - Settings → Speech → Voice selects it. `Settings.speechSource` is
    `phone` by default.
  - The routing lives in `SpeechAvailabilityCubit`, behind a small domain
    interface (`BundledSpeech`), and the callers did not change.
  - Details are in `docs/TTS_DECISION.md` → Implementation.
- **Two voices instead of four** (size): Jonas speaks everything, and Lena
  is added only for minimal pairs and letter names.
- **`just_audio`** plays the clips: +0.71 MB, its own Ogg/Opus pipeline
  on every supported Android, pitch-preserving speed, no permissions
  (`docs/TTS_RESEARCH.md` → Playback packages).
- **The audio is committed to git** (Ogg Opus, a few MB), so a fresh clone
  builds without a 13 GB model download. `tool/tts/cache.json` records
  what was rendered, so `render.sh` only renders what is new.
- **The APK grows even when the option is off.** The clips are always in
  the APK. If that becomes a problem: drop Lena, go to Opus 16 kbps, or
  move the clips into a downloadable pack.
- **English titles are not speech.** `ContentItem.hasGermanSpeech` is false
  for gender rules and sequences. The word page hides its speaker buttons
  for them, and a sequence intro no longer autoplays.

## Release build: stripping and crash traces (2026-10-04, #20)

- **The shipped Dart code never contained DWARF.** gen_snapshot writes
  `app.so` (11.85 MB) with `.debug_*`, `.symtab` and readable names such as
  `SessionBloc._record`, and warns about it. For Android, Flutter leaves
  stripping to AGP: `stripReleaseDebugSymbols` (NDK `llvm-strip`) cuts it
  to 7.73 MB before packaging. The `libapp.so` in v1.1.0's APK has none of
  those sections and no readable app names, with the same build ID.
- **`--extra-gen-snapshot-options=--strip` is adopted anyway.** The APK,
  `libapp.so` and the split debug info are byte-identical with and without
  it (27,590,235 B). It silences the misleading warning, which already
  cost an issue, and still strips if AGP ever can't (no NDK on a machine).
  It is in `tool/release.sh`, CI, README and HANDOFF.
- **The real guard is a gate.** `tool/ci/check_release_apk.sh` reads the
  section names of `libapp.so` and fails on `.debug_*`, `.symtab` or
  `.strtab`. It was checked against an APK with the unstripped library.
- **Crash traces still translate, but not with `flutter symbolize`.** A
  throwaway probe app built with these flags crashed on the emulator. Its
  trace translated to file and line with the split debug info, through
  `native_stack_traces` 0.7.0 (`decode translate`). Flutter 3.47.5's
  `flutter symbolize` bundles 0.6.1, which looks for
  `_kDartIsolateSnapshotInstructions`. Dart now names the section
  `_kDartSnapshotText`, so it fails with "Cannot locate isolate
  instructions section". Recheck on the next Flutter upgrade (as with
  `flutter_tts`, #18) and go back to `flutter symbolize` once it works.

## Per-screen benchmark (2026-10-04, #11)

- **Benchmarks are their own app.** `-P stufe-perf=true` adds the
  application ID suffix `.perf`, and `tool/perf_frames.py` and
  `tool/perf_screens.py` always build with it. Since the phone moved to
  the release key, a debug-signed profile build could no longer install
  over Stufe. Before that, a benchmark replaced the app until it was
  reinstalled. Now Stufe is never replaced, whatever key signs the
  benchmark. HyperOS asks once on the phone before it installs a new
  package over adb.
- **One build number for every checkout** (`--build-number=999999`), so
  the older commit installs over a newer benchmark build without a
  downgrade or an uninstall.
- **"Visible" comes from the engine, not from polling.** The test polls
  between frames and never forces one (`benchmarkLive`), then takes the
  raster end of the first frame that contained the content from
  `FrameTiming`. `Timeline.now` and `FrameTiming` use the same monotonic
  clock: in every run, each step found exactly the frame it expected.
- **The old commit runs the same benchmark.** The scenario, seed, test and
  driver compile unchanged at `7adb8dd`; only its Gradle file got the same
  suffix switch, in a throwaway worktree.
- **Content means ready, not just routed:** the screen's marker is built
  and no indeterminate spinner is on screen. Mastery rings are
  determinate and don't count.

## flutter_tts and built-in Kotlin (2026-10-06, #18)

- **Keep `flutter_tts` 4.2.5 for now.** It is still the latest release
  (2026-01-05) and still applies `kotlin-android`. Flutter 3.47.5 only
  warns about it, and the migration guide gives no version that will
  reject it. Flutter 3.47.6 is a patch release, and a patch won't remove
  the support. The phone voice is the default, so the package stays
  (`docs/TTS_DECISION.md`).
- **Upstream has the fix but hasn't merged it.** Issues #636, #644–#647
  and PRs #643, #656 and #658 are open on `dlutton/flutter_tts`.
  [#656](https://github.com/dlutton/flutter_tts/pull/656) is the smallest
  (heyteacher, commit `fbf16e8e09`, mergeable): it drops
  `apply plugin: 'kotlin-android'` and moves `jvmTarget` into
  `kotlin { compilerOptions { … } }`. Nothing else changes.
- **When a Flutter upgrade rejects the plugin**, first check for a new
  `flutter_tts` release. If there is none, pin the PR commit (a SHA, not a
  branch) and record it here:

  ```yaml
  dependency_overrides:
    flutter_tts:
      git:
        url: https://github.com/heyteacher/flutter_tts.git
        ref: fbf16e8e09   # full SHA when applied; PR dlutton/flutter_tts#656
  ```

  Then run the speech tests and the phone-voice check (Settings → Voice
  preview) on the emulator. Drop the override once a release ships the
  migration.

## The accusative (2026-10-06, #14)

- **Every noun with an accusative sentence gets an accusative card,
  masculine or not.** HANDOFF planned the facet for masculine nouns, with
  feminine and neuter traps. Here the traps are cards of their own (*die
  Jacke* stays *die Jacke*): each card practises its own noun, so a
  wrong answer never lowers another noun's schedule. 31 nouns, 19 of them
  masculine. Card ids are strings, so no schema change.
- **A separate bank, `caseSentences`, not `sentences`.** The sentence bank
  feeds translation and noun exercises that run before the learner has
  met the accusative. The 35 case sentences reach only E28.
- **The topic `case_accusative` holds its nouns** (they carry the topic id),
  so the Learn tab, mastery rings and blocked topic sessions work
  unchanged. It comes last in Unit 1.
- **Unlock:** the accusative guide is opened and the noun's article card
  is in Review. A topic session of the accusative unlocks it straight
  away, as the gender-rule topics do. The session also adds four
  ungraded E28 sentences (three masculine, one trap).
- **A new type, E28 "Accusative article",** instead of bending E07 or E04:
  the gap is the article in front of the object, and the hint shows the
  subject form, *(der Mond)*. First sight is a choice between every form
  of the article family (der/den/die/das, ein/einen/eine,
  kein/keinen/keine), so the options never give the answer away. After
  that it is typed, then mixed with spot-the-error.
- **Feedback names the case.** The subject form on a masculine object:
  "Masculine object: der → den." The masculine object form on a trap:
  "Only masculine changes: die Jacke stays die Jacke." An article of
  another gender also brings the noun's article card forward. A hint on
  the typed article caps the rating at Hard.
- **Error-bank entries carry `"grammar": "accusative"`.** E16 for a
  noun's article card never shows them, and the accusative card shows
  only them. The brief-coverage test still counts the brief's 28.
- **Kept out:** weak nouns (*den Jungen, den Studenten, den Namen*), which
  the integrity test rejects; possessives (*meinen*); the accusative
  pronouns (*mich, dich, ihn*); prepositions that take the accusative.
- **Audio:** the 42 new sentences have no Stufe-voice clips yet (the
  render models are not on this Mac). They play with the phone voice and
  are listed in `tool/tts/pending.txt` (not rendered yet), which the next
  `tool/tts/render.sh` rewrites.

## The Perfekt (2026-10-06, #15)

- **A Perfekt card for every verb with principal parts:** the 24 from the
  handouts, plus 17 whose parts are unambiguous (lernen → gelernt,
  laufen → ist gelaufen, sein → ist gewesen …). 41 verbs in all.
  *stehen*, *schwimmen* and *bummeln* stay out: their auxiliary depends on
  region (*ist gestanden* in the south) or meaning (*ist gebummelt*,
  *hat gebummelt*). The meaning-only verbs (möchten, müssen) and transfer
  verbs have none.
- **E29 asks for one person and one verb:** *ich · lernen* → *habe* +
  *gelernt*, in the two-field answer of E13/E24. No sentences, so no new
  German beyond the error bank; the auxiliary forms come from the
  course's own haben and sein tables. First sight is a choice between the
  two auxiliaries for that person (*hast / bist*), with the participle
  shown.
- **Grading:** the auxiliary must be exact; the Partizip II may have a
  typo (Almost). Each part has its own reason. Auxiliary: "fahren takes
  sein: movement to a place." Participle, worked out from the infinitive:
  regular ge-…-t / ge-…-et, no ge- after an unstressed prefix, mixed
  (*gekannt*), strong (-en).
- **Unlock and topic:** like the accusative. The `perfekt` topic's guide
  plus the present table in Review, or the topic's own session. The topic
  holds its verbs but is not a "verb topic": its session does not
  eagerly unlock the present table. It adds four ungraded E29s, one of
  them a sein verb.
- **Error entries** carry `"grammar": "perfekt"` and appear only on the
  Perfekt card. The present-tense E16 never shows them.
- **Kept out:** separable verbs (*ich habe eingekauft*), -ieren verbs, the
  Präteritum (it is shown on the word page only), word order in longer
  sentences.

## E28 and E29 on screen (2026-10-06)

- **Checked with the real fonts and theme on the emulator:**
  `integration_test/grammar_views_test.dart` screenshots both exercises
  (choice and typed) in light and dark, at 1.6× text and answered. Nothing
  overflowed or clipped. The widget harness's view resize stalls the first
  frame on a device, so that test builds its own provider tree.
- **Cubits no longer emit after close.** The grammar frame benchmark found
  it: the Learn page reloads the course when a topic is left, and the
  topic page's own `CourseCubit` closes when the page is popped. A load
  that finished after that threw "Cannot emit new states after calling
  close". Course, Today, Sound lab and My card now return early when
  closed, as Library, Word page and Progress already did; the regression
  test closes Course and Today mid-load.

## Accusative pronouns (2026-10-06)

- **The nine pronoun items get an accusative card too** (ich → mich,
  er → ihn; sie, es and Sie stay), two sentences each, and join the
  `case_accusative` topic. The guide gains an object-pronoun table. The
  card unlocks like the nouns', keyed on the pronoun's production card
  instead of an article.
- **Still E28**, renamed from "Accusative article" to "Accusative (den,
  einen, mich)"; the stored code is unchanged. A pronoun is its own
  exercise class (`AccusativePronounExercise`) sharing the view through
  `AccusativeGap`, so the noun path did not change.
- **Choice options:** the object form, the subject form and other object
  pronouns, three in alphabetical order, so the position gives nothing
  away.
- **Capitals count only for sie/Sie.** *Mich* for *mich* is fine, but *Sie*
  for "she" is wrong ("Capital Sie is the formal you; here it is sie."),
  and *sie* for the formal you is wrong too. The sweep test caught that a
  case-blind check had accepted *Sie* for *sie*.
- **The topic session** now adds two masculine nouns, one trap and one
  pronoun.
- **Kept out:** dative pronouns (*mir, dir*), *einen* as a pronoun, and
  error-bank entries for pronouns.

## Backup off the UI isolate (2026-10-06)

- **Export:** `BackupRepository.exportText` reads every table and encodes
  the JSON inside `computeWithDatabase`, a short-lived isolate with its own
  handle on the same database. Only the finished text comes back
  (`Isolate.exit` hands it over without a copy).
- **Import:** `ReadBackup` decodes with `Isolate.run` for the preview.
  `RestoreBackup` now takes the file's text, not the parsed document, and
  decodes, validates and inserts inside `computeWithDatabase`. Sending the
  parsed rows back would have meant copying ~40k maps on the UI isolate,
  while a string copies cheaply. The cubit keeps the previewed text until
  the learner confirms.
- Same behaviour as before: a damaged row still changes nothing, and due
  dates come back exactly (backup tests, plus the emulator round trip with
  the app's `driftDatabase`).

## Today redesign (2026-10-06, `docs/TODAY_DECISION.md`)

Yavor approved the concept "the page and the step", the amended R10
(Variant W: a weekly rhythm against chosen days, and a page count that
only grows) and `quick_actions`, and left the reminder and the default
weekly target to judgement. Calls made while building it:

- **The budget uses the last 30 studied days, not calendar days.** The
  decision said "the last 30 local days"; after a 30-day break that
  would have fallen back to the default 40 and forgotten the learner's
  usual day. Changed in the decision too.
- **Pace is per screen, not per answer.** `sessions.items_done` counts
  answers (re-asks included) but not intro cards, so a session's wall
  time is divided by answers plus the items introduced during it (from
  `item_intros`). A new item is two screens (intro + first retrieval,
  verified in `SessionBuilder.introSet`); wrong answers come back once.
  The estimate is within 25% of a real session in
  `today_acceptance_test.dart`.
- **"Finished" needs practice today**; a day with nothing due and no
  answers is "Nothing is due today", never "done".
- **Tomorrow's line is a catch-up when tomorrow will be one.** If more
  than twice the budget falls due by the end of tomorrow, the finished
  state says "Tomorrow: 80 of the 1754 reviews due by then." instead of
  minutes for a session that won't happen. The renderer caught it.
- **"Almost all of it is still there"** for a recall of 10 in 10: "about
  10 in 10" read oddly.
- **No time when practice was under a minute** in the finished stats,
  rather than rounding up to "1 minute".
- **Primary button by key** (`TodayPage.primaryKey`): every app test and
  scenario found Today's button by its old text; they now use the key,
  so copy changes don't break them.
- **The plan lines, the week and the course step are TalkBack nodes of
  their own** (`Semantics(container: true)`); without it their labels
  merged into the parent and TalkBack read them run together.
- **Past studied days are cached** in `StudyRepositoryImpl`, keyed by
  the local day and the row counts before today (a 0.1 ms query that
  any import or reset changes). The uncached query converted every
  attempt to local time: 8.7 ms and growing every year. Today's five
  single-row numbers are one query (`todayCounts`). See PERF_LOG →
  Today redesign.
- **Mean recall only when welcoming back** (1.4 ms over a year's Review
  cards otherwise spent on every load).
- **New session kinds** `catchup` and `weak` (names are stored: added,
  never renamed). An older app that imports a newer backup containing
  them would fail in `SessionKind.values.byName`; not handled, since
  backups only move forward.
- **`quick_actions` 1.1.1** (flutter.dev, BSD-3-Clause; platform
  packages `quick_actions_android` 1.0.33, `quick_actions_ios` 1.2.5,
  `quick_actions_platform_interface` 1.1.0): one launcher shortcut, "Just
  5 minutes", sized to five minutes at the learner's pace
  (`QuickLimit`). No permission; the release manifest still has no
  INTERNET (checked). APK size in PERF_LOG. The icon is a vector drawable
  (`ic_shortcut_five.xml`) in the token colours.
- **Reminders are one-shots with real numbers.** Up to seven, at the
  learner's time, each saying what will be due ("18 reviews ready. About
  4 minutes.", or the catch-up share, or "New material is ready"), none
  on a day with nothing to do or already studied. Rescheduled at start,
  on a settings change or import, and after every session
  (`ProgressChanges`), by `RefreshReminders`. A week without the app
  means no more reminders. The old daily repeating alarm (id 1) is
  cancelled with the rest.
- **The reminder offer** uses the Settings toggle
  (`ReminderTiles.setEnabled`), so the permission prompt and its refusal
  message are the same as in Settings.
- **Settings → Days a week** (3–7, default 5) sits under "New items per
  day".
- **Content 1.4.0:** `todaySurface` (weekday, month and greeting ids) and
  a `newNoun` per topic in `course.json`; see CONTENT_GUIDE.
- **Not built** (the decision rejected or deferred them): a sentence of
  the day, answering on Today, a home-screen widget, vacation mode,
  streaks of any kind.
- **The shortcut icon needs a keep rule.** On the emulator the release
  build registered the shortcut without its icon: resource shrinking
  removed `ic_shortcut_five`, which only Dart names.
  `res/raw/keep.xml` keeps it (as the `quick_actions` docs advise).
  Checked with `dumpsys shortcut` (flags gain `Ic-r`) and a cold start
  through the shortcut's intent, which opens a quick session.

## Today: the same app bar as every tab (2026-10-07)

- The redesigned Today put a small muted "Page 1" where every other tab
  shows its name, which read as a stray label. Today now has the tabs'
  app bar ("Today", the settings gear on the right), and the page number
  moved under the date: "Page 1 · Hello." (the number alone at large
  text). The notebook idea and the count stay; `docs/TODAY_DECISION.md`
  is updated. TalkBack reads the app bar first, as on the other tabs.

## Today's contrast check in the test font (2026-10-23)

- CI had failed since `84f3cb2`: the contrast guideline on the Today
  states found 1.49 (dark) and 1.89 (light). The guideline counts exact
  pixel colours around each text, and `today_page_test.dart` loads the
  real fonts, which macOS and Linux anti-alias differently; on Linux the
  rule line or an edge shade won the count over the ink. The guideline
  checks moved to `today_page_a11y_test.dart`, which uses the test font
  like `test/app/accessibility_test.dart`; the overflow tests keep the
  real fonts. The states are shared in `today_page_fixtures.dart`.

## Accounts, sync and Stufe Studio (2026-10-23, `docs/CLOUD_DECISION.md`)

- **Deviates from BRIEF §1.1–§1.3, §1.7, §6.1 and the §13 offline
  check** (amended there). The brief said zero accounts, no backend and
  no `INTERNET` in release. Yavor decided against it: at least 100
  testers (school classes, the German teachers, friends) use more than
  one device, and from his experience the НОИТ commission scores a
  login, user roles and a product that could earn money above an app
  with no accounts.
- **Offline-first stays.** Accounts are optional; every screen works
  without a network; Drift stays the source of truth and the server is a
  copy. The JSON backup keeps working without an account.
- **Supabase Cloud**, free plan, EU region: Postgres fits the nine Drift
  tables, and it has sign-in, row-level security, storage and server
  functions. Pro ($25/month) only if a limit is hit or for the НОИТ
  months. A daily ping keeps the free project from pausing.
- **Not Firebase** (document store, Cloud Storage needs Blaze since
  2026-02-03, APK size). **Not the ZimaBlade as the server**: home power
  and internet cannot be trusted for the НОИТ availability window, and
  it cannot run the audio pipeline. It takes nightly backups and monthly
  restore tests instead.
- **Roles:** learner, reviewer (German teachers), admin (Yavor), each
  with a НОИТ test account.
- **Content changes:** ids are never reused; a removed item is retired,
  never deleted; an answer change raises the item's `rev` and sends its
  cards back to relearning with their history; renames go through a
  `redirects` map. The validator checks each new version against the
  last published one. Full rules in `docs/CLOUD_DECISION.md` and
  `docs/CONTENT_GUIDE.md` §7.
- **The no-INTERNET gates stay until phase C2**, which updates them
  together: `tool/ci/check_release_apk.sh`, the manifest comment, the PR
  template, the feature issue template, the review prompts in
  `.github/workflows/claude-review.yml` and `commit-rating.yml`, and the
  About → Privacy text.

## Docs brought in line with the cloud plan (2026-10-26)

- **Why.** Since 2026-10-23 the cloud plan is the main line of work, but
  WORKPLAN, HANDOFF and the README still opened with the finished
  optimisation pass, "next steps" that were done, and the audio as
  "pending the listening test". A new contributor joined on 2026-10-25,
  and the НОИТ jury reads these files.
- **Archived, not deleted** (`docs/archive/`): the three finished
  prompts (`OPUS_PROMPT.md`, `TTS_RESEARCH_PROMPT.md`,
  `TTS_IMPLEMENTATION_PROMPT.md`) and the task tables of every plan before
  the cloud plan. They are the record of how the app was built.
- **WORKPLAN** now holds only current work: where things stand, one
  milestone table (the GitHub milestones and the НОИТ dates merged; the
  feature freeze is a date, not a milestone), the cloud plan, the open
  items carried over from earlier plans (#7, #9, #10, #13, the 319
  unrendered strings, release 1.2.0, the tap-to-sound latency, the Today
  comparison) and the decisions waiting for Yavor (licence, jury access,
  Viktor's role).
- **HANDOFF** opens with a map of which doc answers which question and a
  dated status; the operational sections (build, signing, phone safety,
  code map, gotchas) are kept. Its finished "next steps", including the
  accusative plan, are dropped: that work is in this file.
- **Kept as they are:** this file, `BRIEF.md` (a status note at the top
  says how it was amended), `RESEARCH.md`, `PERF_LOG.md`, `VERSIONS.md`,
  the Today and audio decision and research files, and the onboarding.
  The test count is the one measured for this change: 643 pass, 4
  skipped, `7289478`, Mac.

## Viktor Devanathan joins as co-author (2026-10-27)

- **Who and role.** Viktor Devanathan (GitHub `viktord977`) joined the
  project on 2026-10-25 and is the second student author for НОИТ
  2026/27; the regulation allows up to two per project. His details go
  into the idea registration (~09.12.2026) and the declarations
  (annexes 2–4). This settles the open item "Viktor's НОИТ role" from
  2026-10-26.
- **Access.** Write access to `YYN192/german` as a collaborator
  (checked 2026-10-27): push, branches, issues and PRs, but not settings
  or secrets. He works on branches and pull requests that Yavor (or the
  Claude review) approves. Yavor adds him to the "Stufe" board as a
  Writer by hand (Projects → Stufe → Settings → Manage access).
- **`@claude` stays Yavor's.** `.github/workflows/claude.yml` still
  answers only the repository owner, because it runs on Yavor's
  subscription (`CLAUDE_CODE_OAUTH_TOKEN`). Claude review runs on every
  non-draft PR, his included. He uses his own Claude plan for his
  sessions.
- **What stays Yavor's:** releases (`tool/release.sh`) and pushes to
  `main`, the signing keys, the phone, the Supabase and Google Play
  admin, and the repository settings.
- **Protecting `main`.** The Free plan cannot protect a branch of a
  private repository, so the protection is the review rule and
  `.claude/hooks/guard.py`. A ruleset on `main` (PR and `CI result`
  required, no force pushes) needs GitHub Pro.
- **New label** `needs-viktor`, for work only he can do.

## Unit tests: one behaviour each, I/O isolated (2026-10-27)

- **Why.** On 2026-10-26 Yavor set a unit-test standard: one unit per
  test with its I/O replaced, Arrange-Act-Assert, one behaviour per test,
  fast and deterministic, edge cases covered. Many tests checked several
  behaviours at once, and many "unit" tests started the whole app
  (`setUpApp`), so a failure did not say which behaviour broke.
- **Where tests live now.**
  - `test/features`, `test/core`, `test/db`: unit tests and widget tests.
  - `test/integration/` (new): tests that start the whole app or drive a
    full session (session bloc, concurrency, leech flow, topic sessions,
    Today/Course/Progress cubits, word detail, Sound lab, own cards,
    reminders, Today acceptance, the 30-day SRS simulation). They are
    kept as they were; they are integration tests, not unit tests.
  - `test/content/exercise_coverage_test.dart` (new): the sweeps over
    every item, card, stage and topic from the generator and grammar
    tests. They check content, so they run with the other content tests.
- **One behaviour per test.** Tests with two inputs or two outcomes were
  split, or became one test per case. Several `expect`s on one result (the
  fields of one plan or evaluation) still count as one behaviour; a
  matcher like `isA<Wrong>().having(...)` joins a verdict and its reason.
- **Isolation.** The SRS use cases and `SettingsCubit` now run against a
  mocktail repository; FSRS, the unlocker and the curriculum stay real
  because they are pure. Repository tests (`study_repository_impl_test`,
  `progress_queries_test`, `today_repository_test`) run their SQL on an
  in-memory database instead of through `setUpApp`. An in-memory database
  is accepted as the fake for SQL, since the SQL is what they test.
- **Names.** The project style `Given …, when …, then …` is kept, not
  the `testShouldX` style of the general guide.
- **Found on the way.** A session-builder test was named "no more than 3
  of a type in a row" but did not check it; it now does, and it passes.
  A few edge cases were added: empty settings map, wrong-typed setting,
  retention with no reviews, a query with no match, no accepted answers
  for speech, an empty backup object, a whitespace-only audio key and
  failed saves and reads.
- **Measured** (Mac, branch `test/unit-test-design` before commit,
  `flutter test --reporter json`): 986 pass and 4 skipped (benchmarks),
  up from 643 and 4. The 701 unit tests take a median of 2 ms each, the
  slowest 144 ms (the first in-memory database of its file). The whole
  suite took 15.5 s wall time, against 12.6 s before; the time summed
  over tests in `test/features` fell from 23.3 s to 13.9 s.

## Streak and XP (2026-12-01)

- **Decided by Yavor** on 2026-12-01, when he asked for research on
  addictive app design and an overhaul of the UI. It reverses part of
  R10 (2026-10-06), which banned consecutive-day streaks and XP for the
  reasons in `docs/TODAY_RESEARCH.md` §4 and §7.
- **What is added.** A streak: the days in a row that count (a finished
  session or at least 10 answers, the same rule as the week and the
  page). One day without practice in each Monday–Sunday week is forgiven
  automatically. XP: 10 for a first attempt that is right, 5 for almost,
  2 for wrong; retries and repeats earn 0.
- **How the research shaped it.** The forgiven rest day follows Lally
  et al. (2010): one miss doesn't harm the habit, so it should not end the
  streak. XP rewards answers, not opening the app, because
  engagement-contingent rewards undermine motivation more than
  performance feedback does (Deci et al. 1999). Leagues, hearts, gems,
  bought freezes, countdowns and guilt wording stay banned, and the
  reminders never mention the streak.
- **No schema change.** Both are computed from `review_logs` and the
  existing studied days, so backups and sync need nothing new.
- **Evidence for the jury.** The research table is in `docs/RESEARCH.md`
  → "Engagement patterns". The local comparison script
  (`tool/today_compare.py`) can check later whether the streak changed
  how often Yavor studies; no number is claimed now.

## *Hooked* applied (2026-12-01, `docs/HOOKED_ANALYSIS.md`)

- **Why.** Yavor asked for Eyal's *Hooked* to be read in full and each
  principle applied. All 27 principles are mapped in
  `docs/HOOKED_ANALYSIS.md`.
- **Added.** A tapped reminder opens a session directly (action). The
  summary shows milestones the learner reached (a reward of the self):
  today counts, 7/30/100/365 days, a new best streak, every 1,000 XP. Words
  to watch link to the memory-hook editor (an investment after the
  reward). A note after 45 minutes (of counted time since 2026-12-14, see "Session time leaves out long pauses") suggests spreading practice
  (the book's duty to notice overuse). The reminder offer says it can be
  turned off (autonomy).
- **Refused, and why.** Fake scarcity, pre-filled progress, random
  rewards, feeds, leagues and share buttons. They are deceptive or
  attention-capturing, they break R10, or they need a store link and
  network access that Stufe does not have before phase C2.
- **Performance.** The studied days before a session are read without
  awaiting at session start. The notification plugin is set up after the
  first frame and without the time-zone database. Neither was measured on
  a device.

## *Designing Interfaces* applied (2026-12-01, `docs/DESIGNING_INTERFACES_ANALYSIS.md`)

- **Why.** Yavor asked for Tidwell's *Designing Interfaces* to be read in
  full and applied. All 94 patterns and the chapter principles are mapped
  in the analysis. Most already held; six gaps were fixed.
- **No "Finish this session?" dialog.** The X and Back now end a session
  at once. Every answer is saved when it is given, so the dialog
  protected nothing. A confirmation shown every time gets clicked through
  out of habit (the book's Habituation pattern). Today's Continue resumes
  the rest.
- **Check needs an answer.** It used to silently refocus an empty field;
  now the field prompts "Type your answer" and Check is disabled until
  there is text.
- **The leech sheet is optional.** It can be swiped away. That path
  already resolved the leech without a memory hook.
- **Small additions.** "N left" beside the session bar, touch tooltips on
  the Progress charts, and a 640 dp reading width on word and topic
  pages for tablets.
- **Refused.** Autocompletion on answer fields, because it would hand
  over the answer that retrieval practice asks for (R1).

## Streak and XP: review fixes (2026-12-01, PR #44)

- **No flame.** The streak chip used a flame icon, which the amended R10
  still bans. It now uses a neutral calendar-repeat icon on Today, the
  summary and Progress.
- **Never two missed days in a row.** Forgiveness was one day per
  Monday–Sunday week, so a missed Sunday followed by a missed Monday were
  both forgiven. Now a missed day is forgiven only if the day before it
  was not; Lally et al. (2010) support forgiving one miss, not two.
- **"I knew it" earns what a wrong answer earns (2 XP).** It corrects the
  schedule after a typo, but scoring it like a correct answer (10) made
  it a way to farm XP.
- **Only total XP is read**, so the unused "XP today" figure is gone
  (`StudyRepository.xpTotal`).
- **Stale contracts marked.** BRIEF §3.1 and `docs/TODAY_DECISION.md`
  now say their streak and XP bans are superseded; the bans on flames,
  freezes, leagues, hearts and guilt copy still hold.
- **A reminder or launcher shortcut never stacks a second session** on
  one that is already open, and a failed notification-plugin start is
  retried instead of being cached.

## "Don't know" on typed answers (2026-12-01, PR #44)

- **Why.** With Check disabled until something is typed, a learner who
  could not recall the answer had to type something wrong to move on
  (raised in the PR #44 review). Yavor asked for a "Don't know" button.
- **What it does.** It sits under Check on every typed exercise and
  submits an empty answer. That grades as wrong (tested for all nine
  typed exercise types), so FSRS records a failed recall and the
  feedback shows the correct form, exactly as a wrong answer would.
- **XP.** It earns the 2 XP of a wrong first attempt: the learner did try
  to recall, and a failed retrieval followed by feedback still helps
  (R1, R11). It can't be farmed, since a correct answer earns 10.

## A vibration with each verdict (2026-12-02, PR #44)

- **What.** When an answer is checked, the phone gives a short tap: a
  light one for correct or almost, a firmer one for wrong
  (`HapticFeedback` in `session_page.dart`).
- **Why.** The verdict is felt as well as seen, at the moment of
  feedback (*Hooked*, ch. 4; Designing Interfaces, immediate feedback).
  Colour, icon and text still carry the verdict on their own, so nothing
  depends on it.
- **No setting.** Flutter's `HapticFeedback` uses Android's
  `performHapticFeedback`, which follows the system's touch-feedback
  switch, so a learner who has turned it off gets none (not checked on
  the Xiaomi). A Stufe setting would duplicate that; add one only if a
  learner asks.
- **Test.** `test/features/practice/verdict_haptics_test.dart` checks the
  firm tap for a wrong answer and the light one for a correct answer.

## UI overhaul, part 2, from the design research (2026-12-02, `docs/research/`)

- **What.** Yavor connected four books and eight web pages on interface
  design and language apps and asked for them to be read in full and
  applied. The sources, their status and every principle taken from them
  are in `docs/research/` (index, ledger, audit). The changes: Learn as
  a staircase of numbered steps with the next step marked "Next", a
  topic page with one primary action, muted icons and a better
  no-results state in Library, the article once on word pages, neutral
  section headers in Settings, sliders and switches themed from the
  tokens, and the letter hint shown once in feedback.
- **The next step, not a forced path.** Duolingo replaced free topic
  choice with a single path and reports better outcomes (DRR-24-04,
  tentative: different tests before and after). Stufe keeps every topic
  open (safe exploration, and interleaving across topics is part of the
  method, R8) and marks the step Today would start, so the next action
  is as clear as on a path. Same rule as Today: the topic of the next
  new item.
- **No mascot, candy colours or gradients.** Duolingo's "Juicy" look
  serves a product that calls itself "a fun and motivation company".
  Stufe keeps the calm notebook identity from part 1 (Refactoring UI:
  pick a personality and keep it; don't copy a competitor). Delight
  comes from short motion, the pressed-key feel and real milestones
  (R10 unchanged).
- **Colour roles.** Colours that mean something (gender, endings,
  verdicts) are used only for that meaning. The grammar "ending" purple
  had been used for Settings headers, the guides' "Try first" label and
  Library's "learning" icon; these are now muted ink or the accent.
- **Not changed.** Summary keeps its label/value table (labels are fine
  when similar values are scanned); Progress and Today are unchanged.
- **Not available.** *The Design Manual* was named but not supplied;
  videos in the Memrise and Babbel pages and the appendices of
  DRR-24-04 were not reachable. `docs/research/README.md` lists each gap.

## Tools around Claude Code (2026-12-02)

Yavor asked for the seven-tool setup from Antoine Lee's reel of
2026-11-26 (cmux, Linear MCP, Playwright MCP, an AI PR reviewer, Mobbin
MCP, fal/Higgsfield art, Claude in the cloud), with no money spent.

- **Adopted:** cmux (free, macOS), Playwright MCP (free), Linear MCP
  (free plan) at user scope on Yavor's Mac. They change no app code and
  no CI.
- **Reviewer: Greptile, not CodeRabbit.** CodeRabbit's full reviews are
  paid for private repositories; Gemini Code Assist's free GitHub app
  stopped taking consumer installs on 2026-06-18. Greptile's Starter
  plan is free (50 credits a month, one active developer), so
  `.greptile/config.json` reviews only when a PR to `main` opens, at the
  base tier. It adds to Claude review (`stufe-review`) and Yavor's
  approval; it does not replace them.
- **Not adopted: Mobbin MCP.** It needs Mobbin Pro. Design references
  stay in `docs/research/`.
- **Art: local FLUX.1-schnell instead of fal or Higgsfield.** Both are
  paid credits. FLUX.1-schnell is Apache-2.0 and runs offline on the
  Mac through `mflux` (skill `stufe-assets`). Its house style follows
  the calm notebook identity above: flat paper-cut shapes in the token
  palette, no gradients, no text in images.
- **Linear vs GitHub issues:** CONTRIBUTING.md still uses GitHub issues
  and labels; that stays until Yavor decides otherwise.
  *Amended 2026-12-02:* Yavor decided issues live in both. GitHub stays
  the record (forms, labels, `Closes #N`, the Projects board); each
  issue also has a Linear issue in team Shavi-n that links it and
  starts its title with `#N`. Greptile's GitHub app is installed.

## НОИТ 2026–2027 regulation and the noit-fixer agent (2026-12-02)

- **What:** The official 2026–2027 regulation is now in the repo as
  text (`.claude/skills/noit-grader/references/regulation-2026-27.txt`),
  and the grader's summaries cite it instead of the 2025–2026 edition.
  A new subagent, `noit-fixer`, audits the project against it, drafts
  the missing documents and lists what only Yavor can do.
- **Why:** The 2026–2027 edition adds a seventh disqualifier: the AI
  declaration (Приложение 5), with a card per AI tool, a record per
  task and the evidence files. It also fixes a minimum archive layout
  (README, LICENSE, CHANGELOG, src/, tests/, docs/…).
- **Deviation:** None from the brief. The repo keeps Flutter's `lib/`
  and `test/`; the archive maps them to `src/` and `tests/`. The agent
  does not add a GPL-3.0 `LICENSE` until Yavor approves it.
- *Amended 2026-12-02:* Yavor approved GPL-3.0 for the repository.
  `LICENSE` holds the unmodified text from
  https://www.gnu.org/licenses/gpl-3.0.txt (674 lines). Viktor's
  agreement as co-author still has to be recorded (comment on the PR).
- *Amended 2026-12-02:* AI use is now logged for Приложение 5.
  `tool/ai_log/export.py` turns Claude Code session transcripts into
  `docs/noit/ai/` (prompts in `requests/`, replies and changed files in
  `outputs/`, dates, models and commits in `meta/`, index in
  `sessions.md`). A Stop hook in `.claude/settings.json` runs it after
  every turn. It keeps only sessions that changed repo files or name the
  project, so the school-assistant and device sessions that share the
  folder stay out (73 of 94 on 2026-12-02). E-mails, phones, ЕГН-like
  numbers and tokens are replaced by pattern; read the export before
  each submission. AI use outside Claude Code (claude.ai chats, other
  tools) is not captured and has to be added by hand.
- *Amended 2026-12-02:* Yavor decided Viktor Devanathan is a НОИТ
  co-author. The idea-project registration (draft in
  `docs/noit/registration.md`) lists two participants; Viktor needs his
  own edusoft profile and signs the declarations (annexes 2/3, 4, 5).
  His agreement to GPL-3.0 is still to be recorded.
- *Amended 2026-12-14:* Yavor confirmed that Viktor agrees to GPL-3.0.
  This is Yavor's statement; Viktor's own written record is still to come.

## Motion, vibration and sound (2026-12-02, `docs/research/IMPLEMENTATION_AUDIT.md` → part 3)

- **What.** Yavor asked for animation, vibration, shake and sound, using
  existing libraries where possible. Added: Android's confirm and reject
  vibrations for right and wrong answers (a light tap for "almost", a
  confirm when a session ends, a reject when the card form has errors,
  a tick per step on Settings sliders); short answer sounds, on by
  default, with Settings → Answer sounds; a wrong choice and the wrong
  part of a typed answer shake once; a right choice swells and settles;
  the XP bolt and stat-chip numbers settle when they grow; each
  exercise slides in from the right; the summary fades in line by line;
  tabs cross-fade.
- **The shake rule, questioned.** BRIEF §10 said "no bouncing" and the
  anti-patterns ban "big celebratory animations after every answer".
  The reasons behind them: practice time (a session has 100+ answers,
  so slow feedback costs reps), attention (decorative motion is
  extraneous load: the seductive-details and coherence findings in
  multimedia learning), rewards after every answer pulling attention to
  the reward (Deci, Koestner & Ryan 1999, already R10), and motion
  sensitivity (WCAG 2.1, 2.3.3 "Animation from Interactions"). A short
  shake of the *wrong answer only* fails none of these: it points at
  the error (the signalling principle: cues that direct attention to
  the relevant element help), it is over in 250 ms, before the panel is
  read, and errors followed by feedback are part of learning, not
  something to hide (Metcalfe 2017, "Learning from errors"). A
  whole-screen shake does fail them: it moves the correct answer while
  it is being read and is the kind of motion WCAG warns about. So:
  element shake yes, whole-screen shake no, still no confetti,
  particles or per-answer celebrations. The sources in this bullet are
  cited from background knowledge and were not re-read for this entry.
  BRIEF §10 is amended in place.
- **Packages (approved by Yavor 2026-12-02).** `animations` (Flutter
  team, BSD-3-Clause) for the shared-axis slide between exercises;
  `flutter_animate` (BSD-3-Clause; brings `flutter_shaders`) for the
  shake, settle and staggered entrance, wrapped in
  `lib/core/theme/motion.dart`, where each effect is skipped when the
  system's "Remove animations" is on. The tab cross-fade uses plain
  `AnimatedOpacity` in go_router's custom shell pattern, since the
  shell must keep every tab alive.
- **No haptics package.** Flutter 3.47's `HapticFeedback.successNotification`
  and `errorNotification` map to Android's `CONFIRM` and `REJECT`
  through `performHapticFeedback`: they follow the phone's own
  touch-feedback setting and need no permission. `haptic_feedback`
  0.9.0+2 was checked and rejected: it adds the `VIBRATE` permission
  and drives the vibrator directly, around that setting. Limit:
  phones below Android 11 (API 30) feel nothing for right and wrong
  answers; "almost" and the slider ticks still work there.
- **Sounds made, not downloaded.** Kenney's and Google's interface sound
  packs sit behind a download page that needs a browser, so
  `tool/make_ui_sounds.py` synthesises four soft mallet tones (9–24 KB
  each, own work). They play through `just_audio` without taking audio
  focus, so they mix with the spoken answer instead of pausing it.
  Replacing the WAVs changes them.
- **Tests.** `flutter_animate` starts every effect with a zero-length
  timer, so widget tests that end on a fresh animation pump once with a
  duration (`pumpUntil` now does). New:
  `test/core/motion_test.dart` (shakes and stops; nothing moves under
  reduced motion), `test/features/settings/answer_sounds_setting_test.dart`,
  and `verdict_haptics_test.dart` now checks the confirm and reject
  vibrations and the sounds with the switch on and off.
- **Not verified:** the vibrations on a real phone (the emulator has no
  vibrator), and how the sounds sound on the Xiaomi's speaker.
- *Amended 2026-12-02:* Viktor's role is the user interface: he redoes
  the whole UI with custom assets. Yavor keeps the learning logic,
  content, architecture and cloud. Written into the registration
  annotation (part 7) and the НОИТ documentation (4.2).

## *Tapworthy* applied to the session (2026-12-02, `docs/research/STUFE_TAPWORTHY_IMPLEMENTATION_REPORT.md`)

- **What.** Josh Clark's *Tapworthy* (2010) was read in full and added
  as source S14. Five changes follow from it:
  - "Don't know" moved above the answer field, away from Check.
  - Multiple-choice options sit at the bottom of six exercise types
    (new `choices` slot in `ExerciseLayout`).
  - Continue is full width.
  - The FSRS grade buttons are 8 dp apart instead of 6.
  - Three destructive dialog buttons use the error colour.
- **Why.**
  - A slip onto "Don't know" or a neighbouring grade changes the
    schedule.
  - Options in the middle of a tall phone are a reach, and they moved
    with every prompt.
  - A right-aligned Continue favoured the right thumb.
  - The book's Rule of Thumb, its scroll rule (controls stay put) and
    its left-handed advice (full-width controls) cover all of these.
- **Deviates from:** nothing in BRIEF. It changes the layout from part 2
  of the overhaul: Continue was right-aligned, and "Don't know" sat
  under Check (from "Don't know on typed answers", 2026-12-01).
- **Not adopted:**
  - A left-handed mirror setting. Full-width controls cover both hands
    without a preference.
  - Moving the sentence-builder tiles. They belong next to the line they
    build.
- **Not verified:** one-handed use on the Xiaomi. No slip rates were
  measured.

## Enforcing the agent workflow (2026-12-03)

Yavor asked for rules that force every agent working on Stufe to use the
tools from "Tools around Claude Code". Software can force only part of
this, so `docs/AI_SYSTEM.md` names the layer behind each rule.

- **Claude Code hooks** (`.claude/hooks/contract.py`): the contract is
  printed at session start, repo edits are blocked until `stufe-session`
  has run, and paid generation tools are blocked by name. They are off in
  GitHub Actions and fail open on any error, so a hook bug cannot stop
  work or the `@claude` workflows.
- **CI for everyone:** the job "PR links" in `ci.yml`, part of `CI
  result`, needs `Closes #N` in every PR except Dependabot's (`claude[bot]` included), and `SHA-N` in Yavor's. It reads the PR body live, so a re-run after a fix sees the new text.
  Viktor is not in the Linear team (checked 2026-12-03), so his PRs get a
  warning instead of a failure until he joins.
- **No `edited` trigger.** Re-running CI when a PR body changes would
  cancel the running CI through its concurrency group and could leave a
  green `CI result` with skipped tests. After fixing a body, re-run CI.
- **Other agents** (Gemini in Antigravity, Codex, Cursor) get `AGENTS.md`
  and `GEMINI.md`, which point to `CLAUDE.md` and `AI_SYSTEM.md` instead
  of repeating them. For them only CI and the git hooks enforce anything.
- **cmux is not required.** Sessions in the Claude desktop app or on
  Viktor's machine run outside cmux; the hook reports it and goes on.
- **Mobbin unblocked, Pablooo added (2026-12-03).** Mobbin is a paid
  reference library, not a generator, so the hook no longer blocks it; it
  stays unused while it needs a paid plan. The free Pablooo MCP (about
  8,000 real app screens, no account) is the design-reference step
  instead. Its "free" status comes from directory listings, not an
  independent source.
- **Dart and Flutter MCP for the emulator (2026-12-03).** Playwright
  drives browsers and cannot see a Flutter app on Android, so it stays
  for web work such as Stufe Studio. The official Dart MCP server (free,
  in the Flutter SDK, experimental) connects to the app on the emulator
  to inspect the screen and widget tree, read runtime errors and
  hot-reload. Taps still come from Flutter and integration tests. Its
  `pub` tool does not override the rule that new dependencies need
  Yavor's approval.

## Product vision (2026-12-07, `docs/VISION.md`, #49)

- **What.** Yavor set the product direction in a planning session:
  - Two tracks to A2: Cambridge IGCSE German (taught in English) and the
    first stage toward TestDaF (taught in English or Bulgarian).
  - The app stays free; Stufe Plus, an AI tutor, is the one paid feature,
    with no free trial.
  - Friend leaderboards for learners with accounts.
  - A native iOS app by 1 March 2027.
  - Onboarding first; a content system before a full curriculum; Today
    and Learn become one ladder home screen; a paper look.
- **Why.** The НОИТ jury and future users should see a product with a
  clear audience and a way to pay for itself. The AI tutor is the only
  part with a running cost, so it is the only part that is paid.
- **Deviates from:**
  - BRIEF §1.1 (free, no paid features): amended for Stufe Plus.
  - BRIEF §1.4 (no Bulgarian in the UI): amended for the TestDaF track,
    planned for the national round.
  - BRIEF R10 (no leagues): amended for friend leaderboards. Public
    leagues stay banned.
  - CLAUDE.md and `.greptile/config.json` were updated to match.
- **Not changed yet:** `test/content/content_integrity_test.dart` still
  fails on Cyrillic in content files. It changes when the Bulgarian
  track's content format is designed.
- **Not verified:** the AI tutor cost in VISION §3 is an estimate from
  list prices, not a measurement.

## Tutor privacy, platforms and the parallel plan (2026-12-07)

Yavor asked Claude Code to settle three points from
`docs/research/VISION_AUDIT.md`:

- **Learners under 18 and the AI tutor:** one age rule for every
  country (no account or tutor under 13; a parent's email consent from
  13 to 15; own consent from 16), store-only purchases, no name, email,
  age or audio sent to the AI provider, no conversation text stored on
  the server except reported turns (deleted after review, at most 90
  days), moderation by a small Claude model so no second provider gets
  the text, Anthropic's safeguards for products serving minors. The
  pilot runs without accounts or Plus until the school approves the
  privacy text.
  `docs/TUTOR_PRIVACY.md`; BRIEF §1.10.
- **Platforms:** Android, a native iOS app and the web by 01.03.2027.
  Windows, macOS and Linux come later (Yavor, 2026-12-07). BRIEF §1.3.
- **The plan:** seven parallel workstreams to 01.03.2027 replace the
  dates of the cloud phases; Claude lesson drafts move before the
  upload. `docs/WORKPLAN.md` → Build plan.
- **BRIEF updated** for the vision: §0, §1, §3 (ladder home,
  onboarding, accounts, Stufe Plus, friends, reports), §4.3, §4.5, §7,
  §10, §12–§14. The engine, exercises, content and curriculum stay.

## The НОИТ regulation as the central guideline (2026-12-07, #52)

- **What.** Yavor made the НОИТ 2026–2027 regulation the guideline the
  whole project is built around. The official PDF is kept in the repo
  (`docs/noit/regulation-2026-27.pdf`, the same file as the one the
  grader's text was extracted from, checked by SHA-1). A new read-only
  subagent, `noit-judge`, judges the project or a proposed change against
  every rule; `CLAUDE.md` tells every session to ask it before planning.
  A second subagent, `noit-docs`, keeps the НОИТ documentation and the
  archive structure (Приложение 1) in line with the regulation. It may
  edit only `docs/noit/**`, the documentation files the archive
  requires, `README.md`, `CHANGELOG.md`, `presentation/**` and
  `tool/noit_archive.sh`, never app code; its Bash is limited to reading
  git, `bash -n` and the archive script.
- **Why.** The jury scores the project only against this regulation, and
  one missed requirement disqualifies it. The existing `noit-grader`
  skill scores the 100 points and `noit-fixer` fixes; neither answered
  "does this decision help at НОИТ?" before work starts.
- **Registration.** The idea project was registered on 2026-12-07 as
  no. 221 (`docs/noit/registration.md`).
- **Deviates from:** nothing; where a doc disagrees with the regulation,
  the regulation now wins explicitly.

## НОИТ compliance knowledge base and three project skills (2026-12-08, #58)

- **What.** `docs/compliance/` holds every rule of the regulation that
  applies to Stufe, each with an id, the verbatim Bulgarian source and
  page, our interpretation, the part of the project that meets it, how
  it is checked, the evidence and a status; a separate assessment matrix
  for Приложение 6в; and an evidence index with gate results. Three thin
  skills use it: `noit-compliance` (maps a change to requirement ids and
  keeps them current), `documentation-engineering` (which docs a change
  makes wrong) and `project-quality-audit` (a repeatable whole-project
  audit). Two path rules were added (`security.md`, `compliance.md`) and
  a stdlib checker for doc links and compliance ids
  (`tool/ci/check_docs.py`, with a self-test), run by the CI job
  "Docs links and compliance ids" and counted in `CI result`.
- **Why.** The grader, judge, fixer and docs agents check the project at
  milestones; nothing tied each rule to its proof during ordinary work.
  The two PDFs Yavor supplied are byte-identical to
  `docs/noit/regulation-2026-27.pdf` (SHA-256 `0fd871f4…`), so there is
  one source.
- **Kept as is.** The repository layout already matches Приложение 1
  (flat `docs/*.md` names); a generic `docs/architecture/`,
  `docs/requirements/` tree was not created, and `lib/` is not renamed
  (the archive script maps it). No new plugins or skills were installed:
  `skill-creator` is already available, Superpowers brings its own
  session workflow and hooks that clash with `stufe-session`, and the
  official review plugins duplicate `/code-review`, `stufe-review` and
  Greptile. Installs need Yavor's approval (Yavor's own rule).
- **Open questions** for Yavor are Q-01 to Q-05 in the traceability
  matrix (version-control access, language norms with an English UI, the
  online window, `src/` vs `lib/`, the user-guide PDF).
- **Deviates from:** nothing.

## Automated releases: draft first, notes for learners (2026-12-09, #67)

- **What.** A `v*` tag now makes a *draft* GitHub release, not a published
  one. The Release workflow runs `tool/ci/release_preflight.sh` first (tag
  = `pubspec.yaml`, on `main`, newer than the last tag), then writes the
  notes with `tool/ci/release_notes.sh`: an optional highlights file
  `docs/releases/vX.Y.Z.md`, then the commits grouped by area, learner-
  visible areas first, the rest under a collapsed "Under the hood",
  `Release:` commits left out, install and checksum lines at the end. It
  creates one draft per tag or refreshes the notes of an existing draft
  and never touches a published release. `tool/release.sh` calls
  `tool/ci/release_publish.sh`, which attaches the Mac-signed APK,
  compares GitHub's digest of the upload with its own SHA-256 and only
  then publishes. It can be re-run without rebuilding. `/stufe-release` prepares the version,
  highlights and checklist for Yavor. A fixture test of both scripts runs
  in the CI job "Workflow lint".
- **Why.** Before, the tag published a release at once and the APK came
  minutes later from the Mac. If the build failed there, a public release
  had no APK. The notes were a raw commit list, including the `Release:`
  commit, and nothing checked the tag against `pubspec.yaml`.
- **Ideas taken from** release skills in public repositories, read on
  2026-12-09: qmd `release` (notes for users; the release body comes from
  the changelog; confirm before pushing), bagofwords `release-notes` (one
  verb-first line per user-visible change), flutter_edge_ai `release`
  (rules that refuse instead of advice; a checklist marked before
  publishing), android-cicd (a pipeline driven by the tag), addyosmani
  `git-workflow-and-versioning` (SemVer rule, Keep a Changelog groups) and
  the terminalskills mobile release pipeline (notes cut from the
  changelog; `contents: write` only in the release job).
- **Not adopted.** Signing in CI: it needs the keystore as a secret, and the
  key stays on the Mac (CI section, 2026-10). A release-PR bot such as
  release-please: Actions cannot open PRs here (the setting is off) and
  pushes made with `GITHUB_TOKEN` do not start CI, so `CI result` would
  never pass. semantic-release and release actions from the marketplace:
  not on the Actions allow-list. Pre-release tags (`-beta`): nobody asked,
  and `release.sh` and the notes script assume `X.Y.Z`. Build-provenance
  attestation: CI never sees the APK.
- **Tested, and not.** `release_publish.sh` runs in CI against a stub `gh`:
  it publishes only on a matching digest and leaves a draft on a wrong or
  missing digest, a failed lookup, a missing draft or a missing APK. The
  real upload and publish have not run. Two facts were checked in the `gh`
  source at v2.102.0, the version on the Mac: `release view`, `upload` and
  `edit` find a draft by its tag (`FetchRelease` looks up drafts by
  pending tag name), and `--draft=false` publishes it. The digest lookup
  was run against v1.1.0 and returns the same SHA-256 as the `.sha256`
  asset. The workflow first runs on the next tag.
- **Yavor's calls.** *Immutable releases* (Settings → General) fit this
  order, because an immutable release cannot get files after it is
  published; turning it on is his setting. Signing in CI stays a separate
  decision.
- **Deviates from:** nothing in the brief. It changes the 2026-10 line
  "Releases": the tag no longer publishes at once.

## Typography sources listed and applied (2026-12-09)

- **Decided.** Four books are recorded as sources for the typography
  redesign: *Practical Typography* (Butterick), *Detail in Typography*
  (Hochuli), *Thinking with Type* (Lupton) and *Refactoring UI* (already
  S1). They are S15–S17 in `docs/research/README.md`, with their status
  ("Partial": named chapters only), their official source and the
  chapters used. The rules are restated in our own words in
  `docs/research/TYPOGRAPHY_BOOKS_NOTES.md`.
- **Why.** The НОИТ regulation requires respect for copyright (IV) and
  a rationale for the literature used (documentation 4.5), and the
  jury reads these files. The project already lists books this way (S14,
  *Hooked*, *Designing Interfaces*).
- **No copied text.** No passage, figure or PDF is in the repo. The
  Hochuli book was a scan, read through OCR, so the notes may hold small
  errors. Where a rule rests on that scan, `TYPOGRAPHY_BOOKS_NOTES.md`
  names the chapter.
- **Fonts.** When the new fonts are bundled, they are added to
  `docs/third-party-resources.md` with their source, version and OFL
  licence text, and the old ones are removed there only after the last
  reference is gone.
- **Open for Yavor.** The PDFs of S1, S16 and S17 are local copies of
  unknown origin. The entries link to the official sale pages. Buying or
  borrowing a legitimate copy is Yavor's decision.

### The serif is renamed Stufe Serif (2026-12-09, #69)

- **What was wrong.** The first typography commits said Source Serif 4 has no
  Reserved Font Name and kept its name. The NOIT judge check found that
  the name table of every instance says "with Reserved Font Name 'Source'"
  (name ID 0). I confirmed it with fontTools on the bundled files. Google's
  `OFL.txt` copy omits the line, but Adobe's upstream licence has it. Our
  files are instanced and subset, so they are modified versions.
- **Decision.** Under OFL 1.1 section 3 a modified version must not use the
  reserved name. The five serif instances are now named "Stufe Serif"
  (family, full name and PostScript name rewritten, as for Stufe Sans), and
  the files are `StufeSerif{Text,Display}-*.ttf`. The Flutter family names
  (`StufeSerifText`, `StufeSerifDisplay`) do not change. Copyright and licence
  records stay. `tool/fonts/build_fonts.py` does the renaming.
- **Not claimed.** This is a reading of the licence, not legal advice. The glyphs,
  sizes and APK size are unchanged apart from a few bytes in the name table.

### German sample text on the Glyph test page (2026-12-09, #69)

- The font specimen page in Settings (About, Glyph test) shows `ä ö ü ß Ä Ö Ü ẞ`
  and a short German test string in Dart. It is a developer specimen of the
  fonts, not learner content, and it predates this work. The typography change
  added the same strings at a second size. Reading them from content would
  hide which glyphs the font is being tested on, so they stay as a recorded
  exception to "no German in Dart".

## Hold back build_runner while bloc_test is at 10 (2026-12-09, #65)

- **What.** `build_runner` stays at `^2.16.1`. The pub-minor group
  update to 2.17.1 was not taken. `drift_dev` (2.35.3), `fl_chart`
  (1.3.2) and `go_router` (18.2.0) were bumped.
- **Why.** `flutter pub get` failed in CI on Dependabot's group PR #48:
  "stufe depends on both build_runner ^2.17.1 and bloc_test ^10.0.0,
  version solving failed". Dependabot's replacement PR #64 fails the
  same way. Measured on 2026-12-09 at commit `947c9f4`; later commits
  on this branch change only this file. The Mac was macOS 26.6.2, arm64,
  with Flutter 3.47.5: `flutter test` ran on the host VM, no device,
  and 1032 passed and 4 skipped.
  `dart format` changed 0 files and `flutter analyze --fatal-infos`
  found 0 issues.
- **Revisit.** When a `bloc_test` release resolves together with a newer
  `build_runner`, take that bump and close this entry.
- **Deviates from:** nothing.
- **Update (2026-12-12, #87).** The blocker was the SDK: Flutter 3.47.5
  pins `test_api` 0.7.12, which held `test` below the version that accepts
  `analyzer` 14. Flutter 3.50.3 lifts it. `build_runner` 2.17.1 was taken
  in #72, so this entry is closed.

## Bulgarian interface and AI tutor version 1 (2026-12-12, #81, #82, #83)

Yavor approved the recommendations in `docs/BULGARIAN_PLAN.md` (BG1–BG7)
and `docs/TUTOR_V1_PLAN.md` (T-D1–T-D6). Nothing is built yet.

- **Bulgarian interface.** A free language setting for every learner, not
  tied to the TestDaF track, defaulting to the phone's language. It
  addresses the learner as „ти“. It is offered only when the interface and
  guides are fully translated and Yavor has signed them off.
- **How.** ARB files with `gen-l10n`, and `S` kept as a thin facade so
  call sites stay `S.today`. This adds `flutter_localizations` (part of
  the Flutter SDK) and replaces the 2026-09 choice of a constants class,
  which assumed an English-only app.
- **Content format.** Optional Bulgarian fields beside the English ones;
  English stays required and is the fallback.
- **Course materials.** The draft permission for the German teacher now
  also covers Bulgarian. No guide or explanation text is translated into
  Bulgarian until it is signed.
- **AI tutor, version 1.** A text chat in a fifth tab, with the onboarding
  and recent-lessons context and nothing more. One Supabase Edge Function
  calls the Claude Messages API. No streaming, chat kept in memory only,
  our own chat screen with no new package. Access is granted by an admin.
- **Model.** Claude Haiku 5.5 at low effort to start. The evaluation (T5)
  confirms or changes it by 2027-02-07. Cost per message: not measured.
- **Why.** Yavor asked for the whole app in Bulgarian, and the НОИТ
  criteria (Приложение 6в) score language norms. A small tutor is the one
  most likely to be live for the jury by 2027-01-29.
- **Still open.** Who holds the paid API account (by 2027-01-10), the
  teacher's signature, and which Bulgarian teacher reads the guides.
- **Deviates from:** BRIEF §1.4 (English-only interface) and VISION
  (Bulgarian only on the TestDaF track), both amended, with `CLAUDE.md`,
  `.claude/rules/dart-code.md` and `.greptile/config.json` to match.

## A Bulgarian jury guide and a docs map (2026-12-10)

- **What.** Added `docs/noit/jury-guide.md` (Bulgarian) and `docs/README.md`.
  The guide maps each disqualifier (IV.1) and each Приложение 6в block to the
  file that proves it, and maps repository folders to archive folders
  (`lib/` to `src/`). `tool/noit_archive.sh` now copies the guide into the
  archive. The README links both at the top.
- **Why.** The jury is Bulgarian and has about 20 minutes per project. The
  README is 630 lines and the docs folder has about 25 top-level files, so
  the proof was hard to find. The guide only links to evidence that
  already exists.
- **What was not done.** No file was moved: the declarations and the
  compliance matrices cite exact paths, and a broken path in an AI-evidence
  record is a gate-7 risk. The guide is not yet proofread by a fluent
  Bulgarian reader.

## Animate the bottom bar icon swap and tick on tab change (2026-12-10, #77)

- **What.** The bottom bar and the wide-screen rail use one icon widget per
  tab (`_TabIcon` in `lib/app/shell_page.dart`). It swaps outlined for filled
  with a 200 ms scale-and-fade pop (`easeOutBack` in, `easeOutCubic` out).
  The bar's indicator runs for 250 ms (`StufeTokens.slow`) instead of
  Material's 500 ms. A `selectionClick` haptic fires when the tab changes,
  not when the current tab is tapped again. With system animations off, the
  swap and the indicator are instant.
- **Why.** `NavigationBar` swaps `icon` for `selectedIcon` with a hard cut
  (Flutter source: `animation.isForwardOrCompleted ? selectedIconWidget :
  unselectedIconWidget`) while the indicator grows for 500 ms, so the icon
  snapped inside a moving pill. `selectedIcon` is left unset on purpose, so
  Material keeps one icon widget and does not reset its state.
- **Why no package.** `bottom_bar`, `animated_bottom_navigation_bar`,
  `elegant_nav_bar` and `persistent_bottom_nav_bar_v2` each add a dependency
  and replace Material's bar, which gives the tab semantics, the rail pairing
  and the theme. Not taken.
- **Checked.** `test/app/bottom_bar_motion_test.dart` (icon swap, one tick per
  change, no tick on a re-tap, both icons mid-swap, instant swap with
  animations off). Not measured: frame times. The feel of the motion was not
  judged by anyone but Claude on the emulator; Yavor should look at it.
- **Deviates from:** nothing.

## Promo site in site/ (2026-12-12, #84)

- **What.** A one-page static site with screenshots of the app on phone
  mockups. Live at <https://stufe-app.vercel.app> (Vercel free plan, project
  `stufe-app`, deployed from `site/` by hand).
- **New dependency (asked for by Yavor).** Magic UI's Android mockup (MIT),
  ported to `site/android-phone.js`. No other library.
- **Design.** The first version, built to the taste-skill's design check,
  looked bland and was replaced by hand. The check was not run on this one.
- **Slogan.** "Learn German like a med student", picked by Claude on Yavor's
  request. Yavor to confirm. The poster still has the older wording.
  *(Superseded on 2026-12-13 as the subtitle, see "Subtitle" (#96). The
  promo site still shows it.)*
- **AI tools.** Claude Code, with the design-taste-frontend, frontend-design,
  humanizer and claude-seo skills. They still need adding to the AI
  declaration.
- **Open.** The screenshots show course material whose permission is not
  settled. They are newer than release v1.1.0.
- **Deviates from:** nothing.

## Flutter 3.50.3 (2026-12-12, #87)

- **What.** CI and Yavor's Mac moved from Flutter 3.47.5 to 3.50.3 (Dart
  3.14.3). Yavor approved it. `pubspec.yaml` keeps `sdk: ^3.13.4`, so the
  language version does not change.
- **Why.** `build_runner` 2.17.1 cannot resolve on 3.47.5 (#65).
- **Lint.** 3.50 deprecates `package:flutter/material.dart` for
  `package:material_ui`, 78 findings. Each import has its own
  `// ignore: deprecated_member_use` until #88, because the move needs a new
  dependency. Other deprecations still fail the gate.
- **Checked** on the Mac: format 0 changed, analyze 0 issues, 1085 tests
  passed and 4 skipped, debug APK built. Not run: emulator, release APK
  on a phone, performance.
- **Still warns:** `flutter_tts` applies the Kotlin Gradle plugin (#18).

## The promo page is listed as an online address (2026-12-14, #94)

- **What.** `docs/online-addresses.md` lists https://stufe-app.vercel.app.
  Yavor decided to keep it listed.
- **Why it matters.** A listed address must answer signed out from at
  least one week before the regional round until at least one month after
  the final (R-DQ-03). A dead listed address disqualifies the project.
- **So.** Keep the Vercel project `stufe-app` online for that whole time.
  We might buy our own domain; none is bought or chosen yet. If we do,
  this address must still answer or redirect there, and the new one is
  added to `docs/online-addresses.md`.
- **Deviates from:** nothing.

## Verb endings, auxiliaries and article forms are allowed in Dart (2026-12-14, #94)

- **What.** Dart may hold the present-tense verb endings
  (`conjugation.dart`), the Perfekt auxiliaries `haben` and `sein` with
  their forms `hat` and `ist` (`perfekt_rules.dart`,
  `vocabulary_generators.dart`), and the other article forms: `den`,
  `dem`, `des`, `ein`, `eine`, `einen`, `kein`, `keine` and `keinen`
  (`enums.dart`, `typed_answer_evaluator.dart`). Yavor approved this.
- **Why.** They are grammar rules that the app applies to any verb or noun.
  They are not lesson words. A new word still comes from JSON only.
- **Also in Dart** (found by the review of #95 and a search of `lib/`, all
  older than this entry, allowed by Yavor the same day):
  - the other pronoun forms (`Sie`, `Ihnen`, `Ihr`, `Ihre`, `mich`) and
    the `und` that joins two names in the pronoun exercise;
  - English explanations and labels that quote these forms, and the grammar
    terms `Perfekt`, `Partizip II` and `haben / sein`;
  - fixed samples that are not lesson content: `Guten Tag!` (voice test),
    `Züge` (plural hint on "My cards"), `die Stufe` (About) and the font
    test strings (the 2026-12-09 typography exception).
- **Limit.** Lesson words and sentences stay out of Dart.
- **Deviates from:** BRIEF §1 rule 8 and the "Content is data" rule in
  `CLAUDE.md`, which allowed only der/die/das and pronoun labels. Both,
  and `docs/CONTENT_GUIDE.md`, state the new rule since 2026-12-14.

## A refused microphone turns speaking off (2026-12-13, #9)

- **What.** When Android reports the microphone refused, Stufe now sets
  Settings → Speaking exercises to off and saves it. The "Say it" message
  says how to turn it back on. The switch stays usable after a refusal,
  and turning it on makes the next "Say it" ask again (2026-12-14, review
  of #108).
- **Why.** The recogniser state lived only in memory. On the emulator
  (Pixel 9, Android 16) a refusal hid "Say it" until the app restarted;
  then "Say it" came back and Android asked a second time. BRIEF §7.2
  says to hide the speaking steps after a refusal; the saved setting
  makes that last.
- **Also.** A silent "Say it" in airplane mode switched every later
  attempt to the online recogniser for the rest of the run, so offline
  recognition stopped working after one miss. The online fallback is now
  remembered only when the recogniser says German is missing on the
  device.
- **Deviates from:** nothing.

## TalkBack through a whole session (2026-12-13, #10)

- **What.** An audit of every exercise type (all 33), the feedback panel,
  the summary, Today and Progress, in widget tests and on the emulator's
  accessibility tree. Fixes:
  - *Buttons TalkBack could not press.* `Semantics(button: true,
    excludeSemantics: true)` around an `InkWell` drops the InkWell's tap.
    The article buttons (E04, E06), Today's course step, the Progress topic
    rows and the Tables letters were announced as buttons a double-tap
    could not press. Each now gives the tap back (`onTap` on the
    `Semantics`) or lets the InkWell's own node through. A new test helper,
    `expectButtonsActivatable`, fails on any enabled button without a tap
    action, and `test/app/accessibility_test.dart` runs it on every screen.
  - *Progress cards merged their rows.* A Material `Card` is a semantic
    container by default, so each section was one long node and its topic
    rows could not be opened. `_Section` now sets `semanticContainer:
    false`; its title is a heading, and the topic rows are 48 dp (they were
    29 dp, unseen by the tap-target check while merged).
  - *German read with the English voice.* `Text(locale: …)` only picks
    glyphs; TalkBack gets a language only from a `TextSpan`'s `locale`
    (a `LocaleSpan` on Android). `GermanText` now sets it, so the comment
    that promised a German voice is true. Where a `Semantics` label
    replaces German text (the gender badge, gaps, highlights, the diff,
    speaker buttons), `mixedLabel` marks the German parts. Answers shown in
    English in the feedback (a meaning, "Singular only", "long") keep the
    English voice. Whether the phone's TTS switches voice is for the phone
    pass.
  - *Colour-only states.* After Check, choice and article buttons say
    "correct answer" or "your answer, wrong", and locked options are
    disabled. Part lines (grid, Perfekt, animal families) start with
    "right", "almost" or "wrong", which the screen shows only as an icon.
  - *Read twice or not at all.* `ChoiceButton.semanticLabel` is removed:
    every caller repeated the option's own text, which TalkBack then read
    twice, and the text widget keeps the German locale. Gaps no longer read
    "blank" plus underscores; grid fields are named by their pronoun, not
    "…"; the pronoun swap and E06 say what is highlighted; the umlaut keys
    say "capital" for Ä, Ö and Ü.
  - *Umlaut keys under 48 dp.* Seven keys were 47.1 dp wide on a 390 dp
    screen and less on Yavor's 375 dp phone. The whole slot, gap included,
    is now the tap target; a row narrower than 336 dp scrolls sideways.
  - *Summary.* Each stat is one stop ("Items done, 12"); the time is
    spoken as "1 minute 22 seconds", since "1m" can be read as metres; the
    title is a heading. The session bar no longer reads a stray "0" first.
- **Why.** BRIEF §10 and §13 ask for TalkBack support; the regulation's
  criteria reward a usable interface. The old guideline test passed while
  these were broken, because a button without a tap action and nodes
  merged into a card are invisible to `labeledTapTargetGuideline`.
- **Tests.** `test/features/practice/exercise_semantics_test.dart` (every
  exercise type and its feedback), `test/app/talkback_flow_test.dart`
  (Today → session → summary → Progress), and unit tests in
  `test/core/widgets_test.dart` and `strings_test.dart`.

## Subtitle: "One step ahead of forgetting" (2026-12-13, #96)

- **What.** The subtitle under the name, in the app's About page, the
  README, the user guide and the GitHub description, is "One step ahead
  of forgetting". In Bulgarian: „Една стъпка пред забравата“. Chosen by
  Yavor after Claude compared about 60 candidates, using the
  tagline-writing (dragoon0x/studio) and copywriting
  (coreyhaines31/marketingskills) skills and the content-creation skill.
- **Why not "Learn German like a med student"** (the slogan picked on
  2026-12-12, see "Promo site"). It is vivid, but in Bulgaria „медик“
  also suggests cramming, the opposite of spaced repetition, and it
  needs a line of explanation. The new line says what Stufe does and
  repeats the name's meaning (*die Stufe*, the step).
- **Bulgarian wording.** „стъпка“, not „крачка“: „една крачка пред“ is
  the slightly more common idiom, but „стъпка“ echoes the registered
  name „Stufe: немски стъпка по стъпка“. „пред забравата“ keeps the
  English image of staying ahead; „преди да забравиш“ is longer and
  loses it.
- **Unchanged.** The registered НОИТ name, the promo site headline and
  the A3 poster (its PDF and PNG would need a new render).
- **Deviates from:** nothing.

## The tutor chat contract, version 1 (2026-12-13, #82)

- **What.** `docs/contracts/tutor-chat.md` fixes the request, the reply,
  the nine error codes and the caps for the `tutor-chat` function.
  Fixtures in `test/fixtures/tutor/` (81 requests, 24 responses) are
  shared with the Deno tests of T1. The Dart side is pure domain code
  with in-memory fakes; nothing calls a network or a model.
- **Item ids allow hyphens.** Plan §4.2 gave item ids
  `^[a-z0-9_]{1,40}$`, which rejects every course item id
  (`noun-ameise`). The contract uses `^[a-z0-9][a-z0-9_-]{0,39}$`.
- **Own cards are never sent.** `missed` rejects ids that start with
  `user-`: their text is the learner's own, not a course word, and could
  carry personal details or instructions into the prompt.
- **Provisional `goal` and `reason` lists.** Onboarding has no spec yet,
  so both lists hold placeholder values. The onboarding spec replaces
  them through a contract change.
- **Mistake kinds are the scheduler's facet keys,** with every
  `form:<person>` sent as `form`, so T3 maps them without a new list.
  Only items with a German word are sent, so `rule`, `discriminate`,
  `apply`, `order` and `recall` are not kinds.
- **Tutor turns are capped at 2000 characters.** The plan capped
  messages at 600; that cap stays for the learner. The app sends the
  tutor's replies back as history, and the server cannot check them, so
  they get a cap of their own.
- **`chatId`.** A random UUID v4 per chat, the "random session id" of
  `TUTOR_PRIVACY.md`.
- **`TutorFailure` in `lib/core/result/result.dart`.** `Failure` is
  sealed, so the tutor's failure type has to live there. It is the one
  file outside the issue's paths.
- **Deviates from:** `docs/TUTOR_V1_PLAN.md` §4.2 (the item id pattern
  and the tutor-turn cap).

## Session time leaves out long pauses (2026-12-14)

- **Problem.** The summary's time was wall-clock time from start to end. A
  session left open overnight showed "1188m 48s", 0 items done and the
  long-session note.
- **Rule.** Each pause between two session events (start, answer, continue,
  finish and the like) adds at most 2 minutes. This covers both a
  backgrounded app and a phone left open, with no lifecycle listener. The
  long-session note also needs at least one item done.
- **Why 2 minutes.** A judgement, not a measurement: enough to read a long
  feedback panel or intro card, small next to the 45-minute note.
- **Limit.** A real pause longer than 2 minutes counts as 2 minutes, and a
  pause shorter than that counts even if the learner was away.
- **Scope.** The time is shown in the summary only and is not stored.
  `sessions.endedAt` is still the real end time. Per-answer `responseMs` and
  FSRS scheduling are unchanged.
- **Deviates from:** nothing.

## Policy docs for a public repository (2026-12-14, #112)

- **What.** `SECURITY.md` and `docs/security.md` now describe a public
  repository (R-DEF-06). `CONTRIBUTING.md` says outside code is normally
  not merged during НОИТ, contributions are GPL-3.0 (R-GEN-05, R-DQ-05)
  and AI use is disclosed. New `CODE_OF_CONDUCT.md`; a copyright and
  no-warranty notice in the README.
- **Why a short own code of conduct.** The Contributor Covenant would add
  a third-party text to list and attribute. Ours is one page.
- **No email address is published.** Reports go through GitHub.
- **Private vulnerability reporting** is on since 2026-12-14 (Yavor
  approved).
- **`LICENSE`** matches GitHub's GPL-3.0 text (checked 2026-12-14). Open:
  "version 3 only" or "or later" is not stated, and the About page shows
  no GPL notice or source link.

## The GPL notice in the app (2026-12-14, #113)

- **What.** About shows the GPL's "Appropriate Legal Notices" (GPL-3.0
  section 5(d)): "© 2026 Yavor Nikolov and Viktor Devanathan", the right to
  share and change under the GNU GPL version 3, no warranty, and how to read
  the licence. It also shows the source address as selectable text, because
  the release build has no `INTERNET`.
- **Licence text.** No new asset or registration. Flutter already bundles the
  root `LICENSE` as package `stufe` on the Licences page. A test fails if
  that stops.
- **Not decided.** "Version 3 only" or "or later" is Yavor's choice; the
  notice says only "version 3".
- **Closes** the open point about About in the #112 entry above.
- **Deviates from:** nothing.

## Public repository tidy-up (2026-12-14, #116)

- **Changelog.** `CHANGELOG.md` now follows Keep a Changelog and lists what a
  learner can notice. It was a generated list of commit subjects that did not
  show 1.2.0. Every commit stays in git history and in the НОИТ bundle.
- **README.** Shortened; the diagram moved to `architecture.md`. Build,
  signing and crash-trace details live in HANDOFF; test counts only in `docs/testing.md`, so they cannot drift.
- **Support.** `SUPPORT.md`, a Question issue form and the `type:question`
  label. Discussions stay off: nobody has time to moderate them.
- **Feature form.** The "no gamification" box contradicted R10 as amended on
  2026-12-01; it now names what R10 still bans.
- **Not added.** Contributor Covenant (the short code of conduct fits
  school-age users) and `FUNDING.yml`: no account that can receive money was
  named, and Yavor chose to leave it out.
- **`CITATION.cff`** was left out at first and added the same day at Yavor's
  request (#124). It has no version, release date or licence field: the
  first two would go stale, and "only" or "or later" is not decided.
- **Deviates from:** nothing in the brief. It replaces the old rule that
  `CHANGELOG.md` is generated from `git log`.
- **Repository settings** (Yavor's approval, 2026-12-14): secret scanning
  with push protection, CodeQL default setup, the `education` topic and the
  ruleset "Protect main" (no force-push or deletion, `CI result` required,
  admins bypass so `tool/release.sh` keeps working). CodeQL's Kotlin
  analysis failed to build and GitHub left it out.
- **Project board.** The "Stufe" board is public since 2026-12-14 (28
  items, all issues of this repository, no drafts), because the docs point
  to it.

## SDK floors equal the pinned toolchain (2026-12-14)

- **What.** `pubspec.yaml` now asks for `sdk: ^3.14.3` and
  `flutter: ">=3.50.3"`, the versions CI pins. This replaces `^3.13.4` in
  the Flutter 3.50.3 entry above, so the language version moves from 3.13
  to 3.14.
- **Why.** Dependabot's PR #101 failed "pubspec.lock is up to date". Its
  four bloc patches need Dart 3.14. Dependabot updates the lock file with
  pub's `dependency_services apply`, which copies the old `sdks` section
  instead of computing it again. With the floors at the toolchain, no
  package CI can resolve raises that section.
- **Also.** The auto-merge job gets `actions: read` and `statuses: read`.
  Its one real attempt (2026-11-02) failed with "Resource not accessible by
  integration", so it has never merged a PR.
- **Checked** on the Mac: with this change merged into the branches of #101
  and #102, `flutter pub get` leaves `pubspec.lock` unchanged and analyze
  reports 0 issues. The permission fix can only be checked on a real
  Dependabot patch PR after the merge.
- **Deviates from:** nothing.

## "Say it" keeps the online retry, and says so (2026-12-14, #119)

- **Decision (Yavor).** The retry without `onDevice` stays. Every place that
  describes privacy now says the phone's recogniser may go online.
- **Why.** Speaking keeps working on phones with no offline German. A strict
  on-device mode needs more than removing the retry: `speech_to_text` 7.5.0
  uses the default recogniser with only `EXTRA_PREFER_OFFLINE` below Android
  12 or when the phone has no on-device recogniser. It would take a native
  check that turns speaking off on those phones.
- **Wording.** The retry follows any failed attempt, silence included, not
  only a missing German model. The About text said the latter before.
- **Not changed.** The registration record (`docs/noit/registration.md`) is
  what was submitted; its "работи изцяло без интернет" refers to the course.
  The goal „да учи без интернет … без да предоставя лични данни“ in
  `docs/noit/documentation.md` 4.1 stays too: speaking is optional.
