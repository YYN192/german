# Workplan

What is being built next, by when, and what is left over from earlier
plans. Statuses: `todo` · `doing` · `done` · `skipped – reason` ·
`needs Mac – reason` · `needs Yavor`.

**To resume:** read this file, `docs/HANDOFF.md`, `git log --oneline -20`
and `gh issue list`, then run the gates. Start at the first phase of the
cloud plan below that is not `done` (`/stufe-phase`).

## Where things stand (2026-12-02)

- **The app:** Unit 1 is complete: 29 exercise types, FSRS, the
  accusative, the Perfekt, the redesigned Today/Learn/Progress/session
  screens, motion, haptics, answer sounds and the optional Stufe voices.
  It is offline-only and has no accounts yet.
- **Tests:** 1,031 pass, 4 skipped (`flutter test` on the Mac, commit
  `58503c8`). `flutter analyze` reports 0 issues.
- **Release:** the latest is v1.1.0 (2026-10-04). `main` is 29 commits
  ahead of it: the accusative, the Perfekt and the Today redesign are
  not released yet.
- **Team:** Yavor owns the project; Viktor Devanathan joined as a
  contributor on 2026-10-25, is a НОИТ co-author since 2026-12-02, and
  redoes the UI with custom assets. He works through pull requests
  (`docs/ONBOARDING.md`).
- **Main line of work:** the cloud plan (below), phase C1.

Earlier plans (the optimisation pass, the audio research, the GitHub
setup, the bundled audio and the Today redesign) are finished. Their
task tables are in
[`archive/WORKPLAN_2026-09-30_to_2026-10-23.md`](archive/WORKPLAN_2026-09-30_to_2026-10-23.md);
see [Finished plans](#finished-plans).

## The goal

Stufe goes to НОИТ 2026/27 (група VIII–X, „Софтуерни приложения“) as an
offline-first German course with optional accounts, sync across devices,
content packs and Stufe Studio, piloted with real testers before the
upload (about 28.02.2027). The design is in `docs/CLOUD_DECISION.md`.

*(Changed 2026-12-07, `docs/VISION.md`.)* The product vision sets the
audience (two tracks to A2: Cambridge IGCSE German and the first stage
toward TestDaF), Stufe Plus (a paid AI tutor) and the order of work to
01.03.2027. The plan below replaces the dates of the cloud plan.

## Build plan to 01.03.2027 (2026-12-07)

Seven workstreams that run **at the same time**. Each stream gets its
own GitHub issues (and Linear twins), its own branches and its own
Claude Code sessions, so agents can work on several streams in
parallel; Viktor owns stream 3. A stream starts when the streams it
needs have reached the step named in "Needs". Hours are estimates for
the НОИТ plan, not measurements; log real hours here as each part
closes.

| # | Stream | Owner | Dates | Needs | Contents |
|---|---|---|---|---|---|
| 1 | Foundations | Yavor + agents | 08.12–17.01 | – | C1 local groundwork (schema v2, ids, `rev`), C2 Supabase and accounts (row-level security, sign-in, delete account, age band and parent consent per `docs/TUTOR_PRIVACY.md`), C3 sync between devices |
| 2 | Onboarding | Yavor + agents | 08.12–10.01 | – (account step joins stream 1 at C2) | Spec from VISION §6 and BRIEF §3.7 by 14.12; questions, placement check, track and pace, the stored learner profile; account offer at the start and after lesson 1 |
| 3 | Interface | Viktor | 08.12–07.02 | design approval for the font and palette | Ladder home merging Today and Learn (BRIEF §3.0), paper design system from `docs/marketing/BRAND_PLAN.md`, new logo and icon, no page titles; the onboarding and tutor screens |
| 4 | Content system | Yavor + agents | 04.01–07.02 | stream 1 at C1 | C4 content packs, C5 Stufe Studio (author and reviewer roles), Claude drafts a lesson on a topic, a reviewer approves before learners see it |
| 5 | Platforms | Yavor + agents | 04.01–07.02 | Apple Developer account (a parent enrols) | Native iOS build on TestFlight; the web version (C6: Drift on the web, speaking degrades); platform packages behind interfaces. Windows, macOS and Linux later |
| 6 | Stufe Plus | Yavor + agents | 11.01–14.02 | stream 1 at C2, stream 2's profile | Edge Function with the AI key, limits, safeguards and moderation (`docs/TUTOR_PRIVACY.md`); text mode first, then voice; store purchase; jury account with Plus. Tutor T0 (contract, fixtures, domain fakes, #82): done 2026-12-14 |
| 7 | НОИТ deliverables | Yavor + Viktor | 08.12–01.03 | the others for screenshots | Registration done 07.12 (no. 221), school defence 15.12; pilot 01.02–21.02 (C7); documentation (annex 1), user guide, presentation, poster and promo site, declarations (annexes 2–5) by 25.02; upload 01.03 |

**Freeze 14.02.2027:** only fixes after it. The pilot starts on
01.02 with changing builds; from 14.02 testers switch to the frozen
build, which the НОИТ documents describe. Until the school approves
the privacy text, pilot testers use the app without an account (it
works fully offline) and without Plus; accounts, and Plus for testers
aged 16 and over or with a parent's consent, follow the approval and
stream 6 (14.02).

**What matters most** (the jury's scoring sheet, Приложение 6в: 20 general,
25 design, 35 implementation, 20 defence):

1. A complete, stable app a juror can install and use from start to end:
   onboarding → ladder → session → progress, on Android, iOS and the web.
2. Visible quality: tests and CI, clean architecture, version history the
   jury can read, security (row-level security, no keys in the app).
3. The interface: the ladder home and the paper design.
4. The innovation: FSRS with exercises, content packs from Studio, the
   AI tutor.
5. The defence package: documentation, user guide, promo materials.

**If time runs short, cut in this order:** the tutor's voice mode (text
stays), Claude lesson drafts in Studio (manual authoring stays), the web
version, then friend features (already for the national round).

