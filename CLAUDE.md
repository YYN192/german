# Stufe: instructions for Claude Code

Stufe is a Flutter app that teaches German through English: FSRS spaced
repetition plus short targeted exercises, with every German word in JSON
content. It runs on Android today; a native iOS app, two exam tracks to
A2 and a paid AI tutor are planned (`docs/VISION.md`, 2026-12-07).
It is Yavor Nikolov's НОИТ 2026/27 project
(„Софтуерни приложения“, VIII–X), built with Viktor Devanathan. This file is
shared by everyone's sessions; personal notes go in `CLAUDE.local.md`
(gitignored).

At the beginning of every new session, use the `stufe-session` skill before
editing files. It is the mandatory entry point for the AI development system
documented in `docs/AI_SYSTEM.md`; the hook `.claude/hooks/contract.py`
blocks repo edits until it has run. Agents other than Claude Code follow
`AGENTS.md`.

## The НОИТ regulation is the central guideline

Stufe is built to the НОИТ 2026–2027 regulation (official PDF
`docs/noit/regulation-2026-27.pdf`, full text in
`.claude/skills/noit-grader/references/regulation-2026-27.txt`). Where any
doc, including this file and the brief, disagrees with it, the
regulation wins. Idea-project registration no. 221 was submitted on
2026-12-07; dates are in `.claude/skills/noit-grader/references/schedule.md`.

- Before planning a feature, a design or a release, ask the subagent
  `noit-judge` (`.claude/agents/`) whether it helps at НОИТ: it is
  read-only and judges the project or a proposed change against every
  rule (the seven disqualifiers, each round's deliverables, Приложение 1
  and the 100 points of Приложение 6в).
- `noit-docs` owns only the НОИТ structure and documentation (the
  Приложение 1 archive, `221.pdf`, the declarations, the user guide and
  defence material); it never touches app code.
- `noit-fixer` then fixes what it may; the `noit-grader` skill gives a
  strict points-only score.
- While working, the `noit-compliance` skill maps each change to the
  requirement ids in `docs/compliance/` (every rule with its page,
  status and evidence) and keeps them current.
- Never trade a disqualifier (copyright, source code, online
  availability, test accounts, GPL-3.0, the Приложение 5 AI declaration)
  for a feature.

## People and who decides

- **Yavor** (GitHub `YYN192`) owns the project and decides scope, the
  brief, releases, the phone, the keys and the server.
- **Viktor** works on branches and pull requests; Yavor (or Claude review)
  approves them.
- If a task needs a decision only Yavor can make (anything in the brief's
  hard rules, a new dependency, a schema or content-format change, money,
  accounts), say so and stop at that point; label the issue `needs-yavor`.

## Read before working

| When | Read |
|---|---|
| Any task | `docs/HANDOFF.md` (status, map of the code, gotchas) |
| What Stufe is for, its tracks, the paid tier, priorities to 1 March | `docs/VISION.md` (2026-12-07) |
| Choosing what to do | `docs/WORKPLAN.md`: the "Build plan to 01.03.2027" (seven parallel streams, 2026-12-07) is the main line of work; the cloud phases C1–C8 sit inside it |
| Accounts, sync, Supabase, Studio, content packs | `docs/CLOUD_DECISION.md` |
| A rule seems to block you | `docs/BRIEF.md` §1 (hard rules) and `docs/DECISIONS.md` (every deviation and why) |
| How a screen should look, or why it looks that way | `docs/research/` (design sources, `RESEARCH_LEDGER.md`, `IMPLEMENTATION_AUDIT.md`) |
| German content | `docs/CONTENT_GUIDE.md` (§7: changing published content) |
| Which НОИТ rule a change touches, and its proof | `docs/compliance/` (traceability and assessment matrices, evidence index) |
| Process: issues, labels, branches, CI | `CONTRIBUTING.md` |

Never invent German. Use words from the course, or mark new ones
`"added": true` and list them in `docs/DECISIONS.md` for Yavor to check.

## Hard rules

- **Offline-first.** Every screen works with no network and no account.
  Until phase C2 lands, the release build must not request `INTERNET`
  (`tool/ci/check_release_apk.sh` fails it).
- **Content is data.** No German words in Dart, apart from grammar forms:
  articles (der, die, das, den, ein, kein, …), pronoun labels, verb
  endings and the Perfekt auxiliaries, plus the terms and fixed samples
  listed in `docs/DECISIONS.md` (2026-12-14).
  New lessons are JSON only. UI text is English or Bulgarian and lives in
  `lib/core/l10n/`, never in widgets. Bulgarian is offered only when the interface and guides are fully translated and
  Yavor has signed them off (`docs/BULGARIAN_PLAN.md`, 2026-12-12).
- **Architecture** (skill `flutter-bloc`): feature-first
  `lib/features/<f>/{domain,data,presentation}`. `domain/` imports neither
  Flutter nor drift. Repositories return `Result` (`lib/core/result/`) and
  never throw. Presentation logic lives in Cubits/BLoCs, not widgets.
  `package:fsrs` is imported only by the FSRS adapter in `features/srs`.
- **Learning rules.** Speaking (`speech_to_text`) never changes the FSRS
  schedule. No leagues, hearts, gems or guilt wording (friend
  leaderboards for account holders are allowed, `docs/VISION.md`); the streak and XP
  follow BRIEF R10 as amended 2026-12-01 (one forgiven rest day a week,
  XP only for first attempts, never in reminders).
- **Stable content ids.** Progress is keyed on item ids. Never reuse or
  delete one: retire it, raise `rev` for answer changes, use `redirects`
  for renames (CONTENT_GUIDE §7).
