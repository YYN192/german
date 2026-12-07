# Vision audit

The docs checked against `docs/VISION.md` by the `vision-auditor` agent
on 2026-12-07, at commit `10126ec` (branch `docs/product-vision`). The
changes below are uncommitted, ready for Yavor to review.

## 1. What was read

- The authority: `docs/VISION.md`; `docs/DECISIONS.md` → "Product
  vision (2026-12-07)"; `docs/BRIEF.md` §0–§3 (with §1 and R10 as
  amended); `CLAUDE.md`; `docs/HANDOFF.md`; `docs/WORKPLAN.md`.
- НОИТ: `.claude/skills/noit-grader/references/schedule.md`;
  `docs/noit/registration.md` (read only, not edited);
  `docs/noit/documentation.md`; the section headers of
  `docs/noit/ai-declaration.md`.
- Every other Markdown file in scope, searched for the vision's
  checkpoints (audience, platforms, language, money, social, screens,
  order of work, reviews, design, team, stale facts; for reviews, a
  search for "locked", "mandatory" and "before new" found no rule that
  makes reviews a wall), and read where a hit needed context: `README.md`, `CONTRIBUTING.md`,
  `docs/ONBOARDING.md`, `docs/prompts/README.md`, `docs/user-guide.md`,
  `docs/CLOUD_DECISION.md`, `docs/AI_SYSTEM.md`, `docs/RESEARCH.md`,
  `docs/HOOKED_ANALYSIS.md`, `docs/TODAY_DECISION.md`,
  `docs/online-addresses.md`, `docs/third-party-resources.md`,
  `docs/architecture.md`, `docs/CONTENT_GUIDE.md`, `.claude/rules/`,
  `.claude/agents/noit-fixer.md`, `.claude/skills/stufe-review/`,
  `.claude/skills/flutter-distinctive-design/`, `.greptile/config.json`,
  `.github/PULL_REQUEST_TEMPLATE.md`, `.github/labels.yml`.
- Not in scope and not edited: `docs/archive/`, `docs/noit/ai/`,
  `docs/marketing/`, `docs/VISION.md`, `docs/noit/registration.md`.

Text that describes the app as it ships today was left alone, even where
the vision will change it later (the user guide, installation,
architecture, the README screen table, Fraunces in the tech stack and
licences, the present tense of `docs/noit/documentation.md` §4.1).

## 2. What was changed

