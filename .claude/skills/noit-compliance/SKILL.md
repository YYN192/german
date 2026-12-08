---
name: noit-compliance
description: Keeps Stufe's НОИТ 2026–2027 compliance record current while you work. Use whenever a change being made could touch a regulation rule — a new dependency, font, image, audio or course text; anything about network, INTERNET, accounts, roles, Supabase, Studio or a web build; a new AI tool, or a change that adds AI to the app; install, release or uninstall; the declarations — and when asked "does this change affect НОИТ", "which rules does this touch", "check NOIT compliance of this change", "update the compliance matrix" or "is requirement R-… met". It maps the change to requirement IDs in docs/compliance/, checks them, and updates status and evidence. It does not score the project (noit-grader skill), judge a proposed plan or whether an idea helps at НОИТ (noit-judge agent), check the submission archive or Приложение 1 documentation (noit-docs agent), or run a full pre-submission fix (noit-fixer agent).
---

# НОИТ compliance during development

The regulation decides whether Stufe may compete at all: one missed
rule in IV.1 disqualifies it. This skill keeps the link between each
rule, the code that meets it, and the proof, so nothing slips between
milestones.

The record lives in three files:

- `docs/compliance/traceability-matrix.md`: every rule (R-…), its exact
  source and page, status and evidence; also recommendations (REC-),
  our suggestions (ENG-) and open questions for Yavor (Q-).
- `docs/compliance/assessment-matrix.md`: the 6в scoring criteria (A-…).
- `docs/compliance/evidence-index.md`: the proof (E-nn) and gate results.

The regulation text is
`.claude/skills/noit-grader/references/regulation-2026-27.txt` (PDF:
`docs/noit/regulation-2026-27.pdf`). It wins over every summary,
including these files.

## 1. Find the rules the change touches

| The change… | Check these rows |
|---|---|
| adds or updates a dependency, font, image, sound, voice, icon, course text or copied excerpt | R-DQ-01, R-DQ-05, R-GEN-03, R-GEN-04, R-REG-08; A-16 if it changes APK size |
| is made with an AI tool (any change you write) | R-AI-04: the Stop hook exports the session to `docs/noit/ai/`; work in other AI tools is recorded by hand |
| touches the network, `INTERNET`, accounts, roles, Supabase, Studio or a web build | R-DIR-03, R-DQ-03, R-DQ-04, R-DEF-06, A-19 |
| uses a new AI tool, model or configuration, or adds AI to the app | R-DQ-07, R-AI-01 to R-AI-08 |
| changes what a learner can do or see | R-DEF-02, R-DEF-05, A-03, A-12, A-21 to A-24 |
| changes layers, modules or error handling | A-08 to A-10, A-20 |
| changes tests or CI | A-25, A-IV2-1 |
| changes install, release, signing or uninstall | R-DIR-02, R-REG-07, R-AI-08, A-18, REC-01 |
| changes НОИТ documents, the archive or declarations | R-DOC-01 to R-DOC-06, R-REG-06 to R-REG-08 |

If nothing in the table fits, search the matrix for the area and read
the regulation section it cites. If a rule seems missing from the
matrix, add a row with its verbatim source and page; never add one from
memory.

## 2. Check before and after the change

Before: read each touched row and the regulation passage it quotes. If
the change would break a rule (for example the release build requesting
`INTERNET` before C2, or an asset with no licence), say so and stop at
that point; that is Yavor's call.

After: verify each touched row with the method in its "Verification
method" column, then update:

- **Status**: `Verified <date>` only for a check you ran or a file you
  read now; otherwise `Implemented` or `In progress`. Absolute dates.
- **Evidence**: an E-nn id. Add a new entry to `evidence-index.md` if
  needed, saying what it proves and how it was checked.
- **Assessment**: if the change adds or removes proof for a 6в criterion,
  update that A-row's status and "What would strengthen it".

Then run `python3 tool/ci/check_docs.py` (links and ids).

## 3. Report

End with: the row ids touched, each status change with its evidence,
what is still unverified and why, and any decision only Yavor can make
(label the issue `needs-yavor`). Never write that the project "complies"
without the evidence ids behind it.

## Hand-offs

- Strict 100-point score: the `noit-grader` skill.
- "Does this plan help at НОИТ?": the `noit-judge` agent.
- Fixing everything before a deadline: the `noit-fixer` agent.
- Which other docs to update: the `documentation-engineering` skill.
