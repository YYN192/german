---
paths:
  - "docs/compliance/**"
  - "docs/noit/**"
  - "docs/third-party-resources.md"
  - "docs/online-addresses.md"
  - "LICENSE"
  - "assets/**"
  - "pubspec.yaml"
---

# НОИТ compliance record

- These files carry rules whose breach disqualifies Stufe (Регламент
  2026–2027, IV.1). Use the `noit-compliance` skill: find the touched
  requirement ids in `docs/compliance/traceability-matrix.md`, verify
  them, and update status and evidence in the same branch.
- The regulation text (`.claude/skills/noit-grader/references/regulation-2026-27.txt`)
  wins over every summary. Quote it verbatim with its page; never
  paraphrase a rule into the matrix.
- `Verified` needs a dated check you actually ran. Unknown stays
  unknown: write `Needs Yavor` or `In progress`, not a guess.
- `LICENSE` stays the unmodified GPL-3.0 text.
- Files under `docs/noit/ai/` are verbatim session records (Приложение 5
  evidence): never edit them by hand.
- No ЕГН, phone numbers or emails in git; they go only into the PDFs
  for upload.