- **Secrets.** Never read, print or commit `android/key.properties`,
  `*.jks`, `.env*`, Supabase service keys or any token. The app may ship
  only Supabase's public (anon) key.
- **New dependencies** need Yavor's approval and a line in DECISIONS.

## Commands

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # after lib/db changes
dart format --set-exit-if-changed lib test integration_test test_driver tool
flutter analyze --fatal-infos     # must report 0 issues
flutter test                      # all green; CI runs format, analyze, test
flutter test test/content         # after any content change
bash tool/githooks/install.sh     # once per clone: secret scan, format, pre-push tests
```

The three gates (format, analyze, test) define "done" for code changes.
Run the narrowest test file while iterating, and the full suite once at
the end.

## Devices and data

- **Never run `flutter drive` or `flutter test integration_test` on a
  phone**: they uninstall the app and delete its study progress. Use the
  emulator (`-d emulator-5554`). A hook enforces this.
- Yavor's Xiaomi holds his real progress and runs a release-signed build;
  only Yavor installs on it. Benchmarks on a phone go through
  `tool/perf_frames.py` / `tool/perf_screens.py`, which install a separate
  `.perf` app.
- The audio pipeline (`tool/tts/render.sh`) needs Apple Silicon and about
  13 GB of models. After changing German text, run it if you can;
  otherwise say so in the PR, and `test/content/audio_coverage_test.dart`
  will name the missing clips.

## Git and pull requests

- Branch from `main` as `area/short-description` (for example
  `db/schema-v2`), open a PR with the template, `Closes #N`. Squash merge
  only; `CI result` is the gate.
- Only Yavor pushes to `main` directly or runs `tool/release.sh`. This is
  a project rule kept by review, not something GitHub enforces yet (the
  repo is public since 2026-12-07, so branch protection is now possible;
  turning it on is Yavor's decision). For Claude sessions, the hook
  `.claude/hooks/guard.py` blocks both in any checkout without the
  gitignored marker `.claude/maintainer.local`; it only sees Claude's
  Bash calls, not a person's own terminal.
- Commit subject `Area: what changed` (≤ 72 chars, present tense); body
  says why. Areas: Content, Practice, SRS, Speech, Settings, Library,
  Progress, Today, Learn, DB, Sync, Studio, Build, CI, Docs, Deps, Release.
- End commit messages with a `Co-Authored-By:` line for the Claude model
  that wrote the change.
- Ask before pushing, before opening or merging a PR, and before anything
  that changes GitHub settings, Supabase or Google Play.
- Do not skip git hooks (`--no-verify`).

## Keeping the record

The project's docs are its memory, and the НОИТ jury reads them.

- A judgement call or deviation from the brief: a dated entry in
  `docs/DECISIONS.md`.
- A phase or task finished: its row in `docs/WORKPLAN.md`.
- Anything measured (time, size, frames): `docs/PERF_LOG.md`, including
  attempts that did not help. Never write a number you did not measure.
- Changed setup, commands or gotchas: `docs/HANDOFF.md`.
- Docs are plain English, short sentences, absolute dates (2026-10-25).

## Working style

- Do what was asked at the scope intended. If the request looks mistaken
  or a better approach exists, say so in a sentence and continue as
  asked.
- Use plan mode for changes that touch several features, the database
  schema, sync or the content format; skip it for one-file fixes.
- Use subagents only for wide, independent investigations, not to
  re-check your own work.
- Report outcomes first, with the evidence: the command and its result,
  test counts, file paths. Say plainly what is not done or not verified.

## Skills and rules in this repo

- Skills (`.claude/skills/`): `flutter-bloc` (architecture),
  `flutter-distinctive-design` (visuals), `flutter-android-perf`
  (performance, release), `noit-grader` (jury simulation),
  `stufe-gates`, `stufe-issue`, `stufe-content`, `stufe-db-change`,
  `stufe-phase`, `stufe-handoff`, `stufe-review`, `stufe-book` (apply a book to the app), `stufe-release` (prepare a release for
  Yavor to cut), `stufe-session`
  (mandatory session entry point), `stufe-assets` (free local image
  generation in the house style), `noit-compliance` (requirement ids
  for a change), `documentation-engineering` (which docs a change makes
  wrong) and `project-quality-audit` (whole-project audit).
- Tools around Claude (set up 2026-12-02, all free): Playwright MCP for
  web pages such as Stufe Studio (not the Android app); the Dart and
  Flutter MCP (`dart`) for the app running on the emulator (screen,
  widget tree, runtime errors, hot reload); Greptile reviews PRs to `main` with the rules in `.greptile/`;
  `.cmux/cmux.json` holds the cmux workspace and gate commands; Pablooo
  MCP (free) gives real app screens as design references. Mobbin, fal and
  Higgsfield are paid and not used.
- Path rules (`.claude/rules/`) load when you touch their files: Dart
  code, tests, content, the database, CI and tooling, docs, security,
  НОИТ compliance. `python3 tool/ci/check_docs.py` checks doc links and
  compliance ids.
- Subagents (`.claude/agents/`): `german-checker` reviews German in
  content diffs before a commit; `noit-judge`, `noit-docs` and
  `noit-fixer` as in the НОИТ section above.
- Hooks (`.claude/settings.json`): `guard.py` blocks commands that would
  delete phone data, read signing files, or push to `main` from a
  non-maintainer checkout. It catches common mistakes in Claude's Bash
  calls; it is not a sandbox, so the rules above still apply.
  `format_dart.py` formats Dart files after edits. `contract.py` prints
  the session contract at start, gates edits on `stufe-session` and
  blocks paid generation tools. All need `python3`.
- Where a general skill and these project docs disagree, the project docs
  win (for example: fonts are bundled, never `google_fonts` at runtime).