| File | Line or section | Old claim | New claim |
|---|---|---|---|
| `CLAUDE.md` | Opening paragraph | "an Android-first Flutter app" | Runs on Android today; native iOS, two tracks to A2 and a paid AI tutor are planned (`docs/VISION.md`) |
| `README.md` | Intro | "no gamification" (contradicted by its own streak and XP section) | No ads or analytics; the only gamification is a forgiving streak and XP |
| `README.md` | Intro | No direction beyond accounts and Studio | One paragraph: two tracks to A2, native iOS, Stufe Plus as the one paid feature |
| `README.md` | Documentation table | No `docs/VISION.md` | Row added |
| `README.md` | Roadmap, authors | Viktor "co-author since 2026-10-25", no role | Date kept (see finding 8); role added: interface and visual design (VISION §9) |
| `README.md` | Roadmap | The cloud phases as the whole plan | Points to the VISION §4 order; says the workplan is not re-planned yet |
| `docs/HANDOFF.md` | Where to read what | No `docs/VISION.md`; contributor setup points to `docs/prompts/` | VISION row added; WORKPLAN marked "not yet re-planned"; contributor setup is `docs/ONBOARDING.md` only (the joining prompts were removed on 2026-12-07) |
| `docs/ONBOARDING.md` | §7 | No `docs/VISION.md` | Added to the reading list |
| `docs/WORKPLAN.md` | The goal | Cloud plan only | Dated note: the vision's audience, Stufe Plus and order of work; not re-planned yet |
| `docs/WORKPLAN.md` | НОИТ timeline | Idea registration "~09.12.2026" | "by 12.12.2026" (regulation schedule) |
| `docs/WORKPLAN.md` | Above the phase table | – | Dated note: C6 (web for iPhones) and C8 (AI drafts after the upload) are overtaken by VISION §4 |
| `docs/CLOUD_DECISION.md` | Top | – | "Read with VISION" note: a native iOS app (this file plans only Android plus a web version) and earlier AI drafts overtake two points; Stufe Plus added; effect on phases, budget and privacy not decided |
| `docs/TODAY_DECISION.md` | Top | – | Dated note: Today and Learn become one ladder home; this contract describes the Today page that ships until that is designed |
| `docs/HOOKED_ANALYSIS.md` | Top | – | Dated note: friend leaderboards allowed for account holders; public leagues still banned |
| `docs/RESEARCH.md` | Patterns table, leagues row | "Not used." | Leagues not used; friend leaderboards allowed since 2026-12-07, not built; public leagues banned |
| `docs/AI_SYSTEM.md` | Opening | The app "contains no generative-AI feature" (reads as permanent) | None yet; Stufe Plus is planned, separate from the development tools |
| `docs/online-addresses.md` | Addresses | Promotional site "Not planned in the workplan"; no App Store row | Site planned for later, on Vercel, domain not chosen; App Store row: not published, native iOS app planned |
| `docs/online-addresses.md` | Test accounts | Learner, reviewer, admin | Adds "Learner with Stufe Plus" for the jury, not created |
| `docs/third-party-resources.md` | iOS icons | "Stufe supports Android only" | Ships on Android only for now; a native iOS app is planned |
| `docs/noit/documentation.md` | §1 ТЕМА | Suggested name „Stufe — мобилно приложение за изучаване на немски език…“ | „Stufe: немски стъпка по стъпка“, the name in the registration draft |
| `docs/noit/documentation.md` | §4.2 | Dates from git and WORKPLAN; plan row: cloud phases only | Sources add `docs/VISION.md`; a 2026-12-07 row for the vision; the plan row adds onboarding, iOS, the ladder home and the AI tutor |
| `docs/noit/documentation.md` | §4.7 Възможности за развитие | Cloud, Studio, packs, web version, Google Play | Kept, and added: native iOS app, the two tracks, Stufe Plus, the national-round items |
| `.claude/agents/noit-fixer.md` | Disqualifier 4 | Test accounts for learner, reviewer, admin | Also a Plus learner once the tutor ships |
| `.claude/skills/stufe-review/SKILL.md` | Checks | "leagues" flagged with no exception | Friend leaderboards for account holders allowed |
| `.claude/skills/flutter-distinctive-design/SKILL.md` | "In Stufe" note | Fraunces as the bundled font, no caveat | Fraunces and the palette are not final (VISION §7) |

The Bulgarian in `docs/noit/documentation.md` (§1, §4.2, §4.7) needs a
proofread by Yavor or a fluent reader before it goes to the jury. It
says „първи етап към TestDaF“, never „подготовка за TestDaF“.

## 3. Findings for Yavor

All labelled `needs-yavor`. Ordered by what blocks 1 March 2027 or
carries legal or НОИТ risk.

