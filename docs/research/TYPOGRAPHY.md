# Stufe typography v2

Written 2026-12-09 (#69). Plan and research: `docs/TYPOGRAPHY_PROMPT.md`.
Status 2026-12-09: all phases are done on branch `ui/typography-v2`
(fonts, theme, German widget, every screen, tests, emulator check). The
phone has not been checked (see "Not checked").

## The idea

German is the specimen: every German string is set in Source Serif 4. The
rest is apparatus: Stufe Sans (Source Sans 3), a quiet humanist sans for
English, buttons, labels, numbers and IPA. Exceptions: the der/die/das
badge labels and pronoun labels are interface labels (sans).

## Where things live

| Thing | File |
|---|---|
| Family names, nine sizes, 15 Material roles | `lib/core/theme/stufe_type.dart` |
| German roles (`context.stufeText`: hero, headword, word, lemma, body, small, ipa) | same file, `StufeText` |
| The widget that applies the German rule | `GermanText` in `lib/core/widgets/markup_text.dart` |
| `balanceTail`, `nb`, `germanQuoted` | `lib/core/text/text_helpers.dart` |
| Font build | `tool/fonts/build_fonts.py` (commands in `DECISIONS.md`, "Typography v2") |

Sizes (sp): 13, 15, 17, 20, 24, 28, 34, 44, 56, plus the 14sp eyebrow.
Body tracking is 0; the dark theme adds 0.02 to the body height ratio and
0.1 to body tracking (a typographic convention, not measured). Display and
headline roles use `TextLeadingDistribution.even`.

## Rules we apply and where

Numbers are the rule numbers in `TYPOGRAPHY_BOOKS_NOTES.md`. The full
write-up of each rule is `RESEARCH_LEDGER.md`, S15–S17 (`TYP-nn`).

| Rule | Status | Where |
|---|---|---|
| 1, 5 size is chosen by hand | done | `StufeScale`: 15sp body, 17sp reading text |
| 2, 4 line spacing 120–145% of size | done | body roles 1.40–1.44 (dark +0.02); headings and the 14sp eyebrow are tighter on purpose; `test/core/type_scale_test.dart` |
| 3, 34 line length, no lone words | done | `balanceTail` on headlines (Today, Guide); tablets cap the width |
| 6, 36 pair by x-height and designer | done | Source Serif 4 0.475, Source Sans 3 0.486 (font OS/2 values) |
| 7, 9, 10, 14, 15 cues per level, colour for de-emphasis | done | `StufeTypeScale`; muted ink for glosses and helper text; Today's date line is quieter than its sentence |
| 8 two weights | done | sans 400 and 600 only; `no_stray_type_test.dart` forbids `w700` and heavier |
| 11, 12 labels are a last resort | done | word detail dropped Plural, Example, Topic and Pattern |
| 13 sizes from a short list | done | `StufeScale.sizes`; `type_scale_test.dart` |
| 16 sentence case, no underline | done, one exception | `toUpperCase()` banned in widgets; underline kept only for pedagogic marks (below) |
| 17 button pyramid | done | solid primary, outline secondary, text tertiary (Topic, Feedback) |
| 18 bold or italic, not both | done | `parseMarkup`: bold 600, italic separate; German emphasis is italic |
| 19, 20 small caps real, tracking 5–12% | done | `labelSmall` eyebrow: `smcp`+`c2sc`, +0.8 at 14sp (5.7%); the coverage test checks the font has both features |
| 21 caps abbreviations in text | **open** | "XP" and "TTS" in running strings are still capitals |
| 22, 23, 24 figures | done | Stufe Sans default figures are tabular lining (`tabular_figures_test.dart`); `FontFeature.tabularFigures()` where the serif sets numbers |
| 25, 26, 27, 30 curly quotes, real ellipsis, one space | done for UI strings | `lib/core/l10n/strings.dart`; `test/core/strings_typography_test.dart`. Some course hints in `assets/content` still have straight quotes (content is not edited here) |
| 28 no-break space before numbers | done | `nb` |
| 29, 31 kerning on | done | Flutter default; not changed |
| 32, 33 ragged right, centre only one short line | done | no `TextAlign.justify` (tested); centred: prompt word, tile letter, one hint line |
| 35 small sizes more space | done | `bodySmall` +0.1, `labelMedium` +0.2, display negative |
| 37, 38 familiar shapes for text | done | Source Serif 4 and Source Sans 3 are conventional text faces |
| 39 dictionary conventions | done | word detail: headword, badge, IPA in brackets, plural, italic example |

### The one underline exception

Rule 16 says no underline except real links. Three places still underline
on purpose because the mark is the lesson, not decoration:

- `VerbFormText` underlines the ending of a verb form (and tints it).
- `DiffText` underlines the characters where the learner's answer differs.
- `MarkedWordText` (sound exercises) underlines the highlighted letters.

Colour is never the only cue in them, which is why they are underlined.
They are not headings. The summary's words to watch are also underlined;
they are tappable, so they are real links and fit the rule.

## Checked against the sources

2026-12-09: the Practical Typography summary, line-spacing, small-caps,
letterspacing and nonbreaking-spaces chapters were re-read and match the
notes (120–145%, real small caps, 5–12% tracking, no-break space before a
number). Not re-read in this pass: Hochuli, Lupton and Refactoring UI; their
rules are taken from the notes as written.

## Lab

Baseline, A and B on the Phase 1 theme: see `DECISIONS.md`, "Typography v2".
A (Source Serif 4 + Source Sans 3) won 11 to 10 to 5.

## Moved from the table

Nothing so far.
