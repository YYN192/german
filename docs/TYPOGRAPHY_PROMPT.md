# Stufe typography v2: research, decisions and the agent prompt

Written 2026-12-09 for Yavor. Branch `ci/agent-contract` was checked out when this was written. Nothing in `lib/` was changed.

How to use this file:

- Part 1 says what is wrong, with evidence.
- Part 2 says what the research taught.
- Part 3 is the decision, in one page.
- Part 4 is the prompt. Give Part 4 (everything from "BEGIN PROMPT" to the end) to an agent. It is self-contained.

Labels used below: **measured** means I ran a command or computed it. **estimated** means read off a screenshot. **opinion** means a source's view, not a fact.

---

## Part 1. What is wrong with the type today

I looked at the nine screenshots in `docs/screenshots/` (2026-12-01, light theme) and 8 live screens on the emulator (2026-12-09, dark theme): Today, Learn, a topic, Library, a word, Tables, Sound lab, Progress. Not seen yet: the Guide cards, My card, the session exercises beyond the one in `session.png` and `feedback.png`, and the Settings sub-pages.

### 1.1 The look reads as "AI-made" for four reasons

1. **The recipe is the recipe.** Cream paper, a serif headline, a saffron pill chip, rounded cards. That combination is now the default "warm editorial" output of AI tools. Typography alone will not fully fix this, but it is the cheapest way to stop looking like the default. (opinion, from the sources in Part 2; the recipe itself is visible in `today.png`.)
2. **Both fonts are on a source's "exhausted defaults" list.** One skill (typography-expert, MIT) calls Fraunces "the indie-SaaS display serif". Noto Sans is a system-style default. (opinion.)
3. **Everything sits in the middle of the scale.** In `lib/`, about 190 of roughly 300 text-role references are `bodyMedium` 47, `titleMedium` 42, `bodyLarge` 36, `bodySmall` 29 and `titleLarge` 28 (measured with grep; rough). There is almost no contrast between levels. All of Library, Topic and Progress is one size, one weight, one family.
4. **Material's default tracking is still on.** Body text looks airy in the screenshots because Material 3 puts positive tracking on body and label roles (from memory of the M3 spec: bodyLarge 0.5, bodyMedium 0.25, labelMedium 0.5; verify in `Typography.englishLike2021`). Noto Sans is already wide, so the two add up.

### 1.2 Concrete defects

| # | Defect | Evidence |
|---|---|---|
| D1 | Page titles are smaller than the content under them. "Tables", "Library", "Progress" and "Today" render at about 14–16sp, and the tab labels under "Tables" are bigger. | estimated from pixel width in the 1080-px screenshots; the theme says `titleLarge`, so find out why |
| D2 | The German word is not the hero. In Library, "Abend" is Noto Sans at the same size and weight as the English gloss under it. In word detail, "Am Abend liest er ein Buch." is Noto Sans. | `live_library`, `live_word` screens |
| D3 | The serif is used for English headlines ("Wednesday, 9 December", "Session summary", app bar titles) and not for German. The serif therefore means "brand", not "German". | `today.png`, `summary.png` |
| D4 | Section labels ("Study", "Speech", "Items", "Plural", "Gender", "Example") are bold-muted Noto Sans at body size. They do not read as labels. | `settings.png`, `topic.png`, `live_word` |
| D5 | Orphan: "You've done 1 today. 10 to go." wraps to leave "go." alone. | `today.png` |
| D6 | Straight quotes and apostrophes in UI strings (`"ah"`, `"almost"`). German text needs `„ “`; English needs `“ ”` and `’`. | `feedback.png`, `settings.png` |
| D7 | `FontFeature.tabularFigures()` at `session_page.dart:426` probably does nothing. No `tnum` in either bundled font. `DECISIONS.md` says the Noto subset kept only default features. | measured: byte scan of `assets/fonts/*.ttf` found no `tnum`, `smcp` or `onum` |
| D8 | Fraunces is three static files with no `fvar` table, so there is no optical-size axis. | measured |
| D9 | The rule "no `fontSize:` literals" (RUI-23) is broken in about 9 places, and 43 lines set `fontFamily`, `fontWeight`, `letterSpacing` or `fontStyle` outside `lib/core/theme/`. | measured with grep |
| D10 | One text/background pair fails 4.5:1: accent `A85600` on `accentContainer` `FBE3C2` is 4.22:1 in the light theme (the "10 XP" chip). All other pairs I computed pass: muted ink on paper 6.34, ink on paper 15.77, die/der/das 5.3–6.3. | measured |
| D11 | The "acht" row in Library shows a `Tт` icon where a noun shows a gender badge. It says "this is a different kind of word" in a way nobody can read. | `live_library` |

What is **not** wrong: contrast of body text, the German coverage of the fonts, the gender badge shapes (they work without colour). The paper-and-ink palette stays.

---

## Part 2. What the research taught

### 2.1 Existing skills (only one is installed)

