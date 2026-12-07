# *Hooked* applied to Stufe (2026-12-01)

Yavor asked for Nir Eyal's *Hooked: How to Build Habit-Forming Products*
(2014, with Ryan Hoover) to be read in full and each principle applied
to Stufe. The book was read cover to cover: the introduction, all eight
chapters, the appendix and the notes. This file restates its ideas in
our own words, says where each one already lives in Stufe, and says
what changed, what was refused and why. It sits under BRIEF R10 as
amended on 2026-12-01 (`docs/DECISIONS.md` → "Streak and XP").

> **Note 2026-12-07** (`docs/VISION.md`): R10 now also allows
> leaderboards for learners with accounts, among friends added by code
> (row 13 below). Public leagues stay banned. Nothing here is built yet.

## The model in one paragraph

Eyal describes a loop of four steps. A **trigger** (outside, like a
notification, or inside, like a feeling) prompts an **action**, the
simplest thing done in hope of a reward. A **variable reward** satisfies
the need but leaves some curiosity. An **investment**, a small bit of
work the user puts in, makes the product better next time and sets up
the next trigger. After enough loops, the inside trigger alone brings the
user back, and the behaviour becomes a habit.

## Who the habit is for (the book's exercises)

- **The habit:** a short daily review session in Stufe.
- **User narrative:** Yavor, a 9th-grade student in Sofia, learning German
  through English for school. After school he has a few spare minutes on
  the bus or before homework, and he worries he will blank on der/die/das
  in the next test.
- **5 whys:** Why open Stufe? To review. Why review? So the words stay.
  Why should they stay? To keep up in German class. Why does that matter?
  So the test doesn't go badly. Why care? **The fear of forgetting what was
  already learned, and of falling behind.** That feeling is the internal
  trigger Stufe answers. The answer is a short, finite session that says
  exactly how much is due.
- **"Every time the learner worries they are forgetting German, they open
  Stufe and do today's reviews."**

## Principle by principle

| # | Principle (chapter) | Already in Stufe | Changed on 2026-12-01 |
|---|---|---|---|
| 1 | A habit is an automatic response to a cue (Intro, 1) | Daily reviews at a stable time | This file names the habit and its cue |
| 2 | Habit Zone: a behaviour becomes a habit when it is frequent enough and useful enough (1) | FSRS makes a daily session useful every day | – |
| 3 | New habits fade first, so early repetition matters (1) | New-item cap; catch-up plan after a break | – |
| 4 | Products start as nice-to-haves and become needs; a habit is not an addiction (1) | R10 limits | Self-check below (Manipulation Matrix) |
| 5 | An external trigger should show one clear next action (2) | One Begin button; reminders state real counts | **A reminder tap opens the session itself** |
| 6 | Trigger types: paid, earned, relationship, owned (2) | Owned: reminders, launcher shortcut "Just 5 minutes" | Relationship triggers (sharing) wait for a store link and accounts |
| 7 | Internal triggers are feelings; find them with user narratives and "5 whys" (2) | – | Narrative and 5 whys above |
| 8 | Send the external trigger when the internal one is likely to fire (2) | The learner picks the reminder time | – |
| 9 | Behaviour = motivation × ability × trigger; improve ability first (3) | One action; minutes shown | The reminder tap removes two taps |
| 10 | Ability depends on time, money, effort, brain cycles, social fit, routine (3) | Time: "about 4 minutes"; free; one button; fits a routine | – |
| 11 | Heuristics: scarcity, framing, anchoring, endowed progress (3) | Honest framing; the course step | Fake scarcity and fake head-start progress refused as deceptive |
| 12 | Wanting peaks before the reward; predictable rewards go stale (4) | The summary was the same every time | **Milestones that appear only when earned** |
| 13 | Rewards of the tribe (social) (4) | None: Stufe is solo and offline | Later, with accounts (cloud plan); leagues stay banned |
| 14 | Rewards of the hunt (feeds, information) (4) | – | Refused: infinite feeds are an attention-capture pattern |
| 15 | Rewards of the self: mastery, completion, competence (4) | Feedback, XP, the course step | **"Today counts", 7/30/100/365-day marks, a new best streak, every 1,000 XP** |
| 16 | A reward must fit the user's real need; points alone don't (4) | XP is weighted by correctness | – |
| 17 | Keep autonomy; pressure causes push-back (4) | Reminders off by default and offered once | **The offer now says it can be turned off** |
| 18 | Finite variability goes stale; open-ended content keeps interest (4) | Own cards; mixed exercise types | Content packs (cloud plan) are the long-term answer |
| 19 | Ask for an investment right after the reward (5) | Reminder offer after the first finished day | **Tap a "to watch" word in the summary to add a memory hook** |
| 20 | Stored value: content, data, followers, reputation, skill (5) | Progress, own cards, memory hooks, and the skill itself | Hooks reappear in later feedback (`MnemonicLine`) |
| 21 | An investment should load the next trigger (5) | Reminders reschedule with real counts after every change | – |
| 22 | Ask for investment in small steps (5) | Facets unlock gradually | – |
| 23 | Manipulation Matrix: would the maker use it, and does it improve lives? (6) | Yavor uses Stufe for his own German class | Answer below |
| 24 | Makers of habit-forming products should notice unhealthy use (6) | A late-night note on Today | **A note after a 45-minute session** |
| 25 | Case study (a reading app): small daily chunks, easy start, audio, a "day complete" moment (7) | Small sessions, audio, the week strip | "Today counts" in the summary |
| 26 | Habit testing: identify habitual users, codify their path, modify the product (8) | No telemetry, on purpose | Plan below, using exported backups |
| 27 | Where to look: your own needs, nascent behaviours, new interfaces (8) | Built for Yavor's own course | – |

