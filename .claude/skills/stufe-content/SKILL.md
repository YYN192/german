---
name: stufe-content
description: Add, fix or retire German content in Stufe (nouns, verbs, words, phrases, sentences, guides, banks in assets/content). Use for German content errors, new lessons such as Lesson 2, or any change to the course JSON.
paths:
  - "assets/content/**"
---

# Changing German content

Read `docs/CONTENT_GUIDE.md` (the section for the item kind, and §7 for
changing published content) before editing.

## Rules

- **Never invent German.** Take words and sentences from the course
  material. If something must be added, mark it `"added": true` and list
  it in `docs/DECISIONS.md` → "German added for Stufe (please verify)".
- **A content error report needs a source** (the handout, Duden). Quote it
  in the commit body.
- **Ids** are stable and never reused or deleted. Fix in place; raise
  `rev` when an answer changes; set `"retired": true` to remove; use
  `redirects` to rename, split or merge.
- **English glosses** must be unambiguous: two items share a gloss only if
  their German answer is the same.
- **contentVersion** in `course.json`: patch for fixes, minor for new
  items or lessons.

## Steps

1. Edit the JSON in `assets/content/`.
2. `flutter test test/content`: the integrity test names the file and item
   that is wrong. Fix until green.
3. Audio: on an Apple Silicon Mac run `tool/tts/render.sh` (only new or
   changed text is rendered) and listen to new letters. Elsewhere, say in
   the PR that audio is pending; `audio_coverage_test.dart` lists what is
   missing.
4. Run the full gates (`stufe-gates`).
5. Commit as `Content: …` with the source in the body.

For a whole new lesson, follow CONTENT_GUIDE §5 (worked example) and add
the lesson to `course.json` and `pubspec.yaml` assets.