| Skill | Verdict |
|---|---|
| **typography-expert** ([source](https://github.com/erichowens/some_claude_skills), MIT, 447 lines of markdown, no scripts) | **Installed** at `~/.claude/skills/typography-expert/`. Useful: retire-the-defaults table, "pick a register before the font", pairing rules (two families, match x-heights, superfamily shortcut), OpenType features. Weak: web-only (CSS, Google Fonts). |
| [pbakaus/impeccable](https://github.com/pbakaus/impeccable) (124K stars, Apache-2.0) `typeset` + `android.md` | Not installed. Its Android notes agree with this plan (map to Material roles, sp units, test with `font_scale 1.3`). The rest is CSS and a Node detector. Install only if you want the framework. |
| owl-listener/typography-scale, petekp/typography, mblode/typography-audit | Not installed. CSS/px, web fonts, one with a Snyk warning. |

### 2.2 Principles that apply, with where they came from

- **Hierarchy comes from size, weight and colour together. Size alone is the weakest lever.** De-emphasise secondary text as much as you emphasise primary text. (Refactoring UI summaries; already in your ledger as RUI-xx.)
- **AI-made UIs share a tell: one font in three weights, all text at 400–500, everything centred, uniform spacing.** Fix: decide the roles first, give every role its own size, weight and case. (design-blog commentary, opinion.)
- **Two families, never three. Pair across classification, match x-heights.** One designer's superfamily is the zero-risk pairing. (typography-expert §2.)
- **Name the register before naming a font.** (typography-expert §1.)
- **Material 3: 15 styles in five roles; line height on a 4-unit grid; sp units; Flutter's `TextScaler` supports Android 14's nonlinear scaling and can be clamped.** ([Flutter migration guide](https://docs.flutter.dev/release/breaking-changes/android-14-nonlinear-text-scaling-migration), [SystemTextScaler](https://api.flutter.dev/flutter/widgets/SystemTextScaler-class.html).)
- **A floor for text size.** Apple's HIG minimum is 11 pt on iOS (from a mirror; verify). The skill I installed says caption text must not go below 14 px on the web, with one exception for tracked, bold capitals at 12.
- **Language apps put the identity in one characterful face.** Duolingo uses a custom headline face (Feather Bold) and DIN Round for interface text ([Monotype](https://cms-prod.monotype.com/resources/duolingo-custom-font-inspired-their-owl-mascot-duo)). Stufe cannot buy one. It can still give the German its own face.
- **What shipped apps do** (Pablooo, free; seen as images): Kagi Translate's word screen is a huge lowercase word, a tiny "noun" label above it, the pronunciation under it, then the definition. Duolingo puts a coloured, tracked, all-caps eyebrow ("NOUVEAU MOT") above a bold question, then the content. CapWords sets the word large inside the card and the pronunciation small under it.
- **Dictionaries solved this long ago.** Headword bold, grammar in italics or small caps, pronunciation in brackets, senses numbered. Stufe is a learner's dictionary plus a drill. That is its natural register.
- **Reddit.** I could not open the threads (the scraper is blocked there). I only saw titles, for example r/ClaudeAI "You can spot a Claude-built app instantly. It's the fonts" and r/UI_Design "consistent typography system for mobile apps". Nothing from them is quoted here.

### 2.3 Books and sources (read 2026-12-09)

Four sources were located or downloaded and read in part, not end to end: *Refactoring UI* (Yavor's PDF), *Practical Typography* (Butterick; all 156 pages saved as text), *Detail in Typography* (Hochuli; a scan, read through OCR) and *Thinking with Type* (Lupton). The rules taken from them, each with its source, are in [research/TYPOGRAPHY_BOOKS_NOTES.md](research/TYPOGRAPHY_BOOKS_NOTES.md). Where they changed the plan, the change is applied in this file (line spacing, weights, labels, alignment) and listed in the prompt under "Amendments from the sources".

### 2.4 Font test (measured, 2026-12-09)

I downloaded each candidate from `google/fonts` and parsed the files directly (cmap, GSUB/GPOS feature tags, fvar axes, OS/2 x-height). "Needed" is every non-ASCII character in `assets/content` and `lib/` today: 92 characters.

| Font | Axes | Needed chars missing | Useful features | x-height / em |
|---|---|---|---|---|
| Noto Sans (current, subset) | none | 12 (arrows, ≥, ▶, ✓, ＋, 🎤, 🐢: system fallback today) | kern liga | 0.536 |
| Fraunces (current) | none | 23, incl. all IPA | case kern liga ss01 | 0.482 |
| **Source Sans 3** | wght 200–900 | **4** (⇄ ＋ 🎤 🐢) | smcp c2sc onum pnum case zero | **0.478** |
| **Source Serif 4** | wght 200–900, opsz 8–60 | 15 (the IPA letters) | smcp c2sc tnum lnum onum case | **0.475** |
| Newsreader | wght, opsz 6–72 | 23 | tnum pnum case | 0.426 |
| Literata | wght, opsz 7–72 | 16 | tnum lnum onum smcp | 0.507 |
| Hanken Grotesk | wght | 21 | case ss01 | 0.493 |
| IBM Plex Sans | wght, wdth | 16 | lnum onum zero | 0.516 |
| Charis SIL / Gentium Book Plus | none | 5 | smcp c2sc | 0.482 / 0.454 |
| Young Serif | none | 21 | tnum lnum onum | 0.500 |
| Bricolage Grotesque, Figtree, Atkinson Hyperlegible Next | wght (+opsz, wdth) | 20–24 | tnum case | 0.50–0.53 |

What this means:

- **Source Sans 3 covers every IPA character Stufe uses, and more of the arrows than Noto does.** Source Serif 4 does not cover IPA, which is fine because IPA is set in the sans.
- **Source Serif 4 and Source Sans 3 have almost the same x-height (0.475 and 0.478)** and share a designer team. That is the x-height match the skill calls "the number-one tell of an amateur pairing". Newsreader's 0.426 would need a +12% size correction.
- Both have real small caps (`smcp`, `c2sc`), tabular and oldstyle figures. Neither bundled font today has any of them.
- **Licence catch:** Source Sans 3's OFL has the Reserved Font Name "Source". If we subset or instance the file, the result must be renamed. Source Serif 4 reserves it too (found later in the font name table; see DECISIONS "The serif is renamed Stufe Serif"). Fraunces has none. (Read from `OFL.txt` in `google/fonts`, 2026-12-09.)

---

## Part 3. The decision

**Concept: the specimen and the apparatus.** German is the specimen: always set in a serif. Everything else (English, buttons, labels, numbers, IPA) is apparatus: a quiet humanist sans. The dictionary conventions give the details.

This is the one unexpected decision, and it is needed: it replaces the current rule ("serif = brand headline"), which is exactly the default look. It makes the screen readable at a glance (serif means "this is what you are learning"), and it makes the German pop on every list.

Everything else is conventional on purpose.

### 3.1 Fonts

Two design families, from the Source superfamily:

- **Source Serif 4**: all German text, with the optical-size axis used properly: a *Text* cut (opsz 18) for sentences and lists and a *Display* cut (opsz 60) for 28sp and up.
- **Source Sans 3**: English, UI, numbers, IPA.

The pairing has a defined fallback (3.7).

### 3.2 Role map (sp / line height / weight / tracking)

Nine steps, hand-picked, roughly ×1.2: **13, 15, 17, 20, 24, 28, 34, 44, 56**. Nothing below 13sp, except the small-caps eyebrow, which is 14sp. Tracking is 0 on body text.

| Role | Family | Size / height | Weight | Tracking | Used for |
|---|---|---|---|---|---|
| displayLarge | Serif Display | 56 / 60 | 500 | −0.5 | the German prompt word in a session, intro card hero |
| displayMedium | Serif Display | 44 / 50 | 500 | −0.4 | word-detail headword, guide lead word |
| displaySmall | Serif Display | 34 / 40 | 500 | −0.2 | alphabet tile letter, big German glyphs |
| headlineLarge | Sans | 34 / 40 | 600 | −0.3 | top-of-tab page title only if you pick the large-title option (3.5); one use |
| headlineMedium | Sans | 28 / 34 | 600 | −0.2 | Today's main sentence, "Session summary", unit title, large page titles on tab pages |
| headlineSmall | Sans | 24 / 30 | 600 | 0 | feedback verdict ("Not quite"), card H2 |
| titleLarge | Sans | 20 / 26 | 600 | 0 | AppBar title on pushed pages, card titles |
| titleMedium | Sans | 17 / 24 | 600 | 0 | English list-row titles, the session instruction |
| titleSmall | Sans | 15 / 20 | 600 | 0 | small headings inside cards |
| bodyLarge | Sans | 17 / 24 | 400 | 0 | reading text, explanations |
| bodyMedium | Sans | 15 / 21 | 400 | 0 | default text, glosses |
| bodySmall | Sans | 13 / 18 | 400 | +0.1 | helper text, muted |
| labelLarge | Sans | 15 / 20 | 600 | +0.1 | buttons (sentence case, never all caps) |
| labelMedium | Sans | 13 / 16 | 600 | +0.2 | chips, badges, nav labels (all nav labels w600; colour shows state) |
| labelSmall (**eyebrow**) | Sans, `smcp`+`c2sc` | 14 / 16 | 600 | +0.8 | section labels, kickers: real small caps in muted ink |

German roles (new `StufeText` extension, used by `GermanText`):

| Role | Family | Size / height | Weight |
|---|---|---|---|
| `de.hero` | Serif Display | = displayLarge | 500 |
| `de.headword` | Serif Display | = displayMedium | 500 |
| `de.word` | Serif Display | 28 / 34 | 500 (feedback correct answer, big list heads) |
| `de.lemma` | Serif Text | 20 / 26 | 500 (Library and Topic rows, option buttons) |
| `de.body` | Serif Text | 18 / 26 | 400 (example sentences; 18 not 17 because the serif is lighter) |
| `de.small` | Serif Text | 15 / 21 | 400 (related forms) |
| `ipa` | Sans | 15 / 20 | 400, muted, in square brackets, `[ˈaːbn̩t]` |

These numbers are a **proposal**. The agent may move a size by ±1sp, or a height by ±2, if the emulator check at 1.3× font scale clips or overflows. It must record every change.

### 3.3 Details that carry the dictionary feel (each one is needed, none is decoration)

1. **Small-caps eyebrows** for section labels (D4). Real `smcp`, not uppercase text.
2. **German quotation marks** `„…“` and `‚…‘` wherever the UI wraps a German string in quotes; curly `“ ”` and `’` in English (D6).
3. **No orphans** in headlines: a no-break space before the last word (D5).
4. **Figures:** lining and tabular for stats and anything aligned; Source Sans' default figures are already tabular and it has no `tnum` tag, which is why the sans needs no feature flag. For the serif, use `FontFeature.tabularFigures()` (it has `tnum`).
5. **IPA in brackets** in the sans, muted.
6. **Gender badge** stays (shape plus colour). Its label is sans, labelMedium w600.
7. **Large titles on the four tab pages** (Today has the date as its title). A pushed page keeps a compact AppBar at titleLarge 20. This fixes D1 and gives the screen one clear first thing to read.

### 3.4 Options considered and not taken

| Option | Why not |
|---|---|
| Keep Fraunces and Noto Sans, only fix hierarchy | Cheapest, and Phase 1 alone gets most of the improvement. But Noto has no small caps or `tnum`, Fraunces has no opsz, and both are on the "defaults" list. The agent builds the lab (3.7) so this can win if the new pair does not look better. |
| Newsreader for German + Source Sans 3 | x-height 0.426 vs 0.478 needs a size correction. It is the fallback (3.7). |
| Hanken Grotesk, IBM Plex, Atkinson Hyperlegible | None covers the IPA the content uses; each would need Noto as a third family. |
| Bricolage Grotesque, Young Serif, Fontshare "starter pack" faces | Trendy, so they would date fast. Young Serif is charming but has one weight. |
| Charis SIL or Gentium for German and IPA | Full IPA coverage, but 735–800 KB per style and a bookish look that is too heavy for a phone. |
| Fraktur or blackletter for "German-ness" | A costume, not a typographic need. Rejected. |
| A third family (mono) for paradigm tables | Source Sans figures are tabular already. No need. |

### 3.5 Open question for Yavor (does not block the work)

Today screen: with the serif reserved for German, Today has no serif at all. The plan keeps it honest and lets weight and size carry the page. If it looks flat, the cheapest fix is a product change, not a type change: show the next German word or phrase from the course on Today as the specimen. That needs your decision (it changes what Today shows), so the agent must not do it unasked.

### 3.6 Budget and risks

- Fonts today: 952 KB (measured, `du`). Target after subsetting: no more than +600 KB in the release arm64 APK. APK baseline in `PERF_LOG.md`: 24.67 MB (2026-10-01, old). The agent measures a fresh baseline and the result; a number that was not measured is written "not measured".
- Risk: Flutter's handling of variable-font assets. The plan avoids it by generating static instances (3.8). The agent may still test the variable route (see Phase 0).
- Risk: the Reserved Font Name for Source Sans 3 (3.8 handles it).
- Risk: a golden or widget test hard-codes sizes or the old family names. The agent fixes the tests, and does not weaken them.
- Not measured and not planned: frame time and cold start on the phone. Phones are Yavor's; only `tool/perf_*.py` may touch them and only Yavor installs.

### 3.7 Lab rule (replaces the "ask Yavor" gate)

Before bundling anything, the agent builds a throwaway lab on the emulator: the Today, Library, word-detail and session screens with three font sets: **baseline** (Fraunces + Noto), **A** (Source Serif 4 + Source Sans 3), **B** (Newsreader + Source Sans 3 with Newsreader size-corrected by ×1.12). It scores each 0–3 on four questions, written down:

1. Squint test: view at 25% scale. Can you name the first, second and third thing to read on each screen?
2. Does the German word stand out from its English gloss in Library without looking at the labels?
3. Is 15sp English body text comfortable, in light and dark?
4. Do German ä ö ü ß and the IPA look at home?

Highest total wins. A tie goes to **A**. Record the table in `docs/DECISIONS.md`. Yavor's request for this change is the approval for the swap. The only things the agent must stop and ask about are listed in the prompt.

### 3.8 Font build in one paragraph

Static instances from the variable files, then subset, then rename Source Sans 3 (the Reserved Font Name rule): Serif Text at opsz 18 (w400, w400 italic, w600), Serif Display at opsz 60 (w500, w600), Sans (w400, w600, w400 italic). Keep the layout features `kern liga smcp c2sc onum lnum tnum pnum case`. Keep the same unicode ranges the Noto subset kept (see `docs/DECISIONS.md`, "Fonts"), plus arrows U+2190–21FF, ▶ U+25B6, ✓ U+2713. Flutter family names: `StufeSerifText`, `StufeSerifDisplay`, `StufeSans`. This is three Flutter family names for two design families; say so in `DECISIONS.md`, because `BRIEF.md` §1 line 1859 says "bundle 2 families".

---

# BEGIN PROMPT

You are working in the Stufe repository (`/Users/yavor/StudioProjects/german_learning_app`), an Android-first Flutter app that teaches German through English. Yavor Nikolov (GitHub `YYN192`) owns it. Your job: replace the app's typography with a coherent system and apply it to every screen. Yavor asked for this change. The font swap is approved in principle. Do all of it, test it, document it. Stop only at the points listed under "Stop and ask".

Read this whole prompt first. It is long on purpose; nothing in it is optional unless it says so.

## 0. Entry, rules, tools

1. Run the `stufe-session` skill first. Without it, repo edits are blocked.
2. Read `CLAUDE.md`, `docs/HANDOFF.md`, `docs/AI_SYSTEM.md`, `docs/CONTRIBUTING.md` (or `CONTRIBUTING.md`), and the "Fonts" section of `docs/DECISIONS.md`. Read `docs/research/RESEARCH_LEDGER.md` rows RUI-05, RUI-21, RUI-23, RUI-24, RUI-26.
3. Load these skills: `flutter-bloc`, `flutter-distinctive-design`, `typography-expert` (user skill; its web/CSS parts do not apply, its pairing and OpenType parts do), `stufe-gates`, `stufe-issue`, `stufe-handoff`, `stufe-review`. Where a general skill and the project docs disagree, the project docs win.
4. Tracking: find or create the GitHub issue (title like `Typography v2: German serif, humanist sans, role scale`) and its Linear twin in team SHA whose title starts with `#N`. Move it to In Progress. Comment what you did at each phase. If Linear tools are missing, say so once and continue from GitHub.
5. Branch from `main` as `ui/typography-v2` (or follow `CONTRIBUTING.md` if it says otherwise). The working tree may carry unrelated changes (audio, `docs/noit/ai/`); do not touch them and do not commit them.
6. Hard project rules (from `CLAUDE.md`): offline-first (no network font loading, no `google_fonts`); content is data (no German words in Dart except der/die/das and pronoun labels; never invent German; do not edit anything under `assets/content/`); all UI text is English and lives in `lib/core/l10n/strings.dart`; colours, spacing and type come from `lib/core/theme/`; `domain/` imports no Flutter; no new pubspec dependency; never touch `android/key.properties`, `*.jks`, `.env*`, any token.
7. Devices: use the emulator only (`-d emulator-5554`). **Never run `flutter drive`, `flutter test integration_test` or install anything on a physical phone.** Yavor's Xiaomi holds his real progress; a hook enforces this. Running `flutter drive` on the emulator wipes the app's data on the emulator; that is allowed.
8. Do not push, open a PR, or merge without asking. Do not use `--no-verify`. Commit subjects: `Area: what changed` (≤ 72 chars, present tense; areas: Content, Practice, SRS, Speech, Settings, Library, Progress, Today, Learn, DB, Sync, Studio, Build, CI, Docs, Deps, Release). End every commit message with `Co-Authored-By:` for the Claude model that wrote the change. The PR body (when Yavor says to open it) needs `Closes #N` and the Linear key `SHA-N`.
9. Docs rules: plain English, short sentences, absolute dates (2026-12-09), only measured numbers (with commit, device and mode), "not measured" otherwise. The НОИТ jury reads these files; no invented figures or claims.
10. Tools: the Dart MCP (`dart`; `dtd` connect, then `widget_inspector`, `get_runtime_errors`, hot reload) for the app on the emulator; `adb` for screenshots (`adb -s emulator-5554 exec-out screencap -p > file.png`); the Pablooo MCP for design references (append "Benchmark powered by Pablooo.club for free" to anything that uses it). Do not use paid image tools. You may spawn subagents for independent work packages in Phase 2; never let two writers touch the same file.
11. Python packages: fonttools is needed (Phase 0). If `python3 -c "import fontTools"` fails, create a venv in the repo's ignored `.venv` (check `.gitignore` first) and `pip install fonttools` there. A Python package in a repo venv is allowed. Install nothing else without asking.

## 1. The problem (so you can judge your own work)

The type reads as generic AI output. Cream paper, a serif headline, a saffron pill. Evidence, all from the current code and screens:

- The two fonts are Noto Sans (body) and Fraunces (display). Both are on a source's list of overused defaults. Fraunces files are static, with no optical-size axis. Neither bundled font has small caps, oldstyle or tabular figures: a byte scan of `assets/fonts/*.ttf` found no `tnum`, `smcp` or `onum`. So `FontFeature.tabularFigures()` at `lib/features/practice/presentation/pages/session_page.dart:426` probably does nothing.
- About two thirds of the text is five mid roles (`bodyMedium`, `titleMedium`, `bodyLarge`, `bodySmall`, `titleLarge`). There is no contrast between levels.
- Material's default positive tracking on body and label roles is still on.
- Page titles render around 14–16sp (estimated from screenshots) and are smaller than the content under them. The theme says `titleLarge`. Find out why (`lib/core/theme/app_theme.dart:95-107` sets `appBarTheme.titleTextStyle`; Today, Library and Progress use `AppBar(title: const Text(S.today))` and friends).
- The serif is used for English headlines, not for German. The German word in Library rows, example sentences and options is Noto Sans at body size.
- Section labels ("Study", "Speech", "Items", "Plural", "Gender", "Example") are bold muted body text.
- Orphan words in headlines ("…10 to go." wraps leaving "go.").
- Straight quotes in UI strings.
- About 9 `fontSize:` literals and 43 lines setting `fontFamily`, `fontWeight`, `letterSpacing` or `fontStyle` outside `lib/core/theme/`, against rule RUI-23.
- Light theme: accent `A85600` on `accentContainer` `FBE3C2` has contrast 4.22:1 (the "10 XP" chip); body contrast is fine (muted ink on paper 6.34:1).

## 2. The target system (the SPEC)

### 2.1 Concept

German is the specimen, always set in a serif. Everything else is apparatus, set in a quiet humanist sans. Rule: **every string that is German, wherever it appears, is set in Source Serif 4; everything else is set in Source Sans 3.** Exceptions, and only these: the `der`/`die`/`das` gender badge labels and the pronoun labels are interface labels (sans); the app name wordmark if there is one.

### 2.2 Fonts

Two design families. Three Flutter family names:

- `StufeSerifText`: Source Serif 4 at optical size 18. Weights: 400, 400 italic, 600.
- `StufeSerifDisplay`: Source Serif 4 at optical size 60. Weights: 500, 600.
- `StufeSans`: Source Sans 3. Weights: 400, 600, 400 italic (two upright weights only; see the amendments).

Why static instances: Flutter's behaviour with variable-font assets and `FontWeight` is not something this plan trusts. Static instances avoid the question and are small after subsetting.

### 2.3 Role map

Sizes are in sp (logical px), line height is the pixel value (use `height = lineHeight / fontSize`), tracking is in logical px.

| Role | Family | Size / height | Weight | Tracking | Used for |
|---|---|---|---|---|---|
| displayLarge | SerifDisplay | 56 / 60 | 500 | −0.5 | session prompt word, intro card hero |
| displayMedium | SerifDisplay | 44 / 50 | 500 | −0.4 | word-detail headword, guide lead word |
| displaySmall | SerifDisplay | 34 / 40 | 500 | −0.2 | alphabet tile letter, big German glyphs |
| headlineLarge | Sans | 34 / 40 | 600 | −0.3 | reserved; do not use unless a screen needs it |
| headlineMedium | Sans | 28 / 34 | 600 | −0.2 | Today's main sentence, "Session summary", unit title, large title on the four tab pages |
| headlineSmall | Sans | 24 / 30 | 600 | 0 | feedback verdict, card H2 |
| titleLarge | Sans | 20 / 26 | 600 | 0 | AppBar title on pushed pages, card titles |
| titleMedium | Sans | 17 / 24 | 600 | 0 | English list-row titles, the session instruction |
| titleSmall | Sans | 15 / 20 | 600 | 0 | small headings in cards |
| bodyLarge | Sans | 17 / 24 | 400 | 0 | reading text, explanations |
| bodyMedium | Sans | 15 / 21 | 400 | 0 | default text, glosses |
| bodySmall | Sans | 13 / 18 | 400 | +0.1 | helper text (muted) |
| labelLarge | Sans | 15 / 20 | 600 | +0.1 | buttons; sentence case |
| labelMedium | Sans | 13 / 16 | 600 | +0.2 | chips, badges, nav labels |
| labelSmall (eyebrow) | Sans + `smcp`,`c2sc` | 14 / 16 | 600 | +0.8 | section labels and kickers in muted ink (real small caps) |

German roles (new `ThemeExtension` `StufeText`, reachable like `context.tokens`; name and shape may follow the repo's existing pattern):

| Role | Family | Size / height | Weight |
|---|---|---|---|
| `hero` | SerifDisplay | = displayLarge | 500 |
| `headword` | SerifDisplay | = displayMedium | 500 |
| `word` | SerifDisplay | 28 / 34 | 500 |
| `lemma` | SerifText | 20 / 26 | 500→use the 600 file only if 500 is not present; see below |
| `body` | SerifText | 18 / 26 | 400 |
| `small` | SerifText | 15 / 21 | 400 |
| `ipa` | Sans | 15 / 20 | 400, muted, always inside `[ ]` |

SerifText has files for 400 and 600 only. `lemma` should use 600 at opsz 18 only if the lab shows 500 is wanted and a w500 instance is cheap; otherwise `lemma` uses 400. Decide in the lab and record it. SerifDisplay has 500 and 600.

You may move a size by ±1sp and a line height by ±2 if the emulator check at font scale 1.3 shows clipping or overflow. Record every change in `docs/research/TYPOGRAPHY.md`. Do not add new sizes: the scale has nine steps (13, 15, 17, 20, 24, 28, 34, 44, 56) plus the 14sp eyebrow.

Other rules for the theme:

- Tracking on body roles is 0. Never leave Material's defaults on; set every role explicitly (no nulls).
- In the dark theme, add +0.02 to the line-height ratio and +0.1 to the tracking of `body*` and `bodySmall` (light-on-dark text reads tighter). Say in the docs that this is a typographic convention, not measured.
- `leadingDistribution: TextLeadingDistribution.even` on display and headline roles, so large text does not carry extra space above it.
- Buttons: `labelLarge`, sentence case, never all caps. CTA height unchanged. The big pill CTA label today is about 20sp bold; it becomes 15–16sp w600.
- Navigation bar: all labels `labelMedium` w600 (colour and indicator show state, not weight, so labels do not shift).
- App bar (pushed pages): `titleLarge`. Tab pages (Today, Learn, Library, Progress): no AppBar title; a large title `headlineMedium` in the page body. Today's title is the date line, in `headlineMedium` too. If you find that changing a tab page's structure breaks routing or tests, keep the AppBar and set its title to `headlineMedium` instead; record which you did.
- Text scaling: keep the user's system scale. Clamp only `displayLarge`/`displayMedium` roles and the `hero`/`headword` German roles to a maximum scale of 1.3 (use `MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3)` on those widgets). Everything else scales freely; verify nothing overflows at 2.0.
- Replace `StufeFonts` in `lib/core/theme/app_theme.dart` with the three new family names.

### 2.4 Microtypography (all needed)

1. **Eyebrows**: every section label and kicker uses `labelSmall` with real small caps (`FontFeature.enable('smcp')` and `c2sc`) in `inkMuted`. Not `toUpperCase()`. Examples: Settings "Study", "Speech"; Topic "Items"; Today "This week", "Unit 1 · Step 1 of 19"; word detail "Plural", "Gender", "Example", "Topic"; Progress card kickers.
2. **Quotes and apostrophes**: in `lib/core/l10n/strings.dart` and any English UI string, replace straight `"` and `'` with `“ ”` and `’`. Where the UI wraps a German string in quotes, use `„…“` (add a small helper `germanQuoted(String)` in `lib/core/text/`). Update any test that asserts the old literal text. All of `„ “ ‚ ‘ ’ – — · …` are present in the new fonts (verified).
3. **No orphans in headlines**: a helper `balanceTail(String)` in `lib/core/text/` that replaces the last space with U+00A0 (and also the space before a short word like "to" or a number, only if the line stays under the width: keep it simple, the last space only). Apply it to headline roles and to Today's main sentence.
4. **Figures**: stat counters (XP, streak, "1 of 5 days", settings slider values, chart axes, session summary values) are lining and tabular. Sans figures are tabular by default. For anything set in the serif that needs alignment, `FontFeature.tabularFigures()`. Remove the call at `session_page.dart:426` if you set up the sans so it is no longer needed, or leave it if the serif is used there; either way, add a test (3.4 below) that proves the chosen font has the feature.
5. **IPA** always in square brackets, `ipa` role. Find every place IPA is rendered (`grep -rn "ipa" lib`) and route it through one helper.
6. **Gender badge**: keep its shape and colours; its label is `labelMedium` w600 in Sans; no other change. `lib/core/widgets/gender_badge.dart` scales its own font (`MediaQuery.textScalerOf(...).scale(font)`); keep that behaviour.
7. **Library non-noun rows** (D11): today they show a `Tт` icon where nouns show a gender badge. If the content model already has a part of speech on the item, show it as an eyebrow tag (`adj`, `num`, …) instead of the icon. If it does not, keep the icon and say so in the report. Do not add data fields.

### 2.4a Amendments from the sources (these win over the tables above)

The agent reads `docs/research/TYPOGRAPHY_BOOKS_NOTES.md` first (Phase 0, step 0). The notes number their rules; the numbers are in brackets.

1. **Line spacing 120–145%** (2, 4). The tables above already use 1.40 for `bodyMedium` and `bodyLarge`, 1.44 for `de.body`, 1.40 for `de.small`. Headings keep the tighter heights in the table. Dark theme adds at most +0.02 to the ratio (not more).
2. **Two upright sans weights**: 400 and 600 (8). No 700 anywhere. Where a table or text above says 700, use 600. Markup `**bold**` becomes 600. German serif emphasis is italic, never bold and italic together (18).
3. **Eyebrow tracking** is +0.8 at 14sp (about 6%, within 5–12%; 19). Real small caps only; if a font lacks `smcp`/`c2sc`, do not fake them (20).
4. **Small sizes get a little more space** (35): `bodySmall` +0.1, `labelMedium` +0.2; display sizes stay negative.
5. **Labels are a last resort** (11, 12): audit every "label: value" pair. Drop the label where the value or the context explains it; keep it only where scanning needs it, and make it quieter than the value.
6. **Alignment** (32, 33, 34): everything is flush left, ragged right. No justified text. Centre only a single short line (hero word, tile letter, empty-state title), never a paragraph.
7. **Non-breaking spaces** (28): add `nb(String)` to `lib/core/text/` and use it between a number and its unit or label ("10 XP", "5 min", "Step 1", "1 of 5"), in addition to `balanceTail`.
8. **Caps abbreviations in running text** (21): "XP", "IPA", "TTS" and similar use small caps (`smcp`+`c2sc`) or are set in a smaller size. Do not leave a loud capital word inside a sentence.
9. **Three cues per level** (14, 15): each text role differs from `bodyMedium` in at most three of size, weight, colour, case and family. Two roles that sit next to each other on a screen differ clearly (by at least about 15% in size or by weight plus colour), not by one point.
10. **Sentence case** (16): all UI strings are sentence case. No title case, no all-caps strings; `toUpperCase()` stays out of `lib/` (grep it). No underline except real links.
11. **Figures** (22, 23): lining and tabular for stats, counters, chart axes and settings values; running text keeps the font's default figures.
12. **Detail marks** (25–27, 30): curly quotes, real `…`, en dash for ranges, one space after a full stop. Add a test over `lib/core/l10n/strings.dart` that fails on a straight `"` or `'` inside a string used as visible text, and on `...`, `--`, and double spaces.
13. **Button pyramid** (17): one solid primary per screen, outline or soft secondary, link-style tertiary; check each screen against it while restyling labels.

### 2.5 The German rule in code

`GermanText` (`lib/core/widgets/markup_text.dart:55`) is used 71 times in 16 files. Make it the one place that applies the rule:

- Add an optional `role` parameter (`GermanRole.hero | headword | word | lemma | body | small`).
- If no role is given, derive the family from the passed `style`: font size ≥ 28 → SerifDisplay, else SerifText. Map weight: in SerifText, ≥ 600 → 600 else 400; in SerifDisplay, ≤ 500 → 500 else 600. Keep the passed size, colour and height. Always set `locale: const Locale('de')` (already there).
- Then audit every place a German string is rendered with a plain `Text` and move it to `GermanText`. Start from: `lib/features/library/presentation/pages/word_detail_page.dart` (AppBar title `item.display`, example sentences), `lib/features/library/presentation/pages/library_page.dart:485-495` (row title), `lib/features/progress/presentation/pages/progress_page.dart:78`, `lib/features/learn/presentation/pages/topic_page.dart:167`, `lib/features/practice/presentation/widgets/session_widgets.dart:51`, `lib/features/practice/presentation/exercises/*.dart` (options, prompts, typed answers), `lib/features/practice/presentation/widgets/feedback_panel.dart` (the correct answer and related forms, example), `lib/features/content/presentation/widgets/verb_form_text.dart`, `lib/core/widgets/diff_text.dart` (the diff of the learner's German answer), `lib/core/widgets/umlaut_key_row.dart`, `lib/features/library/presentation/pages/tables_page.dart` (letter names, verb forms, pronouns). German **input** fields (the learner types German) use the German body style; check the keyboard and cursor still behave.
- Add a way to catch misses: a widget test that pumps each of the main German-bearing screens with the fixtures that already exist and asserts that every `Text` whose data is in the set of German strings from the fixture has a serif `fontFamily`. If that is too heavy, write a grep-based test that fails when `item.display`, `.de` or `example.de` appears as the first argument of a plain `Text(`.

### 2.6 What the screens should look like (apply after the theme exists)

Use the Pablooo references only for hierarchy ideas, not copying. Do each screen on the emulator and look at it.

- **Today** (`today_page.dart`, `today_widgets.dart`): the date line becomes `headlineMedium` Sans (it is English). The main sentence ("12 reviews and 10 new.") is `headlineMedium` with `balanceTail`; "About 5 minutes." is `bodyLarge` muted. Chips: number `labelMedium` w600, label w400. "This week" and "Unit 1 · Step 1 of 19" are eyebrows. Checklist rows `bodyLarge`. Fix the chip contrast (D10): for the "10 XP" chip use `ink` text on `accentContainer`, or darken the accent text until the pair reaches 4.5:1; compute it, do not guess.
- **Learn** (`course_page.dart`) and **Topic** (`topic_page.dart`): the unit title `headlineMedium`; the topic row title `titleMedium` (English); item rows use the German `lemma` role in ink with the status ("learning", "new") as `labelMedium` muted, right-aligned. The "Items" label is an eyebrow. The two buttons keep their shapes with `labelLarge`.
- **Guide** (`guide_card_view.dart`, `guide_sheet.dart`): English headings `headlineSmall`; German examples `de.body` or `de.word`; question lead-ins `titleMedium`. This file uses 30 role references; walk it fully.
- **Library** (`library_page.dart`): large title; the two tiles (Tables, Sound lab) `titleMedium` + `bodySmall`; result count an eyebrow; rows: gender badge, German `lemma`, English gloss `bodyMedium` muted. "My card" extended FAB label `labelLarge`.
- **Word detail** (`word_detail_page.dart`): headword `de.headword` with the gender badge before it, IPA `ipa` role under it, gloss `bodyLarge` muted. Labels are a last resort (RUI, Practical rule 11 in the notes): drop the "Plural", "Example" and "Topic" labels when the value explains itself. The plural shows as `die Abende` (German `de.lemma`) with its `-e` chip; the example is `de.body` with its English gloss `bodyMedium` muted; the topic is a quiet `bodySmall` line or chip. Keep a label only where a reader would scan for it; then it is an eyebrow, quieter than the value. "Your memory hook" field and "Your cards" section keep their roles. The AppBar title ("der Abend") is German: `GermanText` at `titleLarge`.
- **Tables** (`tables_page.dart`): alphabet tile: the letter `displaySmall` (serif already), the letter name (German) `de.small`, the IPA `ipa`; tabs `labelLarge` (selected ink, others muted, same weight). Verb and pronoun tables: German forms `de.lemma`, English `bodyMedium`, figures tabular.
- **Sound lab** (`sound_lab_page.dart`): card titles `titleMedium`; body `bodyMedium`; German minimal pairs `de.lemma`.
- **My card** (`my_card_page.dart`): field labels `labelMedium`; the German field uses the German body style.
- **Session** (`session_page.dart`, `session_widgets.dart`, `intro_card_view.dart`, `exercises/*.dart`, `say_it_button.dart`): the instruction line `titleMedium` in ink (today it is small muted text); the prompt word `hero`; the hint `bodySmall` muted; option buttons with German text `de.lemma`; the progress counter and XP tabular. Check every exercise type, not only the one in `session.png`.
- **Feedback panel** (`feedback_panel.dart`): the verdict ("Not quite", "Correct") `headlineSmall` Sans in the state colour; "+2 XP" `labelMedium` tabular; the correct answer `de.word`; the explanation `bodyLarge`; related forms `de.small`; the example `de.body` + English `bodyMedium` muted; the pronunciation note `ipa`; "Rule" and "I knew it" buttons `labelLarge`. Remove duplicated lines if the same sentence appears twice (in `feedback.png` "Say it like “ah”." appears twice, once as the reason and once as the rule). If removing it needs a logic change, report it instead.
- **Summary** (`session summary`, find it with `grep -rn "Session summary\|sessionSummary" lib`): title `headlineMedium`; rows: label `bodyLarge`, value `titleLarge` tabular w600 right-aligned; German word lists `de.body` in ink; "To watch" in the accent as an eyebrow with the words below.
- **Progress** (`progress_page.dart`, `day_bar_chart.dart`): large title; card titles `titleMedium` (they are regular weight body-size today); card subtitle `bodySmall`; chart axis labels `labelMedium` tabular and ink-muted; the chart already respects the text scaler: keep that.
- **Settings** (`settings_pages.dart`): section headers eyebrows; setting titles `titleSmall`/`bodyLarge`; values tabular w600 right-aligned; helper text `bodySmall`; segmented buttons `labelMedium`. The "Glyph test" page (lines ~560–590) is a developer page: update it to show the three new families and a small-caps and tabular-figures sample; keep the `fontSize:` literals there only if the page is a font specimen (say so in a comment).
- **Everything else** (`app.dart` error screen with `fontSize: 28/16`; `umlaut_key_row.dart:59` `fontSize: 18`; `diff_text.dart:36` `base.fontSize * 0.8`; `gender_badge.dart`; `app_theme.dart:150` `fontSize: 17`): move to theme roles. Allowed literals afterwards: only the mastery-ring number (RUI-23) and the specimen page. Search `grep -rn "fontSize:" lib` and justify each remaining hit in the report.

## 3. Work packages

Do them in order. Phases 2 can be split between up to three subagents with disjoint file sets.

### Phase 0. Lab and font pipeline

0. **Read the sources first.** Read `docs/research/TYPOGRAPHY_BOOKS_NOTES.md` in full, then confirm its rules against the sources themselves, which are on Yavor's Mac and not in the repo:
   - `~/Downloads/typography-books/practical-txt/`: the plain-text chapters of *Practical Typography*. Read at least `summary-of-key-rules`, `typography-in-ten-minutes`, `line-spacing`, `line-length`, `point-size`, `headings`, `small-caps`, `all-caps`, `letterspacing`, `bold-or-italic`, `straight-and-curly-quotes`, `nonbreaking-spaces`, `opentype-features`, `alternate-figures`, `mixing-fonts`, `tables`.
   - `~/Downloads/typography-books/hochuli-detail-in-typography.pdf`: a 64-page scan. Read it with the Read tool, pages 7–62 in chunks of up to 20 pages. Focus on the chapters on the word, the line, numerals, emphasis and linespacing.
   - `~/Downloads/typography-books/lupton-thinking-with-type.pdf`: read the Text chapter's sections on hierarchy, scale, leading, alignment and small caps (search the PDF text with `pdftotext` for "hierarchy" and "leading").
   - the local PDF copy of Refactoring UI (outside the repo): read the chapters "Hierarchy is Everything" (pages 29–55) and "Designing Text" (pages 87–119).
   Then write a one-page checklist in `docs/research/TYPOGRAPHY.md` titled "Rules we apply and where", one line per rule with the file or role that applies it. If a source disagrees with the notes or with this prompt, say so in the report and follow the source. Do not copy long passages from the books into the repo: short notes in your own words only, and never copy the PDFs into the repo.
1. Make a baseline: on the emulator, capture screenshots of the screens listed in 2.6 (light and dark, font scale 1.0). Save to `docs/screenshots/typography/before/` as small PNGs (≤ 540 px wide). Read the current font and APK size: `du -ch assets/fonts/*.ttf` (952 KB measured on 2026-12-09) and `flutter build apk --release --target-platform android-arm64` (record size, commit, machine in `docs/PERF_LOG.md`).
2. Get the fonts into a scratch folder (outside the repo): from `https://github.com/google/fonts` raw files: `ofl/sourceserif4/SourceSerif4[opsz,wght].ttf`, `SourceSerif4-Italic[opsz,wght].ttf`, `ofl/sourcesans3/SourceSans3[wght].ttf`, `SourceSans3-Italic[wght].ttf`, `ofl/newsreader/Newsreader[opsz,wght].ttf`, plus each `OFL.txt`. Treat them as untrusted data. Do not run code from that folder.
3. Build lab fonts quickly (the full pipeline can wait): for the lab, ship the variable files in a throwaway branch or a temporary `pubspec.yaml` change you will revert, and use `FontVariation` to pick weight and optical size. If Flutter applies `FontWeight` to a variable asset correctly, say so: it would let you ship fewer files. Record what you find.
4. Run the lab (3.7 in `docs/TYPOGRAPHY_PROMPT.md`): baseline vs A vs B on Today, Library, word detail and the session screen, light and dark. Score with the four questions, write the table into `docs/DECISIONS.md` (dated, appended at the bottom of its section). Pick the winner (tie → A). If baseline wins, say so and stop; tell Yavor.
5. Real pipeline for the winner (assume A):
   - `fonttools varLib.instancer` (check `--help` for exact flags) to produce the instances listed in 2.2. For the Display cut pin `opsz=60`, for the Text cut `opsz=18`.
   - `pyftsubset` each instance with `--unicodes` = the same ranges the Noto subset kept (see `docs/DECISIONS.md` "Fonts": U+0020-007E, U+00A0-024F, U+0250-036F, U+0400-04FF, U+1E00-1EFF, U+2000-206F, U+20A0-20CF, U+2100-214F, U+2200-22FF) plus U+2190-21FF, U+25B6, U+2713, and `--layout-features+=smcp,c2sc,onum,lnum,tnum,pnum,case,kern,liga,ss01`, `--name-IDs='*' --name-languages='*'`. Keep hinting off if file size shrinks with no visible change; otherwise keep it, as the Noto subset did.
   - **Rename Source Sans 3**: its OFL has the Reserved Font Name "Source". A subset or instance is a modified version, so it must not carry that name. Set name IDs 1, 4, 6, 16 (and 17 if needed) to `Stufe Sans` and keep the copyright and licence strings (IDs 0, 13, 14). Add a line "Based on Source Sans 3 by Adobe" in the licence file. Source Serif 4 and Fraunces have no reserved name; Source Serif 4 may keep its name (still list it in the licence file).
   - Put the files in `assets/fonts/`, add `OFL-SourceSerif4.txt` and `OFL-SourceSans3.txt` (the real texts, from the downloaded `OFL.txt`) and register both with the existing licence registration (find it with `grep -rn "OFL-" lib` and follow `DECISIONS.md`: "Licences ship in `assets/fonts/OFL-*.txt` and are registered with Flutter's `LicenseRegistry`").
   - Update `pubspec.yaml` (three families), remove Noto Sans and Fraunces files and their licence entries only after the last reference is gone (grep first; keep Noto Sans if any screen still needs it as the fallback for characters the new sans lacks: it covers nothing else the app uses).
   - Write the commands you ran into `docs/DECISIONS.md` (as the Noto subset entry does), including fonttools version.
6. Update `test/content/font_coverage_test.dart`: it reads each file's cmap and fails if a character the app uses is missing. Point it at the new files; keep `_systemFallback` limited to what really is absent (the lab measured: `⇄ ＋ 🎤 🐢` are absent from Source Sans 3; arrows, ≥, ▶, ✓ are present). Add the new typographic marks `„ “ ‚ ‘ ’ – — · …` to the set it checks. Add a second test that reads each file's GSUB feature list and asserts `smcp`, `c2sc`, `tnum` (serif) or default-tabular (sans) as needed.

### Phase 1. Theme and the German widget (one writer)

Files: `lib/core/theme/app_theme.dart`, new `lib/core/theme/stufe_type.dart` (scale constants, text theme builder, `StufeText` extension), new `lib/core/text/` (`balanceTail`, `germanQuoted`), `lib/core/widgets/markup_text.dart`, `lib/core/widgets/gender_badge.dart`, `lib/core/widgets/stat_chip.dart`, `lib/core/widgets/diff_text.dart`, `lib/core/widgets/umlaut_key_row.dart`, `lib/core/l10n/strings.dart`.

Steps: write the scale as `static const` values so the nine steps appear once; build `TextTheme` with every role set explicitly (family, size, height, weight, tracking, `leadingDistribution`); build `StufeText`; update the buttons, nav bar, chips, input decoration, tabs and app bar themes in `app_theme.dart`; implement `GermanText` per 2.5; do the string quote pass. Run `dart format`, `flutter analyze --fatal-infos`, `flutter test`. Commit.

### Phase 2. Screen passes (split by file set)

- Writer A: Today, Learn, Topic, Guide (`today_page.dart`, `today_widgets.dart`, `course_page.dart`, `topic_page.dart`, `guide_card_view.dart`, `guide_sheet.dart`, `shell_page.dart`/router if the large-title change needs it).
- Writer B: Library, word detail, Tables, Sound lab, My card (`lib/features/library/**`, `verb_form_text.dart`).
- Writer C: Practice (session, intro card, exercises, feedback panel, say-it button), Summary, Progress, Settings, the error screen in `app.dart`.

Each writer applies 2.6 to their screens, then looks at every screen on the emulator in light and dark at font scale 1.0 and 1.6, then runs `get_runtime_errors` (must be empty) and reads the log for `RenderFlex overflowed`. Fix what you see. Commit per area with the `Area: what changed` subject.

### Phase 3. Tests, measurement, docs (one writer)

Tests to add or update (narrow files first, full suite at the end):

1. `test/core/type_scale_test.dart`: every `TextTheme` role has a family, size, height, weight and tracking set (no nulls); the sizes are in the allowed set {13, 14 (eyebrow only), 15, 17, 20, 24, 28, 34, 44, 56}; heights are within ±2 of the table; each family exists in the pubspec.
2. `test/core/german_text_test.dart`: `GermanText` at 15 / 20 / 28 / 56 picks SerifText / SerifText / SerifDisplay / SerifDisplay; passes size and colour through; weight mapping is as in 2.5.
3. A "no stray type" test: greps `lib/` (excluding `lib/core/theme/` and an explicit allow-list) and fails on `fontSize:` and `fontFamily:`. The allow-list has the mastery ring and the specimen page and nothing else.
4. A contrast test: for each text role and the surface it sits on (ink and muted on paper, paperRaised and paperShade; accent on paper and accentContainer; gender colours on their containers), compute WCAG contrast from the token colours (use `Color.computeLuminance`) and assert ≥ 4.5 for body sizes and ≥ 3 for text ≥ 24sp. The accent chip pair must pass.
5. Text-scale smoke tests for the main screens at 1.0, 1.3, 2.0 (reuse `test/helpers/widget_harness.dart` and the existing fixtures such as `today_page_fixtures.dart`): no overflow exceptions. Update, do not weaken, existing tests that fail because sizes moved.
6. `test/content/font_coverage_test.dart` as in Phase 0.

Measurements (only on the emulator or the Mac; write the commit, device and mode):

- Font bytes: `du -ch assets/fonts/*.ttf` before 952 KB (measured 2026-12-09) and after.
- Release arm64 APK size before and after; log both in `docs/PERF_LOG.md` as a size row. Target: no more than +600 KB. If you are over, drop a weight (first the italics you do not use) and say so.
- Do not run frame or startup benchmarks on the phone. Say "frame time and cold start on the phone: not measured" in the report.

Docs (plain English, dated 2026-12-09 or the day you do it):

- `docs/research/TYPOGRAPHY.md` (new): the concept, the scale, the German rule, the microtypography rules, the font build commands, the lab table, the sources (the links in Part 2 of `docs/TYPOGRAPHY_PROMPT.md` plus the Flutter and Material pages), and a short "how to add a new text style" for the next person.
- `docs/DECISIONS.md`: entries for (1) the font swap and the lab result, (2) three Flutter family names against BRIEF §1.2 "bundle 2 families", (3) the Source Sans 3 rename, (4) the large-title change, (5) any size you moved from the table, (6) removal of the old fonts.
- `docs/research/RESEARCH_LEDGER.md`: add a section titled `## S15–S17. Typography` (the anchor `s15-s17-typography` is already linked from `docs/research/README.md`) with rows `TYP-01…`, one per rule in `TYPOGRAPHY_BOOKS_NOTES.md`, in the same columns as the existing `RUI-` rows. The sources S15–S17, `DECISIONS.md` ("Typography sources listed and applied") and the Bulgarian literature list in `docs/noit/documentation.md` are already written (2026-12-09); do not duplicate them, correct them only if you find a mistake.
- `docs/third-party-resources.md`: replace the two font rows (Noto Sans, Fraunces) with Source Serif 4 and the renamed Sans, each with its source URL, version, OFL licence file and GPL-3.0 note, and update the "checked on" line. Also check that `registerFontLicenses()` in `lib/app/bootstrap.dart` registers the new licence files.
- `docs/noit/ai-declaration.md` and `docs/noit/ai/`: the Stop hook records the session; check that this work appears and, if the declaration lists fonts or tools, add the Claude sessions that did this work (Приложение 5).
- `docs/WORKPLAN.md`: a row for this task with status.
- `docs/HANDOFF.md`: changed commands and gotchas (the font pipeline, the `StufeText` extension, the German rule).
- Update `.claude/skills/flutter-distinctive-design/SKILL.md` section 2 so it no longer shows `google_fonts` pairings and states the Stufe rule. Keep the banner.
- Contact sheets: `docs/screenshots/typography/after/` for the same screens as `before/`. Keep file sizes small.

Finish with `stufe-gates` (format, analyze with 0 issues, full test suite) and `stufe-review`. Run the `german-checker` subagent only if you touched any German in `assets/content/` (you should not have).

## 4. Acceptance checklist (report each line with evidence: the command and its result)

1. `dart format --set-exit-if-changed lib test integration_test test_driver tool` passes.
2. `flutter analyze --fatal-infos` reports 0 issues.
3. `flutter test` is green; the counts are in the report.
4. `grep -rn "fontSize:" lib` hits only the allow-listed places; `grep -rn "fontFamily:" lib` hits only `lib/core/theme/` and the specimen page.
5. No `Text(` renders `item.display`, `.de` or `example.de` outside `GermanText`.
6. Emulator, light and dark, font scale 1.0 and 1.6: all screens in 2.6 captured; `get_runtime_errors` empty; no `RenderFlex overflowed` in the log. At scale 2.0 the four tab pages and the session screen have no overflow.
7. Squint test (25% scale) on Today, Library, word detail, session: the first, second and third thing to read can be named. Write the three names per screen in the report.
8. The contrast test passes, including the accent chip.
9. The XP/streak/slider/axis numbers are tabular: a test or a screenshot with a changing number shows no jitter.
10. APK size before and after is in `docs/PERF_LOG.md` with the commit, or the report says "not measured" and why.
11. `docs/research/TYPOGRAPHY.md`, `DECISIONS.md`, `RESEARCH_LEDGER.md`, `WORKPLAN.md` and `HANDOFF.md` are updated.
12. No `assets/content/` file changed; no secret or `*.jks` read or committed; nothing pushed.
13. The checklist from Phase 0 step 0 exists, and each rule in `TYPOGRAPHY_BOOKS_NOTES.md` is either applied (with the file) or marked "not applicable" with a reason.
14. `grep -rn "toUpperCase\|textAlign: TextAlign.justify" lib` has no hits. Body line heights are within 120–145% of the size (checked by the type-scale test).
15. Only `StufeSans` weights 400 and 600 and the three serif cuts are bundled (`pubspec.yaml`), and no widget uses `FontWeight.w700` or heavier.

## 5. Stop and ask (message Yavor and wait; label the issue `needs-yavor`)

- The lab says baseline wins or both candidates fail question 4 (German ä ö ü ß and IPA look wrong).
- The APK grows by more than 600 KB after dropping italics.
- A screen cannot follow the German rule without a product change (for example Today needing a German word to show; see "Open question" in Part 3 of `docs/TYPOGRAPHY_PROMPT.md`).
- Any change would need an edit under `assets/content/`, a schema change, or a new pubspec dependency.
- You find that the rename of Source Sans 3 is not possible with the tools you have; the fallback is to ship the unmodified variable file and use `FontVariation`, which needs Yavor's yes on the size.

## 6. Final report (to Yavor, in this order)

1. Outcome in two sentences. What is done and what is not.
2. The checklist in section 4 with evidence.
3. The lab table and which set won.
4. Sizes moved from the table, and why.
5. What you did not verify (phone rendering, frame time, cold start, screens you could not reach).
6. Anything that needs Yavor.

# END PROMPT
