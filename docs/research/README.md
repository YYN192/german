# Design research library

This folder holds the design research behind Stufe's interface: what was
read, what was learned, and where it changed the app. Someone joining
the project should not need to read the sources again to understand a
design decision. They should be able to go back to any source, though,
so every entry keeps its original link.

| File | What it holds |
|---|---|
| `README.md` (this file) | The resource index: every source, its status and what it informed |
| [`RESEARCH_LEDGER.md`](RESEARCH_LEDGER.md) | Every principle taken from the sources, with an ID, the reasoning, what it means for Stufe and where it applies |
| [`IMPLEMENTATION_AUDIT.md`](IMPLEMENTATION_AUDIT.md) | The screen-by-screen audit, the design system, the changes made, the principle-by-principle verification matrix and the progress log |
| [`TAPWORTHY_DESIGN_PRINCIPLES_AND_APPLICATION.md`](TAPWORTHY_DESIGN_PRINCIPLES_AND_APPLICATION.md) | *Tapworthy* (S14) chapter by chapter: each principle with its PDF page, what it means for Stufe, a priority and a check |
| [`STUFE_TAPWORTHY_UI_AUDIT.md`](STUFE_TAPWORTHY_UI_AUDIT.md) | The app checked against S14: reach, slips, position and feedback, screen by screen, with a thumb-first walk through one exercise |
| [`TYPOGRAPHY_BOOKS_NOTES.md`](TYPOGRAPHY_BOOKS_NOTES.md) | Rules taken from S15–S17 and S1 for the typography redesign (2026-12-09), in our own words, with the source of each |
| [`STUFE_TAPWORTHY_IMPLEMENTATION_REPORT.md`](STUFE_TAPWORTHY_IMPLEMENTATION_REPORT.md) | What the S14 audit changed, before and after, how it was verified, and what is still open |

Older research that this library builds on stays where it was, so
existing links keep working:

- [`../RESEARCH.md`](../RESEARCH.md): the learning-science findings (R1–R11, T1–T8) and the engagement patterns.
- [`../DESIGNING_INTERFACES_ANALYSIS.md`](../DESIGNING_INTERFACES_ANALYSIS.md): Tidwell's 94 patterns mapped to Stufe (2026-12-01).
- [`../HOOKED_ANALYSIS.md`](../HOOKED_ANALYSIS.md): Eyal's *Hooked* mapped to Stufe (2026-12-01).
- [`../TODAY_RESEARCH.md`](../TODAY_RESEARCH.md), [`../TTS_RESEARCH.md`](../TTS_RESEARCH.md): research for the Today page and the audio.

## How the review was done (2026-12-02)

Yavor connected four PDFs and eight web pages and asked for each to be
read in full and applied to the whole app. Books were read through their
extracted text, page by page in order. Web pages were fetched and read
in full. Where a source is mostly pictures (screenshots, videos) and the
text could not carry them, the entry says so. Nothing below claims a
page, figure or video that was not seen. Later on 2026-12-02 Yavor
supplied a fifth PDF, *Tapworthy* (S14), which was read the same way.

Copyright: the ledger restates ideas in our own words. No source text,
figure or screenshot is copied into the repo. The PDFs themselves are
not in the repo; buy or download them from the links below.

Status key: **Full** (all text read), **Full text, figures partly**
(text read; some figures carry content the text does not), **Partial**
(named parts could not be read), **Not available** (not supplied or not
reachable).

## Resources by category

### UI design and visual systems

