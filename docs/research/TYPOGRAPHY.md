# Stufe typography v2

Written 2026-12-09 (#69). Plan and research: `docs/TYPOGRAPHY_PROMPT.md`.
Status: fonts, theme and the German widget are done (phases 0 and 1). The
screen passes and the remaining tests (phases 2 and 3) are not.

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

Numbers are the rule numbers in `TYPOGRAPHY_BOOKS_NOTES.md`. "Phase 1" is
done and in the code above; "Phase 2" is the screen pass, not done yet.

| Rule | Applied | Where |
|---|---|---|
| 1, 5 size is chosen by hand | Phase 1 | `StufeScale`: 15sp body, 17sp reading text |
| 2, 4 line spacing 120–145% of size | Phase 1 | body roles 1.40–1.44; headings and the 14sp eyebrow are tighter on purpose |
| 3, 34 line length, no lone words | Phase 2 | `balanceTail` exists; screens use it |
| 6, 36 pair by x-height and designer | Phase 1 | Source Serif 4 0.475, Source Sans 3 0.486 (font OS/2 values) |
| 7, 9, 10, 14, 15 cues per level, colour for de-emphasis | Phase 1 roles; Phase 2 screens | `StufeTypeScale`, muted ink for secondary text |
| 8 two weights | Phase 1 | sans 400 and 600 only; no `w700` in the theme (the markup bold is 600) |
| 11, 12 labels are a last resort | Phase 2 | word detail |
| 13 sizes from a short list | Phase 1 | `StufeScale.sizes` |
| 16 sentence case, no underline | Phase 1 theme; Phase 2 screens | buttons use `labelLarge` |
| 17 button pyramid | Phase 2 | |
| 18 bold or italic, not both | Phase 1 | `parseMarkup`: bold 600, italic separate |
| 19, 20 small caps real, tracking 5–12% | Phase 1 | `labelSmall` eyebrow: `smcp`+`c2sc`, +0.8 at 14sp (5.7%); the coverage test checks the font has both features |
| 21 caps abbreviations in text | Phase 2 | |
| 22, 23, 24 figures | Phase 1 theme (sans default figures); Phase 2 for the serif `tnum` | `FontFeature.tabularFigures()` where the serif sets numbers |
| 25, 26, 27, 30 curly quotes, real ellipsis, one space | Phase 1 | `lib/core/l10n/strings.dart` and a few strings elsewhere; `test/core/strings_typography_test.dart` |
| 28 no-break space before numbers | Phase 1 helper; Phase 2 use | `nb` |
| 29, 31 kerning on | Phase 1 | Flutter default; not changed |
| 32, 33 ragged right, centre only one short line | Phase 2 | |
| 35 small sizes more space | Phase 1 | `bodySmall` +0.1, `labelMedium` +0.2, display negative |
| 37, 38 familiar shapes for text | Phase 1 | Source Serif 4 and Source Sans 3 are conventional text faces |
| 39 dictionary conventions | Phase 2 | word detail |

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
