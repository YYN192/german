# Plan: Stufe in Bulgarian

Status: **approved by Yavor, 2026-12-12** (written 2026-12-10). Nothing
here is built. L0 is issue #81. It plans
how to translate the whole app into Bulgarian: the interface, the
grammar guides and the translations of the German content. It is split
into work packages that parallel agents can take. Companion plans:
`docs/BACKEND_PLAN.md` (accounts, sync, Studio) and
`docs/TUTOR_V1_PLAN.md` (the first AI tutor, which answers in the
interface language).

## Contents

1. [Decisions for Yavor first](#1-decisions-for-yavor-first)
2. [Where we are on 2026-12-10](#2-where-we-are-on-2026-12-10)
3. [How the best apps do it](#3-how-the-best-apps-do-it)
4. [Design](#4-design)
5. [Translation quality](#5-translation-quality)
6. [Work packages](#6-work-packages)
7. [Order and collisions](#7-order-and-collisions)
8. [НОИТ check](#8-ноит-check)
9. [Risks](#9-risks)
10. [Sources](#10-sources)

## 1. Decisions for Yavor first

Yavor approved every recommendation below on 2026-12-12 (DECISIONS).
Still open: the teacher's signature (BG7) and which Bulgarian teacher
reads the guides (BG6).

| # | Decision | Recommendation |
|---|---|---|
| BG1 | **Lift the "no Bulgarian in the UI" rule now.** BRIEF §1.4 (amended 2026-12-07), BRIEF line 2056, `CLAUDE.md` ("no Bulgarian in the UI until the Bulgarian TestDaF track ships") and `.claude/rules/dart-code.md` ("UI strings … (English)") all forbid it. | Approve. Write a dated DECISIONS entry and amend the four places in one PR. |
| BG2 | Is Bulgarian a **free setting for every learner**, or tied to the TestDaF track? | A free setting (Settings and onboarding), default from the phone's language. The track decides the exam content; the interface language is a separate choice. |
| BG3 | Address the learner as **„ти“ or „Вие“**. | „ти“: the English UI is informal and so are the Bulgarian apps learners know. One line in the glossary. |
| BG4 | **Content format change:** optional Bulgarian fields next to the English ones (§4.4). A format change needs Yavor (`CLAUDE.md`). | Approve; English stays required, Bulgarian optional with English as fallback. |
| BG5 | **`flutter_localizations`** (part of the Flutter SDK, not a pub package) and the `generate: true` flag in `pubspec.yaml`. `intl` is already a dependency. | Approve; one DECISIONS line. |
| BG6 | **Who reviews the Bulgarian.** Yavor is a native speaker; a teacher of Bulgarian would add weight for the 6в criterion on language norms. | Yavor reviews every string; ask a Bulgarian teacher to read the guides once before the freeze. |
| BG7 | **Copyright of the original handouts.** The draft permission (`permission-course-materials.md`) covers only the material "преведено на английски език и преработено". A Bulgarian translation of our English still carries the teacher's selection and wording, most of all in `guides.json`, so it is not covered either (noit-judge, 2026-12-10). | Widen the wording before the teacher signs: add „и на български език“. Yavor's draft, kept outside the repository until it is signed, has had the wider wording since 2026-12-12; the signature is what can be checked. Until it is signed, L6 does not translate `guides.json` or any explanation text. Never copy from the originals. |

## 2. Where we are on 2026-12-10

Measured with `grep` on the working tree, not on `main`:

- **Interface strings.** `lib/core/l10n/strings.dart` is
  `abstract final class S`, 279 lines, 180 static members, used in 27
  files. It replaced ARB on purpose because the UI was English-only
  (DECISIONS). It has its own English-only `S.plural(n, one, many)`.
- **About 90 strings sit outside `S`** as `Text('…')` literals: 38 in
  `settings_pages.dart`, 16 in `backup_section.dart`, 8 in
  `sound_lab_page.dart`, 7 in `word_detail_page.dart`, 6 in
  `library_page.dart`, the rest in single digits. They must move into
  `S` before anything can be translated.
- **Strings used without a `BuildContext`:** the quick action labels
  (`lib/features/today/data/quick_actions_shortcuts.dart`, `S.btnFive`)
  and the reminder text (`lib/features/settings/data/local_notification_reminder.dart`).
- **Fonts.** `tool/fonts/build_fonts.py` keeps Cyrillic (U+0400–04FF)
  in Stufe Sans. `SERIF_UNICODES` leaves it out on purpose ("German
  only"). But the theme's display styles (`displayLarge`,
  `displayMedium`, … in `lib/core/theme/stufe_type.dart`) use
  `StufeSerifDisplay`. A Bulgarian heading would fall back to the
  system font. Whether the Source Serif 4 source file has Cyrillic is
  not verified (fontTools is not installed in the system Python).
- **Content.** 16 JSON files in `assets/content/lesson01/`. Answers are
  checked against `english` and `englishAlternatives`
  (`content_item.dart`); there are 394 `"en"` example fields. The
  grammar guides are in `guides.json`.
- **Working tree.** `strings.dart`, `shell_page.dart` and five page
  files have uncommitted edits on `docs/jury-guide`. Nothing in this
  plan starts on those files until they are committed.

## 3. How the best apps do it

- **Typed keys, one source file per language.** Flutter's own
  `gen-l10n` generates a typed `AppLocalizations` class from ARB files,
  with ICU plurals and placeholders checked at build time. It is the
  standard path and needs no pub package beyond the SDK.
- **A glossary before translating.** Duolingo, Babbel and every
  localisation vendor fix the terms first (grammar terms, button verbs,
  the product's own words), then translate. Without it the same thing
  gets three names.
- **Context for the translator.** ARB `@key` descriptions say where a
  string appears and how long it may be. Machine and human translators
  both make fewer mistakes with them.
- **Automatic checks, human sign-off.** Parity tests (every key in every
  language, same placeholders), a pseudo-locale or long-text test for
  overflow, then a native reviewer. Machine translation is the draft,
  never the release.
- **Fallback, not blanks.** A missing translation shows English, never
  an empty widget or a key name.

## 4. Design

### 4.1 gen-l10n with `S` kept as a thin facade

Move the strings into `lib/core/l10n/arb/app_en.arb` and
`app_bg.arb`, generate `AppLocalizations` with `gen-l10n`, and keep `S`
as the name every call site already uses:

```dart
abstract final class S {
  static AppLocalizations _l = lookupAppLocalizations(const Locale('en'));
  static void use(Locale locale) => _l = lookupAppLocalizations(locale);

  static String get today => _l.today;
  static String streakDay(int n) => _l.streakDay(n);
  // ...
}
```

Why a facade and not `AppLocalizations.of(context)` everywhere:

- Call sites keep `S.today`. The only edit at a call site is dropping
  `const` where a `const Text(S.x)` exists. That keeps each PR under the
  400-line review rule (`docs/BACKEND_PLAN.md` §13).
- Strings without a `BuildContext` (reminders, quick actions, Cubits)
  work the same way.
- The app calls `S.use(locale)` before `runApp` and on every language
  change, then rebuilds from the root, so no screen keeps an old string.

This replaces S0's "strings split per feature" in the backend plan.
gen-l10n wants one template file per generated class, so the split
becomes key prefixes (`today_…`, `tutor_…`, `settings_…`) inside one
ARB, not separate files. A unit test keeps the facade and the ARB in
step: every ARB key has an `S` member.

### 4.2 Plurals, numbers and dates

- `S.plural` goes. Every count becomes an ICU plural in the ARB, for
  example `{n, plural, =1{1 review} other{{n} reviews}}`.
- Bulgarian has two CLDR plural categories, `one` and `other`. After a
  number, masculine nouns take the counting form („5 урока“,
  „2 дни“), which is what `other` holds. The glossary says so for the
  translator.
- Dates and numbers go through `intl` with the active locale
  (`DateFormat.yMMMd(locale)`, Bulgarian decimal comma).
  `initializeDateFormatting('bg')` runs once at start.

### 4.3 The language setting

- Settings → Language: "Phone language" (default), English, Български.
  Saved under a new key in the existing key-value `settings` table, so
  no schema change.
- Onboarding asks once (stream 2 of `docs/WORKPLAN.md` owns
  onboarding; it calls the same `LocaleCubit`).
- On change: `S.use`, rebuild from the root, re-register the quick
  actions, reschedule reminders with the new text.
- `MaterialApp` gets `localizationsDelegates` and
  `supportedLocales: [en, bg]` so Material's own texts (date pickers,
  "Back") follow.
- The AI tutor answers in this language (`docs/TUTOR_V1_PLAN.md`).

### 4.4 Content

German stays German. What changes is the language the learner reads
beside it:

| Field today | Bulgarian field (optional) | Used for |
|---|---|---|
| `english` | `bulgarian` | the meaning shown on cards; the answer checked in "type the meaning" |
| `englishAlternatives` | `bulgarianAlternatives` | other accepted answers |
| example `"en"` | example `"bg"` | the example sentence translation |
| guide text in `guides.json` | Bulgarian guide text | grammar explanations |
| topic and lesson titles | Bulgarian titles | Learn and Library |

- Missing Bulgarian → show English. The validator warns, never fails,
  so content can be translated file by file.
- Answer matching in Bulgarian normalises case and spacing the same
  way it does for English. It accepts `й` and `ѝ` as typed by the
  learner only where the alternative list says so; it does not guess.
- The field names follow `CONTENT_GUIDE.md`, which gets a section on
  them. Answer changes raise `rev` as usual (§7 of the guide).
- When content packs arrive (`docs/BACKEND_PLAN.md` §8), Studio edits
  both languages side by side. Until then, JSON only.

### 4.5 Fonts

- Add U+0400–04FF to `SERIF_UNICODES` if the Source Serif 4 source
  has the glyphs; check first with fontTools from the repo venv.
- Add `locl` to `FEATURES` so Bulgarian letter shapes (the Bulgarian
  forms of д, л, ж and others) survive subsetting, if the font has
  them. If the serif has no Bulgarian `locl`, decide with Yavor whether
  Bulgarian headings use Stufe Sans instead.
- Measure the APK size before and after on the release build. The
  budget is 28.5 MB (`ci.yml`). Write the result in `PERF_LOG.md`.
  Size change: not measured.

## 5. Translation quality

1. **Glossary first:** `docs/l10n/GLOSSARY.md`. Grammar terms (e.g.
   noun = съществително име, gender = род, definite article =
   определителен член, accusative = винителен падеж, conjugation =
   спрежение), button verbs, product words (Stufe stays Stufe; "Stufe
   Plus" stays), the „ти“ choice (BG3), and the counting-form note.
   Yavor approves it before L3 and L6 start.
2. **Draft:** an agent translates with the glossary, the ARB
   descriptions and screenshots of each screen.
3. **Check:** the `bg-text:bg-check` and `bg-text:bg-score` skills on
   every file (spelling, punctuation, norms). These are a personal Claude
   plugin, not part of the repo; without it, a fluent reader proofreads
   each file by hand. Then
   `german-checker` on any content diff, because a Bulgarian
   translation can expose a wrong German answer.
4. **Sign-off:** Yavor reads every string on the emulator, screen by
   screen. Nothing ships unreviewed.
5. **Record:** words or meanings added during translation follow the
   existing rule (`"added": true`, listed in DECISIONS).

## 6. Work packages

"Owns" is the only set of paths a package edits. "Needs" must have
merged first. Hours are estimates, not measurements.

| WP | Package | Owns | Needs | Est. h |
|---|---|---|---|---|
| **L0** | Sweep the ~90 `Text('…')` literals and any other English literal in `lib/` into `S`. No behaviour change. | the literal lines in `lib/**/presentation/`, `lib/core/l10n/strings.dart` | current working tree committed | 4–6 |
| **L1** | gen-l10n plumbing: `l10n.yaml`, `app_en.arb` produced from `S` by a one-off script (`tool/l10n/s_to_arb.dart`), `S` as facade, ICU plurals replace `S.plural`, `intl` dates, `MaterialApp` delegates, facade/ARB parity test | `lib/core/l10n/`, `l10n.yaml`, `pubspec.yaml` (`generate: true`), `lib/app/app.dart`, `tool/l10n/`, call sites that lose `const` | L0; BG5 | 8–12 |
| **L2** | Language setting: settings key, `LocaleCubit`, Settings → Language, re-register quick actions and reminders on change, hook for onboarding | `lib/features/settings/`, `lib/features/today/data/quick_actions_shortcuts.dart`, `lib/main.dart` | L1; BG1, BG2 | 4–6 |
| **L3** | Bulgarian interface: `docs/l10n/GLOSSARY.md`, `app_bg.arb`, bg-check report, Yavor's review on the emulator | `lib/core/l10n/arb/app_bg.arb`, `docs/l10n/` | L1 (may start from a frozen `app_en.arb`); BG1, BG3, BG6 | 8–12 + Yavor's review |
| **L4** | Cyrillic in the serif subset and `locl`; APK size before and after | `tool/fonts/build_fonts.py`, `assets/fonts/`, `docs/PERF_LOG.md` | – | 2–4 |
| **L5** | Content format (also narrows the test "no Cyrillic appears anywhere" in `test/content/content_integrity_test.dart` to the non-Bulgarian fields): optional Bulgarian fields in the models, parser, validator warnings, English fallback, Bulgarian answer matching, CONTENT_GUIDE section | `lib/features/content/data/models/`, `lib/features/content/domain/entities/`, `test/content/`, `docs/CONTENT_GUIDE.md` | BG4; done inside or right after backend WP **B2** (same files) | 6–10 |
| **L6** | Content translation, one agent per file group: (a) `nouns.json`, `words.json`, `transfer_nouns.json`; (b) `verbs.json`, `pronouns.json`, `phrases.json`, `sentences.json`; (c) `guides.json`, `gender_rules.json`, `accusative.json`, `perfekt.json`; (d) `alphabet.json`, `sounds.json`, `minimal_pairs.json`, `sequences.json`, `error_bank.json`, `course.json` | its own files in `assets/content/` | L5; glossary from L3; BG7 | 15–25 + Yavor's review |
| **L7** | Checks: ARB parity (keys and placeholders), a CI check that fails on a new `Text('…')` literal, widget tests of the main screens in `bg` at text scale 1.6 for overflow, screenshots of every screen in both languages for the review and the НОИТ documentation | `test/l10n/`, `tool/ci/`, `docs/screenshots/bg/` | L1; final run after L3 | 4–6 |

Total: about 51–81 hours plus Yavor's review time.

## 7. Order and collisions

```
L4 ───────────────────────────────────────────── (any time)
L0 ──► L1 ──► L2
         ├──► L3 ──► L7 (final)
         └──► L7 (parity, literal check)
B2 ──► L5 ──► L6a … L6d (four agents in parallel)
```

- **L0 and L1 have one owner and run in series.** They touch
  `strings.dart` and 27 call-site files. No other package edits
  `strings.dart` while they are open. The tutor's UI package (T4)
  adds its strings after L1, straight into the ARB.
- **L0 waits for the uncommitted UI edits** on `shell_page.dart`,
  `strings.dart` and the page files to be committed.
- **L5 shares files with backend B2** (`rev`, `retired`,
  `redirects`). Do them in one package or one right after the other.
- **L6 agents split by file**, so they never edit the same JSON.
- Suggested dates, if BG1–BG5 are decided by 2026-12-14: L0–L1 by
  2026-12-21, L2–L4 by 2027-01-05, L5 by 2027-01-10, L6 by 2027-01-25,
  L7 final by 2027-01-29 (the date the jury accounts go live).

## 8. НОИТ check

- Приложение 6в scores the user interface and the documentation; one
  criterion names „книжовно-езиковите норми“. A Bulgarian interface
  that passes `bg-check` and a native review is direct evidence for
  it; a sloppy one costs points. That is why L3 and L6 end in Yavor's
  review, not in an agent's.
- **Copyright is the one disqualifier this plan touches** (IV.1). It is
  safe only once the teacher signs the permission with the Bulgarian
  wording of BG7.
- The AI translation is AI help: record the sessions in
  `docs/noit/ai/` and name the model in Приложение 5, as for code.
- `noit-judge` has read this plan; §8a holds its findings.

### 8a. `noit-judge` findings (2026-12-10), folded into this plan

Verdict: at risk, not disqualified. The plan is not built, so no rule
fails yet. Changes made or required:

1. **Copyright:** BG7 above now asks for the wider permission before
   the teacher signs. Yavor's action.
2. **Ship it whole or not at all.** A half-translated interface hurts
   both "completeness" and the language-norms criterion. Български
   appears in Settings → Language only when every ARB key is
   translated and Yavor has signed off L3. Content may still fall back
   to English, but the guides must be translated before the option is
   shown, or the option waits.
3. **Show own work (Приложение 5).** Commit the AI draft of each
   translation and Yavor's corrections as separate commits, so the
   history shows what the authors changed.
4. **Authors' roles (Приложение 1 §4.2).** Proposed split, for Yavor to
   decide: Viktor takes L2, L4 and L7; Yavor or agents under his
   review take L0, L1, L3, L5 and L6; Yavor reviews all Bulgarian.
5. **Docs this plan changes:** `docs/user-guide.md` (language
   setting), `docs/testing.md` (L7 evidence), `docs/third-party-resources.md`
   (`flutter_localizations`), `docs/architecture.md` (localisation),
   `README.md`, `docs/HANDOFF.md`, and the screenshots in
   `docs/screenshots/`.
6. **Time.** With the backend and tutor plans, this adds work before
   the 2027-02-14 freeze, and the IT test is half of the final mark.
   Cut order if time runs short: L6 groups (d), then (b), then (a);
   the interface (L0–L3) and the guides stay.

## 9. Risks

| Risk | Effect | Mitigation |
|---|---|---|
| L1 lands late or conflicts with open UI work | every other L package waits | one owner, small PRs by feature folder, start only on a clean tree |
| Bulgarian strings run longer than English | clipped buttons and titles | L7 overflow tests at 1.6×; translators get length hints in the ARB descriptions |
| Serif has no Cyrillic or no Bulgarian forms | headings in a fallback font | check in L4 first; fall back to Stufe Sans for Bulgarian headings |
| Content translation is larger than estimated | L6 misses the freeze | translate the guides and nouns first; English fallback keeps every screen working |
| Machine-translated grammar sounds wrong | weak 6в score, confused learners | glossary first, bg-check, Yavor reads everything |

## 10. Sources

- Flutter, "Internationalizing Flutter apps":
  https://docs.flutter.dev/ui/internationalization
- Lingohub, "Flutter i18n: a complete guide":
  https://lingohub.com/blog/flutter-i18n-a-localization-guide
- Localazy, "Flutter ARB localization: plurals, placeholders and AI
  translation": https://localazy.com/blog/flutter-arb-localization-localazy
- Unicode CLDR plural rules (Bulgarian: `one`, `other`):
  https://www.unicode.org/cldr/charts/latest/supplemental/language_plural_rules.html