**S1. *Refactoring UI*** — Adam Wathan and Steve Schoger, 2018. Book (218
pages).
- Source: <https://www.refactoringui.com/> (official site, where the book is sold). Read from a local PDF that is not in the repo.
- Covers: hierarchy, spacing and sizing systems, type scales, colour palettes and shades, depth and shadows, images, empty states, finishing touches. Written for developers who design.
- Why it matters for Stufe: Stufe is built by developers without a designer. The book gives concrete, systematic rules for exactly that case.
- Status: **Full text, figures partly.** All 218 pages of text read in order. The book teaches mainly through before/after pictures; the text states every rule, but the exact example values in some figures (the sample spacing and type scales) were not viewed.
- Principles: [RUI-01 – RUI-40](RESEARCH_LEDGER.md#s1-refactoring-ui).
- Informed: the token review (spacing, radii, elevation), the action hierarchy on Topic and Library, empty states, muted icons, labels in Summary and Progress. See [IMPLEMENTATION_AUDIT](IMPLEMENTATION_AUDIT.md#principle-matrix).

**S2. *How to Design Better UI Components 3.0*** — Adrian Kuleszo ("UI Adrian"), 2024. E-book (197 pages).
- Source: sold by the author through Gumroad; author's site `uiadrian.com` (named in the book; the purchase link inside the book was not followed). Read from a local PDF that is not in the repo.
- Covers: Figma setup, grids and the 8-point system, colour (contrast, 60-30-10, tinted greys, system colours), shadows, gradients, UI vocabulary, buttons, forms, dropdowns, navigation, search, modals, cards, style guides, "bad vs good UI".
- Why it matters: component-level rules (button anatomy and states, tap targets, form errors, search, modals) that apply directly to Stufe's widgets.
- Status: **Full text, figures partly.** All 197 pages of text read. About a third of the book is pictures of client work; their captions were read, the pictures were not. Chapters on pricing pages and web hero sections were read and judged **not applicable** (Stufe sells nothing and has no landing page), with the reasons in the ledger.
- Principles: [UIC-01 – UIC-30](RESEARCH_LEDGER.md#s2-how-to-design-better-ui-components-30).

**S13. *The Design Manual*** — Adrian Kuleszo. E-book on mobile (iOS and Android) design.
- Status: **Not available.** It was named in the request, but no copy was supplied, and it is a paid book. Only what *S2* says about it is known: it covers mobile flows and a fintech UI kit. Nothing from it is in the ledger.

### UX and interaction design

**S4. *Designing Interfaces: Patterns for Effective Interaction Design*** — Jenifer Tidwell, O'Reilly, 1st edition, November 2005. Book (352 pages).
- Source: <https://www.oreilly.com/library/view/designing-interfaces/0596008031/>. Read from a local PDF that is not in the repo.
- Covers: what users do, organising content, navigation, page layout, actions, complex data, input, editors, visual design; 94 named patterns.
- Status: **Full** (read in full on 2026-12-01, commit `4199013`). This pass checked that the local PDF is the same edition and re-checked the analysis against the app; it did not re-read the book.
- Principles: the full mapping is [`../DESIGNING_INTERFACES_ANALYSIS.md`](../DESIGNING_INTERFACES_ANALYSIS.md); the ledger repeats only the principles that drive this redesign ([DI-01 – DI-08](RESEARCH_LEDGER.md#s4-designing-interfaces)).

**S14. *Tapworthy: Designing Great iPhone Apps*** — Josh Clark, O'Reilly Media, 2010. Book (512-page PDF; 11 chapters with interviews).
- Source: published by O'Reilly Media (copyright page, PDF p. 2; the PDF gives no ISBN or book URL, so none is given here). Sold through O'Reilly and its online library. Read from a local PDF that Yavor supplied on 2026-12-02 (`~/Downloads/tapworthy-designing-great-iphone-apps.pdf`); the PDF is not in the repo. It is an e-book conversion without printed page numbers, so every reference uses PDF pages.
- Covers: one-handed, partial-attention use; the thumb's reach ("Rule of Thumb"); target size and spacing; content-top, controls-bottom layouts; navigation models; standard controls; personality; first launch; gestures; orientation; alerts, notifications and waiting; links to other apps.
- Chapters used: all eleven (1 Touch and Go, 2 Is It Tapworthy?, 3 Tiny Touchscreen, 4 Get Organized, 5 The Standard Controls, 6 Stand Out, 7 First Impressions, 8 Swipe! Pinch! Flick!, 9 Know the Landscape, 10 Polite Conversation, 11 Howdy, Neighbor). Chapters 3, 5 and 8 informed the code changes.
- Why it was used: Stufe's session is a few-minute, one-handed sprint repeated hundreds of times. The earlier sources cover how screens look; this book covers where the thumb is and what a slip costs.
- Status: **Full text, figures partly.** Every page of text read in order; figures were understood from their captions and the text around them, and are described in our own words, never copied. The book targets the 2010 iPhone; each principle says whether it still holds, and 44 pt is read as Android's 48 dp.
- Principles: [TW-01 – TW-33](RESEARCH_LEDGER.md#s14-tapworthy); full write-up in [`TAPWORTHY_DESIGN_PRINCIPLES_AND_APPLICATION.md`](TAPWORTHY_DESIGN_PRINCIPLES_AND_APPLICATION.md).
- Informed: "Don't know" moved away from Check, choice options anchored at the bottom of exercises, a full-width Continue, wider gaps between grade buttons, red destructive buttons in dialogs. See [`STUFE_TAPWORTHY_UI_AUDIT.md`](STUFE_TAPWORTHY_UI_AUDIT.md) and [`STUFE_TAPWORTHY_IMPLEMENTATION_REPORT.md`](STUFE_TAPWORTHY_IMPLEMENTATION_REPORT.md).

**S6. Duolingo usability study (student project)** — Kyla Harrod with a team of four at SCAD, 2025. Case study.
- Source: <https://kylaharrod.com/work/duolingo>. Not affiliated with Duolingo.
- Covers: a heuristic evaluation and moderated (9 people) and unmoderated (6 people) tests of onboarding, lessons, progress and profile.
- Status: **Full text, figures partly.** The before/after screen images in the carousel were not viewed. Its "usability improved by 57%" figure is the authors' claim; the page does not say how it was measured, so the ledger does not rely on it.
- Principles: [KH-01 – KH-05](RESEARCH_LEDGER.md#s6-duolingo-usability-study).

### Typography

**S15. *Practical Typography*** — Matthew Butterick, first published online in 2010. Online book.
- Source: <https://practicaltypography.com/> (free to read; the author asks readers to pay what they think it is worth). Read on 2026-12-09 from copies of the pages saved as text on Yavor's Mac; the saved pages are not in the repo.
- Covers: body text (size, line spacing, line length, font choice), headings, small caps and all caps, letter spacing, bold and italic, quotation marks, non-breaking spaces, OpenType features and figures, mixing fonts, tables, screen reading.
- Chapters used: the summary of key rules, typography in ten minutes, point size, line spacing, line length, headings and hierarchical headings, small caps, all caps, letterspacing, bold or italic, straight and curly quotes, nonbreaking spaces, OpenType features, alternate figures, mixing fonts, tables, screen reading considerations. About 20 of 156 chapters; the rest are about print documents, fonts to buy and the author's own typefaces.
- Why it matters for Stufe: it states the rules for text that people read, in numbers (120–145% line spacing, 5–12% letter spacing for capitals), and the rules for the small marks (quotes, dashes, spaces).
- Status: **Partial.** The chapters named above were read; the others were not.
- Principles: [TYP-01 and following](RESEARCH_LEDGER.md#s15-s17-typography), written in our own words.
- Informed: the type system in `docs/TYPOGRAPHY_PROMPT.md` and `docs/research/TYPOGRAPHY_BOOKS_NOTES.md` (line spacing, two weights, small-caps labels, quotes, non-breaking spaces).

**S16. *Detail in Typography*** — Jost Hochuli, translated by Charles Whitehouse. Hyphen Press, London, 2008 (ISBN 978-0-907259-34-3, from the copyright page of the copy read). Book (64 pages).
- Source: published by Hyphen Press, <https://www.hyphenpress.co.uk/> (the publisher's address on the copyright page). Read on 2026-12-09 from a local PDF that is a scan of the book, through optical character recognition (macOS Vision). The OCR text may hold errors; the PDF is not in the repo.
- Covers: how people read (eye movements), the letter, the word and letter spacing, the line and word spacing, numerals, emphasis, line spacing and the column.
- Chapters used: the reading process, the letter, the word, the line, numerals, emphasis, linespacing. The qualities of type (p. 54) and the notes were read only in part.
- Why it matters for Stufe: it is the best short account of detail typography, and it treats reference works (dictionaries) as their own kind of page, which is what Stufe's word pages are.
- Status: **Partial.** Read through OCR; figures and captions were read only where the OCR gave text.
- Principles: [TYP-01 and following](RESEARCH_LEDGER.md#s15-s17-typography).
- Informed: figures (lining and tabular for tables, running text kept calm), caps abbreviations in small caps, ragged-right text, the dictionary conventions for word pages.

**S17. *Thinking with Type: A Critical Guide for Designers, Writers, Editors, and Students*, 2nd edition** — Ellen Lupton, Princeton Architectural Press, New York, 2010 (first edition 2004). Book (224 pages).
- Source: published by Princeton Architectural Press, <https://www.papress.com/> (the address on the copyright page). Read on 2026-12-09 from a local PDF that is not in the repo.
- Covers: letter (anatomy, scale, mixing typefaces, numerals), text (kerning, leading, alignment, hierarchy, grids).
- Chapters used: the sections on scale, hierarchy, leading, alignment and small caps. The grid and history chapters were skimmed only.
- Why it matters for Stufe: it names the cues that make a hierarchy (space, size, weight, colour, case) and says to use few, consistently. It also explains why text and display sizes of a typeface differ.
- Status: **Partial.**
- Principles: [TYP-01 and following](RESEARCH_LEDGER.md#s15-s17-typography).
- Informed: the three-cues rule, role-based style names, the choice of separate text and display cuts for the German serif.

### Language-learning pedagogy

**S7. "Duolingo Path Meets Expectations for Proficiency Outcomes"** — Xiangying Jiang, Elise Hopman, Ben Reuveni, Audrey Kittredge. Duolingo Research Report DRR-24-04, 2024-04-26. Research report (17 pages).
- Source: <https://duolingo-papers.s3.amazonaws.com/reports/Duolingo_whitepaper_language_read_listen_write_speak_2024.pdf>.
- Covers: proficiency (STAMP 4S) of 257 learners after A2 content on the linear path, compared with the earlier tree; app usage and self-efficacy.
- Status: **Partial.** The 17-page report was read in full. Appendices A–F are a separate "supplementary materials" file that the report does not link; they were not read. It is a company report, not peer reviewed, and its tree-vs-path comparison uses different tests, which the authors call tentative.
- Principles: [DW-01 – DW-06](RESEARCH_LEDGER.md#s7-duolingo-path-whitepaper).

### Gamification and engagement

**S3. *The Duolingo Handbook*** — Duolingo (credited author in the PDF: Jack Morgan), version 1.0.0, 2025. Company handbook (35 pages).
- Source: <https://blog.duolingo.com/handbook/> (Duolingo's page about it; the PDF is marked for public distribution).
- Covers: five principles (Take the Long View, Raise the Bar, Ship It, Show Don't Tell, Make It Fun) and their process, "the Green Machine".
- Status: **Full.** Mostly about company culture; the ledger keeps only what bears on product and design, and lists the rest as not applicable.
- Principles: [DH-01 – DH-12](RESEARCH_LEDGER.md#s3-the-duolingo-handbook).

**S11. "Behind the Design: Duolingo"** — Apple Developer News, 2023-06-05. Interview article.
- Source: <https://developer.apple.com/news/?id=jhkvppla>.
- Covers: Duolingo's VP of design on fun as the core, the path redesign, and characters.
- Status: **Full.**
- Principles: [AB-01 – AB-03](RESEARCH_LEDGER.md#s11-behind-the-design-duolingo).

### Onboarding and retention

**S10. "Team Update: A Full Look at the New Experience"** — Memrise, 2025-07-31. Product blog post.
- Source: <https://www.memrise.com/blog/team-update-full-walkthrough>.
- Covers: Memrise's redesign: goal-based word lists, mixed lessons, "My Words", "My Journey" stages, a motivation model that celebrates effort.
- Status: **Partial.** The text and the public comments were read. The walkthrough video that carries most of the detail cannot be played through a page fetch and was not watched.
- Principles: [MR-01 – MR-05](RESEARCH_LEDGER.md#s10-memrise-redesign).

### Competitor and product analysis

**S5. Hoo-Dini: a design system for Duolingo (student project)** — Nimisha Malreddy and a team of three, 14 weeks. Case study.
- Source: <https://nimishamalreddy.com/hoo-dini-design-system-for-duolingo>; Figma kit and Zeroheight docs linked from the page (not opened).
- Covers: an audit of Duolingo's UI (inconsistent icons, too many button styles, low contrast) and an atomic, token-based design system.
- Status: **Full text, figures partly.** Text read; audit screenshots not viewed.
- Principles: [HD-01 – HD-05](RESEARCH_LEDGER.md#s5-hoo-dini).

**S8. Babbel apps, 2015–2016** — Volkan (senior product designer; surname not on the page). Portfolio case study.
- Source: <https://www.volkan.design/babbel>.
- Covers: research with learners, course/chapter/lesson navigation, lesson states, spaced-review notifications, a cross-platform style guide.
- Status: **Partial.** Text and captions read. Embedded videos (interaction models) could not be played; images were not viewed.
- Principles: [VB-01 – VB-05](RESEARCH_LEDGER.md#s8-babbel-2015-2016).

**S9. Babbel rebrand, 2023–2024** — Tino Burkhardt. Portfolio case study.
- Source: <https://tinoburkhardt.com/work/babbel>.
- Covers: carrying a new brand (colour, type, shapes) into the product; animation of lesson exercises; streaks, daily tasks and badges.
- Status: **Partial.** Text read; videos not played; before/after images not viewed.
- Principles: [TB-01 – TB-04](RESEARCH_LEDGER.md#s9-babbel-rebrand).

**S12. "How server-driven UI keeps our shop fresh"** — Michelle Zhu, Duolingo Blog, 2024-11-08. Engineering article.
- Source: <https://blog.duolingo.com/server-driven-ui/>.
- Covers: a backend response that describes screens, components, a stylesheet, actions and conditions, with versioning for old clients.
- Status: **Full.** Mostly engineering; **not applicable** to Stufe's interface now (offline-first, no shop). One idea, a shared stylesheet of components, is recorded.
- Principles: [SD-01 – SD-02](RESEARCH_LEDGER.md#s12-server-driven-ui).

### Animation and micro-interactions, accessibility and usability

No source in this set is only about these topics. The principles on
them come from S1 (depth and motion of pressed elements, contrast,
colour alone), S2 (contrast ratios, tap targets, button states, focus),
S4 (feedback and readability), S5 (contrast and touch targets), S9
(animated exercises) and S11 (character animation as reward). The
ledger tags each with **motion** or **a11y** so they can be found
together.

**Wanted for this category** (Yavor offered books from his library on
2026-12-02; none is read yet, so nothing from them is in the ledger):

- *Game Feel* (Steve Swink, 2008): how input, response and polish make
  an action feel good; the closest book to "sensation".
- *Microinteractions* (Dan Saffer, 2013): triggers, rules, feedback and
  loops of small interactions like a verdict.
- *Designing Interface Animation* (Val Head, 2016) and *Animation at
  Work* (Rachel Nabors, 2017): purposeful UI motion and reduced motion.
- *The Illusion of Life* (Frank Thomas and Ollie Johnston, 1981): the
  twelve principles of animation behind easing and anticipation.
- *Designing for Emotion* (Aarron Walter, 2nd ed. 2020): delight
  without manipulation.
- *Multimedia Learning* (Richard E. Mayer, 3rd ed. 2021): the evidence
  on signalling and on decorative detail in learning material.

Free references that cover the same ground and need no copy: Material
Design 3's motion and haptics guidance, Android's "Haptics design
principles" and WCAG 2.1 success criterion 2.3.3.

## Not reviewed, and why

| Item | Reason |
|---|---|
| *The Design Manual* (S13) | Not supplied; paid book |
| Appendices A–F of DRR-24-04 (S7) | Separate file, not linked from the report |
| Memrise walkthrough video (S10) | Video; cannot be played through a page fetch |
| Videos in S8 and S9 | Same |
| Figma kit and Zeroheight docs of Hoo-Dini (S5) | Linked from the page, outside its text; not needed for the principles |
| Chapters of S15 not named under it (fonts to buy, résumés, business cards, Word how-tos) | About print documents, not a phone app |
| Grid and history chapters of S17; most pictures in S16 | Skimmed or not opened; the type system does not depend on them |
| Example figures in S1 and S2 | Text read; pictures that only illustrate a stated rule were not opened. Where a figure holds a value the text does not give, the ledger says "value not taken" |