**For the national round** (update allowed 17.04–08.05.2027): the
Bulgarian TestDaF track, friend leaderboards, problem reports, the
regional jury's feedback, then Windows and macOS builds if they are
cheap by then.

## Milestones

One table for every dated goal. GitHub milestones carry the due dates;
`~/school-tasks/stufe_sync.py` copies them into Yavor's calendar each
evening, so change dates on the milestone, not in the calendar.

| Due | Goal | GitHub milestone | Contents |
|---|---|---|---|
| 30.11.2026 | Pronunciation audio | Pronunciation audio (1) | #7 |
| 06.12.2026 | Accounts | Accounts (11) | C1, C2 |
| 06.12.2026 | НОИТ idea project | NOIT: idea project (8) | Annotation (accounts, sync, the three roles, Studio), registration, school defence |
| 20.12.2026 | Phone checks | Phone checks (2) | #9, #10 |
| 10.01.2027 | Sync | Sync (12) | C3 |
| 31.01.2027 | Lesson 2 | Lesson 2 (4) | #13; ships as the first content pack (C4) |
| 07.02.2027 | Content packs and Studio | Content packs and Studio (13) | C4, C5, C6 |
| 14.02.2027 | Feature freeze | none (a date) | Only fixes after this date |
| 21.02.2027 | Pilot | Pilot (14) | C7: 01.02–21.02 on Android, iOS (TestFlight) and the web; no accounts or Plus until the school approves the privacy text |
| 21.02.2027 | НОИТ submission | NOIT: submission (9) | Documentation, presentation, install guide, Play listing, declarations |
| 01.05.2027 | НОИТ national version | NOIT: national version (10) | Regional jury feedback, C8, final upload |

The milestones *Performance report*, *Accusative*, *Perfekt* and
*Repository setup* have no open issues left and can be closed.

## НОИТ 2026/27 timeline

Stufe is the НОИТ 2026/27 project of Yavor Nikolov and Viktor Devanathan
(the regulation allows up to two students per project). Both students'
details went into the idea registration (done 2026-12-07, no. 221) and the signed
declarations (annexes 2–4).
The NASA Space Apps Challenge is a separate event and has nothing to do
with Stufe.

