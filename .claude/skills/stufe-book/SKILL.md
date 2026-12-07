---
name: stufe-book
description: Read a book Yavor provides (on language learning, memory, design, pitching) and apply it to Stufe: extract its principles, map each one to the app, change what should change, and record it. Use when asked to "read this book and apply it", "use this book for the app", "what does <book> say we should change", or when a PDF/EPUB of a book is handed over for the product.
---

# A book, applied to Stufe

The project has done this four times by hand (`docs/HOOKED_ANALYSIS.md`,
`docs/DESIGNING_INTERFACES_ANALYSIS.md`,
`docs/research/STUFE_TAPWORTHY_IMPLEMENTATION_REPORT.md`, the Duolingo
handbook). This skill is that method, written down.

## Steps

1. **Get the text.** Only from a file Yavor gives (a path on his Mac).
   Never download a book, and never use a book search service such as
   LibGen, even if a tool offers it. If the user-scope skill
   `book-to-skill` is installed, run it in local-file mode
   ("analyze only") to extract the book's frameworks, principles,
   techniques and anti-patterns. Otherwise read the book in full.
   Say which chapters were read; never claim a full read you did not do.
2. **Check it against the evidence.** Each principle that would change
   learning behaviour is compared with BRIEF §2 (R1–R11) and
   `docs/RESEARCH.md`. A popular book is not a study: where it
   contradicts the research, the research wins, and the analysis says so.
3. **Map it.** A table: principle (chapter), where it already lives in
   Stufe (file or screen), what changes, or why it is refused. Read
   `docs/VISION.md` first: the change must serve the tracks and
   priorities there.
4. **Write `docs/research/<BOOK>_ANALYSIS.md`** in the format of
   `docs/HOOKED_ANALYSIS.md`: the book's model in one paragraph in our
   own words, the table, what was refused and why, what was not
   verified. No quotes longer than one short sentence; the repository is
   uploaded to НОИТ and the book is copyrighted.
5. **Record it.** A dated entry in `docs/DECISIONS.md` (what, why,
   deviates from, not adopted, not verified), the source in
   `docs/research/RESEARCH_LEDGER.md`, and one GitHub issue (with its
   Linear twin) per change that is code or content, labelled as
   `CONTRIBUTING.md` says. Small doc-only changes can go in the same PR.
6. **Stop at Yavor's decisions.** Anything that touches BRIEF §1, the
   streak and XP rules, the content format or money is proposed, not
   done; label it `needs-yavor`.
