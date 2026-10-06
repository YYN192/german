# What the Today screen should be: research

Written 2026-10-06 against commit `e3cd2c2`. Every source was read on
2026-10-06 unless a row says otherwise. "Company blog" means not peer
reviewed. "Inference" marks my own reasoning.

## Recommendation in three sentences

Make Today **a dated page in a notebook with one sentence and one button**:
the sentence says what today holds ("12 reviews and 5 new words. About 6
minutes."), the button starts it, and when it's done the plan is crossed
off and the page says when the next reviews are due. Around that, show
the learner's **step in the course** (one line and a 19-step staircase),
**this week** (Monday to Sunday, starting fresh every Monday) and the
**words that keep slipping** as a practice action. After a break, replace
the bill with a **paced re-entry plan** that starts with the words most
likely still remembered. Do **not** add a consecutive-day streak. Instead,
optionally amend R10 to allow a weekly rhythm against a number of days
the learner chooses, plus a page count of days studied that never goes
down (the proposed wording is in `TODAY_DECISION.md`).

The concept page is `docs/today_concepts.html`. The build contract is
`docs/TODAY_DECISION.md`.

---

## 1. Audit of the current screen

Captured on the `Pixel_9_API_36` emulator (dark, light, 2.0× text,
2560 × 1600 px) and with a throwaway widget test that renders the real
`StufeApp` over seeded drift data and the bundled fonts (fresh install,
cap reached, a year of steady use, 3, 10 and 30 days away, everything
done, dark, 2.0×, 1200 dp wide). Files: `build/today_research/audit/`
(not committed). The renderer is `build/today_research/audit_test.dart`.

Severity: **4** blocks the screen's job, **3** misleads or loses the
learner, **2** friction, **1** cosmetic.

| # | Finding | Evidence | Heuristic / rule | Sev. |
|---|---|---|---|---|
| A1 | **The minute estimate undercounts.** It multiplies the median *time to answer* by the screens planned. That time runs from the prompt (after its audio) to Check. It leaves out reading the feedback, tapping Continue, intro cards and the wrong items that come back 3–5 later. On the emulator, "11 reviews · 5 new · ~2 min" is 21 screens at about 6 s each. | `today_cubit.dart:139-147`, `session_page.dart:_responseMs` | R-honest numbers; Nielsen #1 (system status) | 4 |
| A2 | **After a break it shows a bill, not a plan.** 10 days away: "274 reviews due · 0 new available · ~20 min". A session stops at 150 (`maxReviewsPerSession`) and the copy doesn't say so. The 20 minutes describe neither 274 nor 150 honestly (see A1). Nothing says how to get back on track. | `w_break_10.png`, `w_break_30.png` | Nielsen #1, #9; R10 (no guilt) | 4 |
| A3 | **The finished state is a dead end.** "All caught up for today." + "0 reviews due · 0 new available · ~0 min", and both buttons are disabled. It doesn't say when the next reviews are due or offer anything useful. | `w_all_done.png` | Nielsen #3 (user control), #10; peak-end | 3 |
| A4 | **The 14-day dots read as a record of absence.** On a fresh install it's 14 empty circles. After a break it's 3 filled dots then 11 empty ones. The empty-circle style is the same for "missed" and "hasn't happened". | `w_first_run.png`, `w_break_10.png` | R10 intent; Silverman & Barasch 2023 (highlighting broken runs lowers engagement) | 3 |
| A5 | **The heading repeats the button.** "Start session" twice in the same card. | `emu_current.png` | Nielsen #8 (minimalist) | 2 |
| A6 | **Two actions with no explained difference.** "Quick 5" has the same visual weight as the main action and no description. On first run it's disabled with no reason given. | `w_first_run.png` | Nielsen #6 (recognition), #1 | 2 |
| A7 | **Nothing says where the learner is in the course or what comes next.** Today doesn't link to Learn, topics or guides. | all states | Competence (SDT); progress monitoring | 3 |
| A8 | **First run greets a beginner with zeros.** "0 reviews due · 10 new available · ~3 min" and a disabled button. Nothing says the first 10 items are the alphabet. | `w_first_run.png` | Nielsen #2 (match the real world) | 3 |
| A9 | **"Weak spots" links lead to reading, not retrieval.** Each chip opens the word page. "y (short)" is a sound rule shown with no context. | `w_year_steady.png` | R1, anti-pattern "rereading as study" | 2 |
| A10 | **About half the phone screen is empty, and the wide layout is a stretched phone column.** On 2560 px the buttons are about 1700 px wide. | `emu_current.png`, `emu_wide.png` | Brief §10 layout | 2 |
| A11 | **The cap note nudges toward more new items.** "Change the limit in Settings if you want more." | `w_cap_reached.png` | Anti-pattern "drowning in new cards" | 1 |
| A12 | **Reading order.** The uiautomator dump lists "Last 14 days" before the start card. TalkBack itself wasn't run, so verify this in implementation. | emulator `uiautomator dump` | Accessibility | 1 |
| A13 | **At 2.0× the title wraps to two lines and pushes the action down.** There's no clipping, but the action sits halfway down the screen. | `w_break_10_2x.png` | Brief §10 accessibility | 1 |

**Keep:** the counts are real (due and new numbers come straight from
the repository), the tone is calm, leeches are surfaced, the screen
reloads after a session and on progress changes, pull to refresh works,
the TTS banner is honest, and Settings lives behind the gear. The load is
cheap (`TodayCubit.load` 13 ms wall / 6.2 ms UI stall on the Mac, and
Today's first frame is 44.3 ms on the Xiaomi in profile mode, from
`PERF_LOG.md`).

---

## 2. Teardown: how other apps do their home screen

Public sources only: help centres, official blogs, store listings,
reviews. No app was installed or signed into. Where a source didn't show
a detail, the cell says "not verified". "Missed day" means what happens
after a gap.

### Language and SRS apps

| App | Above the fold / primary action | Progress | Consistency | Finished state | Missed day / backlog | Notifications / widget | Source |
|---|---|---|---|---|---|---|---|
| **Duolingo** | The path with the next lesson node, streak count and gems in the top bar; the next node is the action | Path position, units, XP | Streak (one lesson extends it), up to 2 Streak Freezes, paid Streak Repair, a time-limited free revival event for lost streaks of 30+ days | Streak extension screen with animation; daily quests | Streak resets to 0 unless a Freeze is equipped | Bandit-optimised reminders; widget shows streak and whether today's lesson is done, and Duo gets more desperate toward midnight | Duolingo blog (Yu 2020-11-19; Mansur 2022-01-31; Mansur & Shuttleworth 2023-08-29); Android Authority (streak revival); deceptive.design |
| **Babbel** | First tab "Learn": upcoming lessons; personal updates on top (check your level, review vocabulary, streak) | Course and lesson progress | Streak updates on the Learn tab | not verified | Review suggestion appears in the updates area | Widget (help centre) | support.babbel.com "New app interface", "Babbel widget" |
| **Busuu** | Study Plan: chosen days, time and minutes (5–30, 10 recommended), estimated completion date | Plan progress toward a level and certificate | Weekly plan of chosen days | not verified | Plan can be adjusted at any time | Optional reminders on chosen days | Busuu blog "Study Plan"; help.busuu.com |
| **Memrise** (2025 redesign) | Home with lessons; "My Words" from a book icon | "My Journey" through real-world stages | "No pressure, just encouragement"; "celebrate every effort" | not verified | not verified | not verified | memrise.com/blog (2025-07-31 walkthrough) |
| **Anki / AnkiDroid** | Deck list with new, learning and due counts per deck; Study | Stats screen, separate | None built in | "Congratulations! You have finished this deck for now." | Backlog stays as a due count. 24.11 adds a load balancer (spread reviews within the fuzz range), Easy Days (lighter days of the week), and sorting by descending retrievability, which its simulations show is better with a backlog | None | Anki 24.11 release notes; AnkiDroid 2.20 changelog |
| **WaniKani** | Dashboard: lessons and reviews counts, review forecast by hour | Level progress | None official (community heatmaps) | Zero reviews, next review time in the forecast | Vacation mode pauses the schedule | Third-party notifiers | knowledge.wanikani.com "Review Forecast"; community threads |
| **Bunpro** | Dashboard with reviews count and forecast (hourly or daily, running totals) | Grammar points by level | Streak-like stats | not verified | Vacation mode (free), with documented bugs | not verified | bunpro.jp support "General Settings"; community "Dashboard 2.0" |
| **Lingvist** | "Hub": weekly learning history, active decks | Words learned, decks | Weekly history; recommends sets of 50 cards on about 4 days a week | Daily goals: 100 cards, 20 new, 80% correct (about 20 min) | Fewer cards per day advised | not verified | lingvist.com blog "Fewer cards per day"; "Improved milestones"; help FAQ |
| **Clozemaster** | Play / review; points | Levels, points | Streak (days reaching the points goal) **and** "Days played" (total, never lost) shown separately | not verified | Changing the daily goal reset the streak (user reports) | not verified | forum.clozemaster.com threads; StoryLearning review |
| **Drops** | One "drop" of words | Topics mastered | Deliberate cap: free tier 5 minutes a day, next drop after 10 hours | Session ends at the cap | not verified | not verified | WhistleOut and FluentU reviews (secondary) |
| **Speak** | Home with progress and what's next (winter 2025 refresh) | Lessons | Streak; "Not yet extended" means "at risk" | Streak progress screen after the first lesson of the day | Streak at risk | Reminders | help.speak.com "Streak 101"; speak.com winter-2025 post |
| **Pimsleur** | Today's lesson (about 30 min audio) | Lesson count | Streaks | not verified | not verified | Reminder notifications | App Store listing; pimsleur.com app page |

### Daily-practice apps outside language learning

| App | Above the fold / primary action | What it does well | What would be wrong for Stufe | Source |
|---|---|---|---|---|
| **Headspace** (Today tab, June 2026 refresh) | A checklist of daily "Essentials" (today's meditation, the wake-up, a 1-minute breath). From about 18:00 it switches to wind-down content | Time of day changes the offer; a checklist closes the day | A content feed and AI chat below the fold, which is discovery and doesn't fit a course | help.headspace.com "Refreshed Today Tab Experience June 2026" |
| **Calm** | Daily Calm (about 10 min) in the first carousel | One fresh daily item, always the same place | Streak and stats live on a separate dashboard; daily content is new every day, while Stufe's content is review | support.calm.com "Daily Calm", "Stats and streak" |
| **Apple Fitness** (watchOS 11) | Three rings | Since 2024, rings can be paused (a day, a week, up to 90 days) without breaking award streaks, and goals can differ by weekday | Rings measure effort, not learning; three goals at once is more than Stufe needs | Apple support "About watchOS 11 updates"; MacRumors 2024-09-16; BGR |
| **Oura** | One Readiness score from contributors measured against personal baselines (about 2 weeks to learn) | One honest number that says how to approach the day; Rest Mode | A daily score that barely moves when you're steady becomes noise | support.ouraring.com Readiness; ouraring.com blog |
| **Things 3** | Today list, with a "This Evening" section | Today as a finite list; the evening split | It's a task manager, so the learner would be writing the list; in Stufe the scheduler writes it | Cultured Code via 9to5Mac 2017-05-18 |
| **Finch** | The pet and today's goals | No punishment for missed days, only an optional reflection | A virtual pet and currencies; rewards for opening the app | Reviews (WhistleOut, habitbox, MetaFilter) |
| **Atoms** (James Clear, 2024) | Today's habits | "Don't miss twice": a one-day buffer, and identity framing | Habit tracking of self-reported actions; Stufe measures real retrieval | Fortune 2024-02-14; App Store listing; user review |
| **Brilliant** | Home with the next lesson and streak | Streak "charges" absorb a miss; widget | Streak counter (R10) | brilliant.org help "What is a streak?" |

**What the best ones share.** One next action, sized in minutes (Busuu,
Calm, Headspace). Today as a finite list that ends (Things, Headspace).
Forgiveness built into the consistency model: freezes and charges
(Duolingo, Brilliant), paused rings (Apple), "don't miss twice" (Atoms),
no punishment (Finch). A total that can't be lost next to the run that
can (Clozemaster's "Days played"). And for SRS apps, a forecast of what's
coming (WaniKani, Bunpro, Anki).

**What would be wrong for Stufe.** Loss-framed streaks and paid repair
(Duolingo says it "tap[s] into loss aversion"; deceptive.design lists paid
streak repair). Vacation modes that push reviews back (WaniKani, Bunpro):
memory doesn't pause, and FSRS already handles overdue cards. Rewards
for opening the app. Feeds of things to browse.

---

## 3. Evidence by research question

### A. What is a Today screen for?

1. **Its jobs, in order of importance for the 200th open** (inference,
   built on the teardown): (1) say what today holds and start it with
   one tap; (2) give a reason to start now: it's small, it's known, and
   it moves you forward; (3) close the day when it's done and say when
   to come back; (4) show progress that answers "is this working?";
   (5) orientation (where am I in the course). Discovery matters least in
   Stufe, since the scheduler decides what to study. On the 2nd open,
   orientation and invitation matter more and history means nothing,
   which is why first run gets its own state.
2. **One dominant action, not a dashboard.** Choice overload is not
   reliable: Scheibehenne, Greifeneder & Todd (2010, *JCR* 37(3), 63
   conditions, N = 5,036) found a mean effect of virtually zero with
   large variance. So the case for one action isn't "options paralyse".
   It is about friction and defaults: a single, specific next action is
   the default most people take, and implementation intentions (if-then
   plans) improve follow-through (Gollwitzer & Sheeran 2006, *Advances in
   Experimental Social Psychology* 38, 94 tests, d = .65). Fogg's model
   (behaviour = motivation × ability × prompt; Fogg 2009, Persuasive '09)
   says lowering effort ("about 6 minutes", "just 5 minutes") makes
   behaviour likelier at any level of motivation. Keep one escape hatch
   (the 5-minute option) for low-ability days: Duolingo found that
   lowering the bar for a day to count raised day-14 retention by 3.3%
   (company blog, Yu 2020).
3. **How Today changes across the day and the learner's life** is
   covered by the States table in the decision. Evidence used: fresh
   starts at temporal landmarks (Dai, Milkman & Riis 2014, *Management
   Science* 60(10): gym visits and goal commitments rise at the start of
   a week, month or semester), which is why the week restarts on Monday.
   Sleep between practice sessions halves relearning trials and improves
   recall at 1 week and 6 months (Mazza et al. 2016, *Psychological
   Science* 27(10)), which is why the late-night state makes a short
   session respectable. Headspace switches content after about 18:00
   (help centre, June 2026).

### B. Teardown

See §2.

### C. Retention and habit research

- **Habit formation.** Lally et al. (2010, *EJSP* 40(6),
  doi:10.1002/ejsp.674) found a median of 66 days to 95% of the
  automaticity plateau, with a range of 18–254. That figure comes from
  39 of 96 participants whose data fitted the model. **Missing one
  opportunity did not materially affect** automaticity. Long breaks were
  not tested (as summarised by The Behavioral Scientist). A rule that
  wipes everything after one miss contradicts this finding.
  Context cues matter more than motivation for repeated behaviour (Wood
  & Neal 2007, *Psychological Review* 114(4); cited from the literature,
  link not opened). This supports a stable time and place, which the
  reminder time already captures.
- **Implementation intentions** (Gollwitzer & Sheeran 2006, d = .65).
  Is it worth asking *when and where*? Yes, but cheaply: the reminder
  time already is a "when". The decision doesn't add an onboarding
  questionnaire. It offers the reminder time once, after the first
  finished day.
- **Motivation (SDT).** Autonomy, competence and relatedness (Ryan &
  Deci 2000, *American Psychologist* 55(1); cited from the literature).
  Engagement-contingent rewards undermine free-choice intrinsic
  motivation (Deci, Koestner & Ryan 1999, *Psychological Bulletin*
  125(6), 128 studies: d = −0.40 engagement-contingent, −0.36
  completion-contingent, −0.28 performance-contingent). Unexpected
  rewards and positive *informational* feedback did not undermine it. A
  streak is an engagement-contingent reward (inference). Competence-
  supporting feedback is what the course step, the recall figure and
  "27 right the first time" provide. Self-efficacy comes mostly from
  mastery experiences (Bandura 1977, *Psychological Review* 84(2); cited
  from the literature). Today should show mastery, not attendance.
- **Progress effects.** The goal-gradient effect: people speed up near a
  goal, and a 12-stamp card with 2 stamps already given is finished
  faster than a 10-stamp card (Kivetz, Urminsky & Zheng 2006, *JMR*
  43(1); the endowed-progress result is Nunes & Drèze 2006, *JCR* 32(4),
  cited from the literature). This supports a visible step position and
  "1 of 5 days". Progress monitoring promotes goal attainment (Harkin et
  al. 2016, *Psychological Bulletin* 142(2): d+ = 0.40, CI 0.32–0.48;
  larger when progress is recorded physically or made public). **The
  Zeigarnik memory effect does not replicate** (Ghibellini & Meier
  2025, *Humanities & Social Sciences Communications*,
  doi:10.1057/s41599-025-05000-w: interrupted-to-finished recall ratio
  0.99), but the **Ovsiankina resumption tendency does**. So "You
  stopped after 12. 20 to go." is justified and "almost done" teasers
  for memory are not.
- **Streaks specifically.**
  - *For:* Duolingo learners with a 7-day streak were 2.4 times more
    likely to come back the next day (Yu 2020) and 3.6 times more likely
    to finish their course (Mansur 2022). Both are correlational and
    from a company blog. Their experiments: decoupling the streak from
    the daily goal gave +3.3% day-14 retention and +1% DAU (Yu 2020).
    Allowing 2 Streak Freezes gave +0.38% DAU. The milestone animation
    gave +1.7% day-7 retention for new learners (Mansur 2022). Intact
    streaks shown in a behaviour log increased later engagement across 7
    studies (Silverman & Barasch 2023, *JCR* 49(6) 1095–1117,
    doi:10.1093/jcr/ucac029).
  - *Against:* the same paper finds engagement drops when a streak is
    broken, relative to intact ones. Barasch says reframing messages
    after a break "typically doesn't work" (CU Boulder news, 2023-04-20).
    Duolingo states that long streaks work through loss aversion (Mansur
    2022). That makes them a compliance device, and its own data shows a
    trade-off: fewer learners met their daily goal once one lesson
    extended the streak (Yu 2020), which is the token-session problem.
    After a goal violation, people tend to abandon the goal (the
    "what-the-hell" effect; Cochran & Tesser 1996; Soman & Cheema 2004,
    *JCR* 31(1); both cited from the literature). Gamification helps
    *cognitive* learning outcomes modestly (Sailer & Homner 2020,
    *Educational Psychology Review* 32(1): g = .49), but the motivational
    (g = .36) and behavioural (g = .25) effects were not stable under
    rigorous designs. Hamari, Koivisto & Sarsa (2014, HICSS) found
    mostly positive but context-dependent results (cited from the
    literature). Shortt et al. (2023, already in `RESEARCH.md`) is the
    reason for R10 in the first place.
  - *Slack works:* goals with an "emergency reserve" are preferred and
    increase persistence (Sharif & Shu 2017, *JMR*, 2017), and reserves
    help people persist after a sub-goal failure (Sharif & Shu 2021,
    *OBHDP* 163). Duolingo cites the latter for freezes.
- **Peak-end.** Remembered experience is weighted by its peak and its
  end (Redelmeier & Kahneman 1996, *Pain* 66(1); cited from the
  literature). That is why the finished state ends on accomplishment
  and a short next step ("Tomorrow: about 18 reviews, 4 minutes"), not
  on zeros or a disabled button.
- **Notifications.** Duolingo's Recovering Difference Softmax bandit
  (Yancey & Settles 2020, KDD, doi:10.1145/3394486.3403351) optimised
  millions of daily reminders: +0.5% DAU and +2% new-user retention.
  A "recovering" arm is a message template whose effect comes back
  after a rest, which means novelty matters. Stufe can't run a bandit
  (n = 1, no network). What transfers is honest, varied content with
  real numbers, computed locally. On Android 13+ notifications need the
  `POST_NOTIFICATIONS` runtime permission. After a denial, only system
  Settings can re-enable it (developer.android.com, "Notification
  runtime permission"). Stufe's reminder is already opt-in, inexact and
  local.
- **Memory science for *what* Today asks.** FSRS schedules each card to
  be reviewed when its predicted recall reaches the desired retention.
  After a break, overdue cards fall below it at different rates. Anki
  24.11's simulations favour reviewing a backlog **by descending
  retrievability** (release notes; simulations, not peer reviewed). The
  reasoning, as inference: cards still likely recalled are cheap to save
  and protect the most memory per minute, while cards already forgotten
  cost a relearn either way. Spread the backlog over days rather than
  one long sitting: spacing benefits retention (Cepeda et al. 2006,
  already in `RESEARCH.md`), and Anki's load balancer and Easy Days aim
  at the same smoothing. Pause new items while catching up (inference:
  new cards add to future load, and the brief already forbids "drowning
  in new cards").
- **A warm-up retrieval on Today itself?** Retrieval with feedback is
  the core effect (R1), but a one-tap multiple-choice warm-up would be
  recognition (R5), and a typed one needs a second grading path. I
  rejected it for now (see §8) and kept "the first tap starts retrieval".
- **Ethics.** Gray et al. (2018, CHI) group dark patterns into nagging,
  obstruction, sneaking, interface interference and forced action, and
  Mathur et al. (2019, CSCW) measured them at scale (cited from the
  literature). Calm technology (Amber Case) asks technology to use the
  periphery and inform without demanding attention (cited from the
  literature). The list in §7 applies these.

### D. Android surfaces

| Surface | Adds for retention | Costs | When |
|---|---|---|---|
| **App shortcut** (`quick_actions` 1.1.0, publisher flutter.dev; Android App Shortcuts, works from Android 7.1) | One-press "Just 5 minutes" from the launcher: lowers ability cost (Fogg) | One first-party dependency, a few KB, no permission, offline | **Now, if Yavor approves the dependency** |
| **Home-screen widget** (`home_widget` with native Kotlin or Glance; updates via WorkManager, 15 min minimum) | A peripheral cue: Duolingo reports widget users retain far better, but that is selection (company blog) | Native widget code, a WorkManager job, battery, HyperOS background limits, more tests | **Later**: after Today ships and only if the local measure shows missed days are the problem |
| **Reminder with real content** | Specific, honest content ("18 reviews, about 4 minutes"). Novelty and specificity are what the bandit paper exploited | Switch from one repeating alarm to one-shots, rescheduled at start and after each session | **Next**, as an open question for Yavor (see the decision) |
| **Notification action** ("Just 5 minutes" button on the reminder) | Starts practice from the notification | Action handling in `flutter_local_notifications` | Later, with the reminder change |
| **M3 Expressive hero surfaces** | One emphasised hero element is consistent with M3 Expressive (Google design, 2025; via supercharge.design) | Spring motion and shape morphing conflict with the 150–250 ms ease-out rule | Take "one hero" only; **never** springs |
| **Edge-to-edge, predictive back, 2.0× text, dark, TalkBack, rail** | Already required (brief §10) | Part of the build | **Now** |

### E. Measuring success without analytics

**Nothing new needs to be logged.** The `sessions` table already holds
the start, end (null when abandoned), kind, items done and first-try
correct count, and it's in every backup. If the new actions are new
`SessionKind` values (`catchup`, `weak`), the session kind records which
action was chosen. Compare the **4 weeks before** the release with
**weeks 3–6 after** (skipping the first 2 weeks for novelty) on:
days studied per week, sessions started per studied day, the share of
sessions abandoned, the median start hour and its spread (habit
stability), and, as a guard against shallow use, **true retention and
first-try accuracy must not fall**. Caveats: n = 1, no control, seasons
(exam weeks), and the learner knows the hypothesis. Treat the result as
a sanity check, not proof. The comparison is a host-side script
(`tool/today_compare.py`) reading an exported backup, so the app gains no
code. App opens without a session aren't recorded. I accept that: they
would need a new table and a migration, and opens are not what we want
to optimise.

---

## 4. R10: the honest analysis

**The tension.** Streaks reliably raise *engagement* (Duolingo's A/B
tests; Silverman & Barasch). They raise it partly through loss aversion,
they punish the miss that habit research says doesn't matter (Lally),
they make people drop off after a break (Silverman & Barasch), and they
reward showing up rather than learning (Shortt; Duolingo's own fewer
daily goals reached). There is no evidence that streaks improve *learning
outcomes*, and the gamification meta-analysis shows behavioural effects
are unstable under rigorous designs (Sailer & Homner).

**Third options, and what the evidence says about each:**

| Option | Keeps | Avoids | Evidence |
|---|---|---|---|
| Weekly rhythm against a learner-chosen number of days, restarting Monday | Progress monitoring and a goal gradient within the week | A single miss isn't a failure; built-in slack; fresh start weekly | Harkin 2016; Sharif & Shu 2017/2021; Dai 2014; Lally 2010; Lingvist's 4 days a week; Busuu's chosen days; Apple's per-day goals |
| A count of days studied that only grows ("Page 41") | Evidence of accumulated effort as competence | Nothing to lose, so no loss aversion | Clozemaster's "Days played"; endowed progress (Nunes & Drèze) |
| Count only real practice (a finished session or ≥ 10 answers) | Ties consistency to learning | Token sessions; rewarding opening the app | Yu 2020 (the token-session trade-off); R10 rationale |
| Freezes and repair | Forgiveness | (Freezes still keep a loss frame, and repair is a dark pattern when paid) | Mansur 2022; deceptive.design |
| Vacation / pause | Forgiveness | Breaks FSRS's honesty: memory doesn't pause | Inference |
| Show recall kept ("about 8 in 10 still there") after a break | Consistency as memory kept, not as a debt | Guilt after a break | FSRS model (computed from the learner's own cards) |

**Recommendation:** no consecutive-day streak, no flame, no freeze. Amend
R10 to allow (a) the weekly rhythm against chosen days and (b) the
growing page count. Both count real practice only. Without the
amendment, the design still works: the week strip shows days studied
with no target, which current R10 already allows. The exact proposed
wording is in `TODAY_DECISION.md` under "Consistency and motivation". It
is a proposal and not yet accepted.

---

## 5. Concept directions

All four are drawn in `docs/today_concepts.html`.

| Concept | Hierarchy | Primary action logic | For retention | Risks | R1–R11 |
|---|---|---|---|---|---|
| **A · One thing** | Sentence, button, a link to more | Always the plan | Shortest time to the first answer | Empty on day 200; no competence or progress signal | Fine |
| **B · The notebook page** | Page and date in German; a to-do list for today; sentence of the day | The plan, crossed off as done | Closure; identity; German on the most-seen screen | Sentence of the day can't be verified as "known words only" (`sentences.json` has `verbId` and `person`, not a word list); more choice above the fold | Sentence rule unenforceable |
| **C · The staircase** | Course step big; plan below | The plan | Goal gradient; links to guides; handles Lesson 2 | New material dominates even on review days; static once the course is introduced | Fine |
| **D · Readiness** | Mean predicted recall big; words at risk this week | The plan | Consistency as memory kept | Sits near the desired retention by design, so it rarely moves; a falling number invites anxiety | Fine |

**Recommended: "the page and the step"**, a hybrid. B's notebook frame
(page count, date and greeting that turn German as the learner learns
those words, a plan crossed off when done) + A's single dominant action
+ C's step as one compact line + D's recall figure only in the
back-after-a-break state, where it is reassuring and accurate. The
sentence of the day is dropped until content can support it.

---

## 6. Measurement plan

See §3.E. In short: no new logging; new session kinds record which
action was chosen; a host-side script compares 4 weeks before with weeks
3–6 after; retention and first-try accuracy are guard metrics.

## 7. Patterns Stufe must not use

| Pattern | Why |
|---|---|
| Consecutive-day streak counter, flame | Loss-framed; punishes a miss that habit research says doesn't matter; engagement drops after a break (Silverman & Barasch 2023; Lally 2010) |
| Streak freeze, repair, especially paid | Keeps the loss frame; paid repair is listed as a deceptive pattern (deceptive.design) |
| XP, gems, leagues, hearts | R10; engagement-contingent rewards (Deci et al. 1999) |
| Countdown to midnight, "at risk" badges, a mascot growing desperate | False urgency; nagging (Gray et al. 2018) |
| Guilt or shame copy ("You missed…", "Don't break…", sad faces) | Nagging; what-the-hell abandonment after a violation |
| Rewards for opening the app | Measures showing up, not learning (Shortt 2023) |
| Ever-growing backlog numbers without a plan | A bill, not a plan; Today's own A2 |
| Celebration animations over 250 ms, confetti | Brief §2 anti-patterns |
| Pushing more new items when the cap is reached | "Drowning in new cards" anti-pattern |
| Multiple-choice warm-ups or "quick quizzes" on Today | Recognition-only busywork (R5) |
| Repeated permission prompts or reminder nags | Nagging; Android grants one prompt and then needs Settings |
| Vanity or rounded-up numbers ("~0 min", flattering percentages) | Honest numbers rule |
| Feeds of content to browse | Discovery is not the job; Library exists for lookup |

## 8. Rejected ideas

| Idea | Why not |
|---|---|
| Sentence of the day from known words only | Content can't guarantee it: sentences don't list their words. Revisit if content gets a `words` field (a content-guide change). |
| Answering the first question on Today | A second grading path and its own FSRS writes; a keyboard on the landing screen. Retrieval starts on the first tap anyway. Follow-up. |
| Vacation mode | Memory doesn't pause; it would make FSRS dishonest. The re-entry plan covers the need. |
| Readiness number as the hero | Barely moves in steady use; anxiety when it falls. Kept for the break state only. |
| Big course staircase as the hero | Wrong emphasis on most days; static once the course is introduced. Kept as one line. |
| Onboarding questionnaire (goals, level, time) | Extra friction before the first answer. The reminder time is offered once, later. |
| A home-screen widget now | Cost and battery for an effect that is mostly selection in the public data. Later, if the measure shows missed days are the problem. |
| Rest days as a separate setting | The chosen number of days a week already gives slack without a calendar to manage. |
| Day boundary at 04:00 (Anki style) | Would disagree with Progress and the existing calendar, which use local midnight. Keep midnight. |

## 9. Sources (read 2026-10-06 unless noted)

Peer-reviewed or conference papers:

- Silverman, J. & Barasch, A. (2023). On or off track: How (broken) streaks affect consumer decisions. *JCR* 49(6), 1095–1117. https://doi.org/10.1093/jcr/ucac029 (abstract page; full text paywalled)
- Lally, P., van Jaarsveld, C., Potts, H. & Wardle, J. (2010). How are habits formed. *EJSP* 40(6). https://doi.org/10.1002/ejsp.674 ; summary: https://www.thebehavioralscientist.com/articles/how-long-to-form-a-habit
- Yancey, K. & Settles, B. (2020). A sleeping, recovering bandit algorithm for optimizing recurring notifications. KDD '20. https://doi.org/10.1145/3394486.3403351 ; abstract: https://www.kdd.org/kdd2020/accepted-papers/view/a-sleeping-recovering-bandit-algorithm-for-optimizing-recurring-notificatio.html
- Gollwitzer, P. & Sheeran, P. (2006). Implementation intentions and goal achievement: a meta-analysis. *Advances in Experimental Social Psychology* 38. https://www.sciencedirect.com/science/chapter/bookseries/pii/S0065260106380021
- Deci, E., Koestner, R. & Ryan, R. (1999). A meta-analytic review of experiments examining the effects of extrinsic rewards on intrinsic motivation. *Psychological Bulletin* 125(6). https://psycnet.apa.org/record/1999-01567-001
- Harkin, B. et al. (2016). Does monitoring goal progress promote goal attainment? *Psychological Bulletin* 142(2). https://pubmed.ncbi.nlm.nih.gov/26479070/ ; https://eprints.whiterose.ac.uk/id/eprint/87431/
- Ghibellini, R. & Meier, B. (2025). Interruption, recall and resumption: a meta-analysis of the Zeigarnik and Ovsiankina effects. *Humanities and Social Sciences Communications*. https://www.nature.com/articles/s41599-025-05000-w
- Scheibehenne, B., Greifeneder, R. & Todd, P. (2010). Can there ever be too many options? *JCR* 37(3). https://ideas.repec.org/a/oup/jconrs/v37y2010i3p409-425.html
- Sailer, M. & Homner, L. (2020). The gamification of learning: a meta-analysis. *Educational Psychology Review* 32(1). https://doi.org/10.1007/s10648-019-09498-w
- Dai, H., Milkman, K. & Riis, J. (2014). The fresh start effect. *Management Science* 60(10). https://faculty.wharton.upenn.edu/wp-content/uploads/2014/06/Dai_Fresh_Start_2014_Mgmt_Sci.pdf
- Mazza, S. et al. (2016). Relearn faster and retain longer. *Psychological Science* 27(10). https://www.psychologicalscience.org/news/releases/sleep-makes-relearning-faster-and-longer-lasting.html
- Kivetz, R., Urminsky, O. & Zheng, Y. (2006). The goal-gradient hypothesis resurrected. *JMR* 43(1). https://business.columbia.edu/sites/default/files-efs/pubfiles/1200/goalgradient.pdf
- Sharif, M. & Shu, S. (2021). Nudging persistence after failure through emergency reserves. *OBHDP* 163. https://www.sciencedirect.com/science/article/abs/pii/S0749597818304187
- Sharif, M. & Shu, S. (2017). The benefits of emergency reserves: greater preference and persistence for goals that have slack with a cost. *JMR*. https://journals.sagepub.com/doi/10.1509/jmr.15.0231
- Gray, C., Kou, Y., Battles, B., Hoggatt, J. & Toombs, A. (2018). The dark (patterns) side of UX design. CHI '18. https://www.deceptive.design/articles/the-dark-patterns-side-of-ux-design
- Shortt et al. (2023), Cepeda et al. (2006): see `docs/RESEARCH.md`.

Cited from the literature, link not opened in this session: Wood & Neal
(2007), *Psychological Review* 114(4); Fogg (2009), Persuasive '09; Ryan &
Deci (2000), *American Psychologist* 55(1); Bandura (1977), *Psychological
Review* 84(2); Nunes & Drèze (2006), *JCR* 32(4); Cochran & Tesser (1996)
in *Striving and Feeling*; Soman & Cheema (2004), *JCR* 31(1); Redelmeier &
Kahneman (1996), *Pain* 66(1); Hamari, Koivisto & Sarsa (2014), HICSS;
Mathur et al. (2019), CSCW; Case, *Calm Technology* (2015).

Company blogs, help centres and product pages:

- Duolingo: Yu, "Improving the streak" (2020-11-19) https://blog.duolingo.com/improving-the-streak/ ; Mansur, "The habit-building research behind your Duolingo streak" (2022-01-31) https://blog.duolingo.com/how-duolingo-streak-builds-habit/ ; Mansur & Shuttleworth, widget (2023-08-29) https://blog.duolingo.com/widget-feature
- Streak revival event: https://androidauthority.com/duolingo-revive-broken-streak-event-3673004/ ; paid repair as a deceptive pattern: https://www.deceptive.design/articles/when-a-user-uses-duolingo-on-a-series-of-consecutive-days-this-is-called-a-streak-if-users-miss-a-day-they-can-pay-to-repair-it
- CU Boulder news on Silverman & Barasch (2023-04-20): https://www.colorado.edu/business/news/2023/04/20/research-streaks-marketing-tech-barasch
- Babbel: https://support.babbel.com/hc/en-gb/articles/25075048448274--New-app-interface ; https://support.babbel.com/hc/en-gb/articles/36299516418962-Babbel-widget
- Busuu: https://blog.busuu.com/new-feature-study-plan-achieve-language-learning-goals/ ; https://help.busuu.com/hc/en-us/articles/16097312171153
- Memrise: https://www.memrise.com/blog/team-update-full-walkthrough
- Anki 24.11: https://newreleases.io/project/github/ankitects/anki/release/24.11 ; AnkiDroid 2.20: https://forums.ankiweb.net/t/ankidroid-2-20-changelog/52782
- WaniKani: https://knowledge.wanikani.com/getting-started/review-forecast ; https://community.wanikani.com/t/real-lessonreview-counts-dont-account-for-vacation-mode/33960
- Bunpro: https://bunpro.jp/support/account/General-Overview ; https://community.bunpro.jp/t/dashboard-2-0-beta/66702?page=7
- Lingvist: https://lingvist.com/blog/fewer-cards-per-day-faster-learning/ ; https://lingvist.com/blog/lingvist-s-improved-milestones-mean-more-motivation/
- Clozemaster: https://forum.clozemaster.com/t/adjusting-daily-goal-resets-your-streak/16604 ; https://storylearning.com/clozemaster-review
- Drops (secondary): https://www.whistleout.com/CellPhones/Guides/drops-the-language-learning-app
- Speak: https://help.speak.com/en/articles/11645358-streak-101-how-streaks-work-how-to-keep-them ; https://www.speak.com/blog/winter-2025
- Pimsleur: https://apps.apple.com/us/app/pimsleur-language-learning-app/id1405735469
- Headspace: https://help.headspace.com/hc/en-us/articles/51443842967195-Refreshed-Today-Tab-Experience-June-2026
- Calm: https://support.calm.com/hc/en-us/articles/115005140414-Daily-Calm ; https://support.calm.com/hc/en-us/articles/115002473827-How-to-View-Your-Meditation-Stats-History-and-Streak-in-Calm
- Apple watchOS 11: https://support.apple.com/en-au/121163 ; https://macrumors.com/2024/09/16/apple-releases-watchos-11
- Oura: https://support.ouraring.com/hc/en-us/articles/360057791533 ; https://ouraring.com/blog/readiness-score/
- Things 3: https://9to5mac.com/2017/05/18/things-3-mac-iphone-ipad-watch/
- Finch (reviews): https://habitbox.app/blog/finch-app-review ; https://metafilter.com/207203/Habit-forming-for-good-with-Finch
- Atoms: https://fortune.com/well/2024/02/14/atomic-habits-james-clear-app-goals-atoms ; https://apps.apple.com/in/app/id6474421906
- Brilliant: https://brilliant.org/help/using-brilliant/what-is-a-streak
- Android: https://developer.android.com/guide/topics/ui/notifiers/notification-permission ; `quick_actions` https://pub.dev/packages/quick_actions ; `home_widget` Android setup https://docs.page/ABausG/home_widget/setup/android
- M3 Expressive (secondary): https://supercharge.design/blog/material-3-expressive