The dates come from the official 2026/27 НОИТ regulation („График на
провеждане“), read on 2026-12-02; its full text is in
`.claude/skills/noit-grader/references/regulation-2026-27.txt`.

| Date | НОИТ stage |
|---|---|
| by 12.12.2026 (done 2026-12-07, no. 221) | Register the idea project on edusoft.fmi.uni-sofia.bg, in Bulgarian (name, supervisor, annotation, group, direction) |
| by 15.12.2026 | Municipal round: defend the idea before the school commission with the printed annotation |
| 30.01.2027 | Electronic submission for the regional round opens; online parts must be reachable from here |
| by 25.02.2027 | НОИТ documentation (annex 1) and declarations (annexes 2–4) on paper to the school commission |
| by 01.03.2027 | Upload source and executable, documentation, presentation, install/uninstall guide, AI declaration (annex 5) |
| by 06.03.2027 | Regional round: public defence and demo |
| 17.04.2027 | Finalists published |
| 08.05.2027 | National round: 1-hour individual test + 20-minute defence |
| to 08.06.2027 | Online parts must stay reachable (a month after the national round) |

`tool/noit_archive.sh <рег. №>` builds the submission archive;
`noit-fixer` (`.claude/agents/`) lists what is still missing.

- The regulation calls publishing a mobile app in its official store
  good practice, so a Google Play listing is part of the submission
  milestone.
- From phase C2 the server counts as an online part of the project: it
  must stay reachable from 30.01 to 08.06.2027, with working test
  accounts (`docs/CLOUD_DECISION.md` → НОИТ requirements).

## Accounts, sync and Stufe Studio (2026-10-23, `docs/CLOUD_DECISION.md`)

Yavor approved optional accounts with sync on Supabase Cloud, the
ZimaBlade for backups, and Stufe Studio as the content management system
on 2026-10-23. The design, the content-change rules and the sources are
in `docs/CLOUD_DECISION.md`; the brief change is in `docs/DECISIONS.md`.

Hours assume Claude Code writes most of the code and Yavor reviews and
tests on the phone. They are estimates, not measurements; log the real
hours per phase here as each one closes.

*(Changed 2026-12-07: the phase contents below still hold, but their
dates are replaced by the streams in "Build plan to 01.03.2027" above.
Claude lesson drafts move from C8 into stream 4, before the upload; the
native iOS app joins the web version in stream 5.)*

| Phase | Dates | Hours | Contents | Status |
|---|---|---|---|---|
| C0 Decision and docs | 23.10 | – | `CLOUD_DECISION.md`; BRIEF §1 amended; DECISIONS; CONTENT_GUIDE §7; this plan | done |
| C1 Local groundwork | 26.10–15.11 | 10–15 | Drift schema v2: UUIDs for append-only rows, `userId`, `updatedAt`, `deletedAt`, migration tests; item `rev`, `retired`, pack `redirects` in the parser; the answer fields of each kind and bank; the validator compares a version with the last one | todo |
| C2 Supabase and accounts | 16.11–06.12 | 20–30 | EU project; tables mirroring Drift; row-level security and its tests; email and Google sign-in; Settings → Account, delete account, age band and consent; privacy page; `INTERNET` and every no-INTERNET gate updated together (DECISIONS lists them); daily keep-alive; ZimaBlade nightly backup and a first restore test | todo |
| C3 Sync | 07.12–10.01 | 40–60 | Offline queue, push and pull, the per-table rules, per-device settings list; tests that sync two simulated devices offline and back; phone and emulator on one account | todo |
| C4 Content packs | 11.01–24.01 | 25–35 | Packs in Supabase, download, SHA-256, apply in one transaction, rollback; the card rules of CONTENT_GUIDE §7; bundled content stays the floor; Lesson 2 ships as the first pack | todo |
| C5 Stufe Studio v1 | 11.01–07.02 | 35–50 | Flutter web, admin and reviewer sign-in; parser and validator in a shared package; nouns, verbs, words, phrases, sentences; exercise preview; draft → approval → publish | todo |
| C6 Web version | 25.01–07.02 | 20–30 | The app on the web for iPhones and laptops: Drift on the web, audio, speaking degrades as with no recognizer; tablet layouts | todo |
| Feature freeze | 14.02 | – | Only fixes after this date | – |
| C7 Pilot and hardening | 01.02–21.02 | 15–25 | Pilot with the classes from 01.02 on Android, iOS (TestFlight) and the web; without accounts until the school approves the privacy text, Plus only after stream 6 (14.02); security pass, sign-in rate limits; test accounts for the three roles; НОИТ documentation of the architecture; real usage numbers for the documentation | todo |
| C8 After the upload | 01.03–01.05 | 40–60 | AI lesson drafts with reviewer approval; the audio queue to the Mac; Windows, macOS and iPad builds; uptime check through the НОИТ window | todo |