| # | File | Conflict | Decision needed |
|---|---|---|---|
| 1 | `docs/WORKPLAN.md`, `docs/CLOUD_DECISION.md` | VISION §4 puts onboarding, native iOS, the ladder home and the AI tutor before 1 March 2027. None has a phase, dates or hours. C1–C6 alone were already 150–220 h at 9–14 h a week. C8 puts AI lesson drafts after the upload, and CLOUD_DECISION cuts them first; VISION §4 item 3 wants Claude drafts before it. | Re-plan: phases, hours and the cut order for all six items. Decide whether C6 (web) stays for iPhones and laptops, moves, or is dropped now that iPhones get a native app; `docs/noit/documentation.md` §4.7 and `docs/online-addresses.md` still list the web version. |
| 2 | `docs/CLOUD_DECISION.md` (What stays, Risks), `docs/BRIEF.md` §1.1 | The server "holds only what sync needs", and there is "no tracking". The tutor would store each learner's onboarding answers and usual mistakes, and send them with the conversation to an outside AI provider. Many learners are minors. C2 already plans an age band and consent, and C7 a privacy text the school approves. | What the tutor may store, where, for how long, and which provider sees it. Consent for under-14s and under-18s. Then amend the privacy rules and BRIEF §1.1. |
| 3 | `docs/BRIEF.md` §1.1, VISION §3 | Paying for Stufe Plus needs Google Play Billing and Apple in-app purchase. That is money, accounts, at least one new dependency, store fees, and a minor as the seller. VISION §10 leaves the price and limits open. | How payment works, and who is the seller of record. Each new dependency needs a DECISIONS line. |
| 4 | `docs/BRIEF.md` §0, §1.3, §3 | §0 still says the app teaches "one learner (Yavor)" and covers Unit 1. §1.3 says a web build follows "for iPhones". §3 still has four tabs with Today as home. Other agents read BRIEF as the spec. The vision's DECISIONS entry amends only §1.1, §1.4 and R10. | Amend §0 (audience and tracks), §1.3 (native iOS) and §3 (ladder home), with a DECISIONS line for each. |
| 5 | `docs/RESEARCH.md` R10 row, `docs/BRIEF.md` R10 | The evidence cited against leaderboards (Shortt et al. 2023: social comparison rewards speed over learning) is unchanged. Nothing says what a friend leaderboard would rank. Ranking by XP would reward volume, and XP is already guarded only by "first attempts". | What the leaderboard ranks, and how it avoids rewarding speed. Ideally with a source. |
| 6 | `docs/CONTENT_GUIDE.md`, `test/content/content_integrity_test.dart` | The content has no track field (IGCSE or TestDaF) and no place for Bulgarian glosses; the integrity test fails on Cyrillic. DECISIONS notes the test; the format itself is not designed. | Content-format change for tracks and Bulgarian: schema, `rev` rules, the test. |
| 7 | `docs/WORKPLAN.md` → Milestones | The "НОИТ idea project" milestone is due 06.12.2026, which has passed; registration is due 12.12.2026. The "Accounts" milestone (C1, C2) is also due 06.12.2026, and both phases are `todo`. The table mirrors GitHub milestones that a script copies into the calendar, so it was not edited here. | Move the milestone dates on GitHub, then in this table. |
| 8 | `docs/DECISIONS.md`, `README.md`, `docs/WORKPLAN.md`, `docs/noit/documentation.md` | Two dated decisions conflict: DECISIONS "Viktor Devanathan joins as co-author (2026-10-27)" and its "Amended 2026-12-02: Yavor decided Viktor … is a НОИТ co-author". README says co-author since 2026-10-25; WORKPLAN and documentation.md say 2026-12-02. Not changed here. | Which date is right; then align the four files. |
| 9 | `.github/labels.yml`, CLAUDE.md commit areas | No `area:` label or commit area for onboarding, iOS or the tutor. Labels sync to GitHub on merge, so they were not added here. | Add areas when the first issue for each is opened. |

## 4. Gaps: what the vision needs that no doc covers yet

- **Onboarding spec** (VISION §6). Questions, length, the level test,
  where the account prompts sit, and what the answers change in the
  course. The top priority, with no design doc.
- **Ladder home design** (VISION §4 item 5, §5). Replaces
  `docs/TODAY_DECISION.md` and BRIEF §3.1–3.2. It must keep "Just 5
  minutes", the catch-up plan and the weekly rhythm, or say why not.
- **Review-load rule** (VISION §5 item 2 and §10). How many new items for
  how many due reviews. BRIEF §4.3 has a daily cap and §3.1 a catch-up
  budget; neither ties new items to the review load.
- **Lesson warm-up and mixed check** (VISION §5 item 3). Not in BRIEF §4.5
  (building a session).
- **AI tutor design** (VISION §3). Prompts, the learner profile it reads,
  limits, the voice pipeline, the Edge Function, failure without network,
  and the rule that it never changes FSRS. Model and price are open in
  VISION §10.
- **Приложение 5 for AI in the running project.** `docs/noit/ai-declaration.md`
  correctly says no AI runs in the app today. When the tutor ships, it
  needs a card with the module, configuration, test mode and how to run
  it without personal keys (VISION §3).
- **Track design.** The IGCSE track waits on the 2028–2030 syllabus and
  specimen papers (VISION §10); the TestDaF track's A2 content and its
  Bulgarian are not specified.
- **Friend leaderboards** (VISION §4, national round). Ranking, privacy of
  friend codes, and how R10 still holds.
- **Problem reports and trusted reporters** (VISION §4). Not designed.
  The publishing gate is open in VISION §10.
- **Design issues** (VISION §7). New font (German and Cyrillic, bundled),
  palette, logo and the paper look have no issues yet. Removing the page
  title from the top bar is small and could go first.
- **iOS setup.** No doc covers the iOS build, signing or TestFlight, and
  HANDOFF and installation cover Android only. Apple enrolment for a
  minor is open in VISION §10.
- **Content gate.** VISION §8 says a teacher checks content before
  learners rely on it; CONTENT_GUIDE does not say how a teacher's check is
  recorded. The gate itself is open in VISION §10.
