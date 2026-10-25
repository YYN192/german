# First session for a new contributor

Paste this as the first message in Claude Code, started in the root of a
fresh clone. It reads, runs and reports; it changes nothing.

---

I'm Viktor Devanathan and I've just joined Stufe as a contributor; Yavor
Nikolov owns the project. This is my first session in this clone. I want
to understand the project well enough to take my first issue, and to know
my machine is set up correctly. Don't change, commit or push anything in
this session.

1. Read `CLAUDE.md`, `docs/ONBOARDING.md`, `docs/HANDOFF.md` (status, map
   of the code, gotchas), `docs/WORKPLAN.md` (from "Accounts, sync and
   Stufe Studio" to the end) and `docs/CLOUD_DECISION.md`. Skim
   `CONTRIBUTING.md` and `docs/DECISIONS.md` headings.
2. Check my setup and report each result: `flutter --version` (must be
   3.47.5), `git config core.hooksPath` (must be `tool/githooks`; if not,
   tell me to run `bash tool/githooks/install.sh`), `gh auth status`,
   `python3 --version`, and `flutter emulators`.
3. Run the three gates (`/stufe-gates`) and report the counts.
4. List the open issues with `gh issue list --limit 30` and the
   milestones with their due dates.

Then give me, in this order and briefly:
- whether my setup is ready, and the exact commands to fix anything that
  is not;
- the project in five sentences: what it teaches, how the code is
  layered, what is special about content and the database, and what the
  cloud plan changes;
- the five rules I'm most likely to break by accident, in your own
  words;
- three issues that would be a good first task for me (small, no
  `needs-yavor`, no phone needed), with one line on why each;
- anything in the docs that contradicts something else, or that you
  could not find.