**Budget.** C1–C6 is 150–220 hours in the 16 weeks to the freeze, about
**9–14 hours a week**, on top of the work in the next section. C7 adds
15–25 hours up to the upload. Yavor's weekly hours are not known yet; if
they are below about 9, cut in this order: the web version (C6) to after
the upload, then Studio v1 down to nouns only.

**Issues.** The cloud milestones have no issues yet. `/stufe-phase C1`
proposes them, one per piece that can be reviewed alone, and creates
them after Yavor approves the list.

## Alongside the cloud plan

Work that is not part of a phase but must be done before the freeze.

| Item | Issue | Status |
|---|---|---|
| Listen to and approve the letter and minimal-pair clips in both voices | #7 | done – 2026-12-07: Yavor approved all 144 clips; 31 rejected clips replaced by takes he picked; Tier/Teer and Zoo/so stay on the phone voice |
| Typography v2: Source Serif 4 and Stufe Sans, nine-step scale, German-serif rule, tests, emulator check at 1.0, 1.6 and 2.0 text (`docs/research/TYPOGRAPHY.md`) | #69 | done on `ui/typography-v2` 2026-12-09 – phone not checked, frame time and cold start not measured |
| Render Stufe-voice clips for the 319 strings in `tool/tts/pending.txt` (the accusative, Perfekt and Today sentences); until then they use the phone voice | – | needs Mac – `tool/tts/render.sh` |
| Microphone permission and offline recognition on the Xiaomi | #9 | doing – emulator (Pixel 9, Android 16, 2026-12-13): prompt only on the first "Say it" pass; refusal hides "Say it" and the session completes pass; refusal after a restart failed (asked again), fixed by saving Speaking exercises off; offline fallback after a silent attempt fixed. Phone: grant remembered and airplane mode not checked yet |
| TalkBack through a full session on the phone | #10 | doing – 2026-12-13: code audit, fixes and tests for every exercise type, feedback, summary, Today and Progress; walked on the emulator's accessibility tree (DECISIONS → "TalkBack through a whole session"). The pass on the Xiaomi with Yavor is still open |
| Release 1.2.0 (accusative, Perfekt, Today redesign) with `tool/release.sh`, then install it on the phone after a fresh backup | – | needs Yavor |
| Tap-to-sound latency of the Stufe voices on a device | – | todo – not measured |
| Did the Today redesign help? `python3 tool/today_compare.py <backup.json> 2026-10-07`, about six weeks after it shipped (from 2026-11-18); raw numbers, no graphs | – | needs Yavor – a backup from the phone |
| Lesson 2 content as JSON | #13 | blocked – needs the handouts |
| Guard hook misses `git push` with `2>&1` | #30 | todo |
| Go back to `flutter symbolize` once it reads the new symbols | #21 | todo |
| UI overhaul, part 1 (2026-12-01, branch `ui/overhaul`): R10 amended for a streak and XP, new design tokens, Today, the session and Progress redesigned, five unused members removed | – | done (PR #44, `ddf38e6`) |
| *Hooked* applied (2026-12-01, `docs/HOOKED_ANALYSIS.md`): reminder tap → session, milestones, memory-hook links, long-session note | – | done (PR #44, `ddf38e6`) |
| *Designing Interfaces* applied (2026-12-01, `docs/DESIGNING_INTERFACES_ANALYSIS.md`): answer prompt, no exit dialog, optional leech sheet, items left, chart datatips, reading width | – | done (PR #44, `ddf38e6`) |
| UI overhaul, part 2 (2026-12-02, `docs/research/`): design research library (12 sources, ledger, audit); Learn staircase with the next step, topic page with one primary action, Library, word page and Settings fixes, themed sliders and switches | – | done (`f414ac3`, on `main`) |
| UI overhaul, part 3 (2026-12-02): motion, vibration and sound (`animations`, `flutter_animate`, Android confirm/reject haptics, synthesised answer sounds with a Settings switch), BRIEF §10 amended; DECISIONS → "Motion, vibration and sound" | – | committed (`c810dbb`) – the sounds were not in `pubspec.yaml`, so never played, until 2026-12-13; vibration and sound to check on the Xiaomi |
| UI overhaul, part 4 (2026-12-02): *Tapworthy* (S14) read and applied: "Don't know" away from Check, choice options anchored at the bottom, full-width Continue, wider grade-button gaps, red destructive dialog buttons; `docs/research/STUFE_TAPWORTHY_*` | – | committed (`c810dbb`) – one-handed check on the Xiaomi |
| The Today comparison above now also sees the streak (from 2026-12-01): compare only up to 2026-11-30, or read later weeks as "Today redesign plus streak" | – | needs Yavor |
| Agent workflow enforced (2026-12-03, PR #47): `contract.py` gates repo edits on `stufe-session` (subagents through their parent's session), blocks paid generators; CI "PR links" checks `Closes #N` and the Linear key | – | in review (#47) |

**Decisions waiting for Yavor** (label `needs-yavor` when they become
issues):

- **Licence.** Decided 2026-12-02: GPL-3.0 in `LICENSE`. Viktor's
  agreement as co-author: confirmed by Yavor on 2026-12-14; Viktor's own
  written record is still to come. Open: "version 3 only" or "or later".
- **Jury access.** Done 2026-12-07: the repository is public
  (https://github.com/YYN192/german), so the jury can read the version
  history.
- **Viktor's НОИТ role.** Decided 2026-12-02: co-author. The
  registration says two participants, he needs his own edusoft
  profile, and he fills in and signs annexes 2/3, 4 and 5 too. His
  role: redoing the whole UI with custom assets. Every asset he adds
  goes into `docs/third-party-resources.md` (own work or its licence),
  and any made with AI (for example the `stufe-assets` skill) into the
  AI declaration.

## Finished plans

| Plan | Dates | Result | Details |
|---|---|---|---|
| Build brief, milestones M0–M7 | to 2026-09-30 | The app as specified in `docs/BRIEF.md` | `docs/HANDOFF.md` → Milestones |
| Optimise and finish (phases 0–7) | 2026-09-30 to 2026-10-06 | Correctness fixes, faster startup and data paths, release signing, 22.47 MB APK, the Definition of Done walked; per-screen benchmark and report | Archive; `docs/PERF_LOG.md`; prompt in `archive/OPUS_PROMPT.md` |
| Pronunciation audio research | 2026-10-02 | Qwen3-TTS chosen in a blind listening test | `docs/TTS_RESEARCH.md`; prompt in `archive/TTS_RESEARCH_PROMPT.md` |
| GitHub setup | 2026-10-02 | CI, security scans, issue forms, labels, board, Claude workflows, releases | `CONTRIBUTING.md`; DECISIONS → GitHub setup |
| Bundled audio as an option | 2026-10-03 | 1,640 clips, Settings → Voice, released in v1.1.0 | `docs/TTS_DECISION.md` → Implementation |
| The accusative and the Perfekt | 2026-10-06 | E28 and E29, with new content banks | DECISIONS → The accusative, The Perfekt |
| Today redesign | 2026-10-06 to 2026-10-07 | The notebook page, catch-up plans, weekly rhythm, launcher shortcut, one-shot reminders | `docs/TODAY_DECISION.md` |
| Shared Claude Code setup | 2026-10-25 | `CLAUDE.md`, `.claude/` rules, skills, agent and hooks; onboarding | `docs/ONBOARDING.md` |
