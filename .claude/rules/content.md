---
paths:
  - "assets/content/**"
  - "tool/tts/**"
---

# German content

- Read `docs/CONTENT_GUIDE.md` first; §7 has the rules for changing
  published content.
- Never invent German. Course words first; anything new gets
  `"added": true` and a line in `docs/DECISIONS.md` for Yavor to verify.
  Duden spelling, ß per the 1996 reform.
- Ids are stable kebab-case (`noun-<lemma>`, `verb-<infinitive>`,
  `word-<word>`, ä→ae, ö→oe, ü→ue, ß→ss) and are never reused or deleted.
- Fixing a typo or gloss keeps the id. Changing an answer raises `rev`.
  Removing sets `"retired": true`. Renames go through `redirects`.
- Bump `contentVersion` in `course.json`: patch for fixes, minor for new
  items, major for a format change.
- Run `flutter test test/content` after every change; the integrity test
  names the file and item that is wrong.
- Changed German text needs new audio (`tool/tts/render.sh`, Apple
  Silicon only). If you cannot render, say so in the PR.