## What was refused, and why

- **Scarcity and fake progress** (ch. 3): Stufe never shows invented
  limits or a pre-filled bar. Its numbers are honest (BRIEF §2, R10).
- **Random rewards and feeds** (ch. 4): milestones come only from real
  thresholds the learner crossed. Nothing is random, and there is no
  endless scroll. These are attention-capture patterns (Monge Roffarello
  et al. 2023, in `docs/RESEARCH.md`).
- **Leagues and social pressure** (ch. 4): banned by R10. Social features
  wait for accounts, and would start as encouragement between learners,
  not ranking.
- **Sharing buttons** (ch. 2, 7): there is no store page to link to yet,
  and the release build has no network access until phase C2.

## Manipulation Matrix (ch. 6)

Would the maker use it? Yes: Yavor studies his own course with Stufe on
his phone. Does it materially improve users' lives? Its aim is German
the learner keeps, measured by recall, not by time in the app. So Stufe
is a **facilitator**. The book asks facilitators to watch for overuse;
Stufe does so with the late-night note and the 45-minute note. Neither
one blocks practice.

## Habit testing plan (ch. 8)

Stufe sends no analytics. The three steps use data the learner exports.
1. **Identify:** a habitual learner studies on at least the number of
   days a week they chose. `tool/today_compare.py` reads a backup.
2. **Codify:** compare the first two weeks of habitual and non-habitual
   testers (with their consent, from backups). Look for a shared step,
   such as writing a first memory hook or setting a reminder.
3. **Modify:** move that step earlier for everyone, then compare again.

No number is claimed here; none has been measured.

## Code (2026-12-01, branch `ui/overhaul`)

- Milestones: `milestones()` in
  `lib/features/progress/domain/services/streak.dart`, shown by
  `SessionSummaryView`.
- Memory-hook links and the long-session note:
  `lib/features/practice/presentation/widgets/session_widgets.dart`.
- Reminder tap: `ReminderScheduler.onOpened`, wired in `lib/app/app.dart`.
- Tests: `test/features/progress/streak_test.dart`,
  `test/features/practice/session_summary_test.dart`,
  `test/app/shortcut_test.dart`.
