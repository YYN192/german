# Typography notes from four sources

Written 2026-12-09 for the Stufe typography v2 work (`docs/TYPOGRAPHY_PROMPT.md`).
These are my own short notes, not quotes. The sources stay on Yavor's Mac and are not in the repo.

| Source | Where it is | How I read it |
|---|---|---|
| *Refactoring UI*, Wathan and Schoger | `~/Downloads/Refactoring UI (Adam Wathan, Steve Schoger) (Z-Library)-1.pdf` | text extracted with `pdftotext`; read "Hierarchy is Everything" and "Designing Text" (the two chapters that apply here) |
| *Practical Typography*, Matthew Butterick | `~/Downloads/typography-books/practical-txt/` (156 chapters, saved from practicaltypography.com on 2026-12-09) | read the summary, the ten-minute page, point size, line spacing, line length, headings, small caps, all caps, letterspacing, bold or italic, quotes, non-breaking spaces, OpenType features, figures, mixing fonts, tables, screen reading. The font-review and document chapters (Word, résumés, business cards) were not read: they are about print documents. |
| *Detail in Typography*, Jost Hochuli | `~/Downloads/typography-books/hochuli-detail-in-typography.pdf` | the PDF is a scan. I ran macOS Vision OCR (text at `.../scratchpad/hochuli.txt`, may hold OCR errors) and read letters, words, lines, figures, emphasis and linespacing. |
| *Thinking with Type*, Ellen Lupton | `~/Downloads/typography-books/lupton-thinking-with-type.pdf` | text extracted with `pdftotext`; read the hierarchy, scale and text-size sections. The grid and history chapters were skimmed only. |

I did not read any of the four end to end. Chapters not named above were not read.

## Rules, with where they come from

### Body text (Butterick: summary of key rules, line spacing, line length, point size)
1. Four choices decide how text looks: size, line spacing, line length, font.
2. Line spacing is 120–145% of the size. Shorter lines and smaller sizes want the tighter end (Butterick, point size chapter). Lighter faces with big counters want more (Hochuli, linespacing).
3. Line length is 45–90 characters (Butterick), 45–75 (Refactoring UI), 60–70 for justified text (Hochuli). Hochuli adds that German words are longer, so German needs a slightly longer line than English.
4. On a phone the line is often 30–40 characters. That is below the range, so keep paragraphs short and use the snug end of line spacing. Do not widen the type to fill the line.
5. Web body text is 15–25 px (Butterick). On a phone, 15–17sp is the working range.
6. Two fonts at the same nominal size can look different sizes. Compare x-heights, then adjust (Butterick, Lupton).

### Hierarchy (Refactoring UI, Lupton)
7. Do not use size alone. Combine size, weight and colour. A heavier primary item can be smaller than a size-only design would need.
8. Two weights are usually enough for UI: a normal one (400 or 500) and a heavier one (600 or 700). Avoid weights below 400 at small sizes.
9. De-emphasise with a lighter colour, not a tiny size. On coloured backgrounds, pick a colour of the same hue instead of grey or transparency.
10. Emphasise by de-emphasising what competes with it (soften the inactive items instead of shouting on the active one).
11. Labels are a last resort. If the format or the context already says what a value is ("die Abende", "12 left"), drop the label or merge it into the value. When a label stays, make it quieter than its value.
12. A section title often acts like a label, so it can be small. Document structure and visual size are separate decisions.
13. Choose type sizes by hand from a short list, not by a ratio and not in em units. Round to whole pixels.
14. Use a small number of cues per level, at most three, applied the same way everywhere (Lupton). Name styles by role ("caption", "headword"), not by look.
15. Small differences in size look timid; strong contrast looks decided (Lupton).
16. Headings: at most three levels, two is better. No all caps for full sentences, no title case, no underline, no centred headings. Space above and below is the best emphasis. Bold beats italic for headings (Butterick).
17. Buttons follow a pyramid: one solid primary, outline or soft secondary, link-style tertiary (Refactoring UI).

### Emphasis (Butterick, Hochuli)
18. Bold and italic are one or the other, never together, and rare. Italic is the classic gentle emphasis in a serif. In a sans, prefer bold, because most sans italics are only slanted.
19. All caps and small caps are for short labels, not paragraphs. They need extra letter spacing, 5–12% (Butterick), and the spacing must look even (Hochuli).
20. Use real small caps from the font. Fake ones (shrunk capitals) are too tall and too light. If the font has none, do not use them (Butterick, Hochuli).
21. A caps abbreviation inside running text is too loud: set it in small caps or a size smaller (Hochuli).

### Figures (Hochuli, Butterick)
22. Lining figures for tables, stats and anything aligned. Tabular (equal width) figures for columns and counters that change.
23. Oldstyle figures blend into running lowercase text. Lining figures in running text look restless.
24. Some fonts have a single set of "standard" figures sized to sit well in text; that is fine.

### Detail (Hochuli, Butterick)
25. Curly quotes, never straight. Apostrophes point down. Straight marks only for feet and inches.
26. Use the real ellipsis character and keep it tight to the word before it.
27. Hyphen, en dash (ranges and links between words) and em dash are three different marks.
28. Put a non-breaking space between a symbol or label and its number ("Step 1", "10 XP", "§ 4"), so they never split across lines.
29. Colons and similar marks need a little space before them in some fonts; check by eye.
30. One space between sentences.
31. Kerning stays on. Do not rely on the default kerning of capitals next to lowercase; look at it.

### Alignment and text blocks (Hochuli, Butterick, Lupton)
32. Flush left, ragged right. Justified text needs a long line (about 60+ characters) and hyphenation, which a phone does not have.
33. Centre only very short text (a single hero word, a tile letter), never paragraphs.
34. Avoid single words alone on a line, uneven stair-step rags and rivers.
35. Letter spacing: lowercase in body sizes needs none. Small sizes need slightly more space and large sizes slightly less, because letters were drawn for a size (Hochuli, Lupton on optical sizes).
36. Use one font per paragraph. Mixing fonts: two is fine, a third is rare. The most reliable method is to pair fonts by the same designer (Butterick), and to adjust sizes so the x-heights match (Lupton).

### The reading itself (Hochuli)
37. Readers look at the word shape (ascenders and descenders). All-caps text loses it and is slower. Lowercase text with capital-heavy German nouns needs capitals a little lower than the ascenders so the line stays calm.
38. Readers of long text are conservative about letter shapes. For text they must read, choose a familiar shape. Save unusual forms for a few words.

### Dictionaries and reference books (Hochuli)
39. Reference works are not read straight through. They use bold, italic, small caps and fixed punctuation for fixed jobs. This is the convention Stufe's word pages should borrow.

## What these notes change in the Stufe plan

The changes are applied in `docs/TYPOGRAPHY_PROMPT.md` (section "Amendments from the sources"). In short:

- Line spacing moves from about 1.47–1.56 to about 1.4–1.45 (rules 2, 4).
- Only two sans weights, 400 and 600; the 700 file is dropped (rule 8). Smaller font bundle.
- Eyebrow letter spacing +0.8 at 14sp is about 6% (rule 19). Small sizes get slightly more space (rule 35).
- Word detail drops most of its labels (rule 11).
- Ragged right, no justified text, no centred paragraphs (rules 32, 33).
- A non-breaking space between a number and its unit or label (rule 28).
- Caps abbreviations such as XP and IPA in running text use small caps (rule 21).
- Each role differs from body in at most three attributes, and neighbouring roles differ clearly (rules 14, 15).
- Sentence case everywhere in UI strings (rule 16).
- Bold or italic in markup text, never both (rule 18).
