---
name: stufe-phase
description: Start or continue a phase of Stufe's cloud plan (C1 schema groundwork, C2 Supabase and accounts, C3 sync, C4 content packs, C5 Stufe Studio, C6 web, C7 pilot). Use when asked to start, plan or continue phase CN or "the next phase".
argument-hint: "[C1|C2|…]"
disable-model-invocation: true
---

# Cloud plan phase $ARGUMENTS

1. Read `docs/WORKPLAN.md` → "Accounts, sync and Stufe Studio" (the row
   for $ARGUMENTS, its dates and hours) and `docs/CLOUD_DECISION.md` (the
   sections the phase names). If no phase is given, take the first row
   that is not `done`.
2. List the open issues of its milestone: `gh issue list --milestone
   "<milestone>"` (Accounts = C1–C2, Sync = C3, Content packs and Studio =
   C4–C6, Pilot = C7).
3. If the phase has no issues yet, propose them: one issue per piece that
   can be reviewed alone, each with "done when" and size. Create them
   only after the user approves the list.
4. Plan the first issue in plan mode and get approval; then use
   `stufe-issue` for each.
5. Anything that needs Yavor (Supabase project, keys, Google sign-in
   setup, the school's approval, money) goes into an issue labelled
   `needs-yavor`; never create accounts or enter credentials yourself.
6. When the phase's issues are closed, set its WORKPLAN row to `done`
   with the real hours spent, and note the deviations in DECISIONS.
