# Today screen: decision (implementation contract)

Status: **approved by Yavor on 2026-10-06** (answers under `Open questions
for Yavor`). Written 2026-10-06 against commit `e3cd2c2`. The evidence is in
`docs/TODAY_RESEARCH.md` and the visual target is the "Recommended" part
of `docs/today_concepts.html`. Where this file says "R10 variant", build
**Variant K** (keep R10) unless Yavor has accepted **Variant W** (weekly
rhythm).

> **Amended 2026-12-01** (Yavor, `docs/DECISIONS.md` → "Streak and XP"):
> R10 now allows a consecutive-day streak (one forgiven rest day a week,
> never two in a row, neutral calendar icon) and XP for first attempts.
> The bans below on streaks and XP are superseded by that amendment; the
> bans on flames, freezes, repairs, gems, leagues, hearts, countdowns,
> "at risk" labels and guilt copy still hold.

> **Note 2026-12-07** (Yavor, `docs/VISION.md` §4–5): Today and Learn
> are to become one home screen, a path of steps with a climber on a
> ladder; due reviews appear as the climber's speech bubble. That screen
> is not designed yet. Until it is, this contract describes the Today
> page that ships.

## Summary

Today becomes a dated page in a notebook. Its header is the page number
(the days studied, which only grows), the date and a greeting. Each of
these switches to German once the learner has been introduced to those
words. Below it, **one sentence** says what today holds, **one button**
starts it, and a short ruled plan lists the parts, which are crossed off
when done. A secondary "Just 5 minutes" is always available while
anything is due. Further down: this week (Monday to Sunday), the
learner's step in the course with a 19-step staircase of mastery, and
the words that keep slipping, with an action that practises them. When
everything is done, the page says so, shows what was done and when the
next reviews come, and offers extras that are still practice. After a
break or when overloaded, a paced catch-up plan replaces the backlog
total: a daily budget sized to the learner's own habit, highest
retrievability first, with new material paused until caught up.

## Principles

1. **One next action, sized in minutes.** Default effects and lower
   effort beat persuasion. Choice overload itself is unreliable
   (Scheibehenne et al. 2010), so the reason is friction, not paralysis
   (Fogg 2009; Gollwitzer & Sheeran 2006).
2. **Honest numbers only.** Minutes come from the learner's real
   wall-clock pace, and backlog plans state what today covers and what
   waits (audit A1, A2).
3. **Show competence, not attendance.** Course step, mastery and
   right-first-time come before consistency (Deci, Koestner & Ryan 1999;
   Bandura 1977; Harkin et al. 2016).
4. **Consistency with slack, never loss.** The week restarts on Monday,
   a missed day is blank paper, and nothing can be lost (Lally et al.
   2010; Sharif & Shu 2017/2021; Silverman & Barasch 2023; Dai et al.
   2014).
5. **Close the day.** The finished state ends on what was done and when
   to come back (Redelmeier & Kahneman 1996; Ovsiankina resumption,
   Ghibellini & Meier 2025).
6. **A break is met with a plan, not a bill.** Budgeted catch-up,
   highest retrievability first, new material paused (Anki 24.11
   simulations; spacing, Cepeda et al. 2006).
7. **Everything optional is still retrieval.** Extras practise the
   slipping words or open the next guide, never multiple-choice
   busywork (R1, R5).
8. **The page teaches a little German, only from what's known.** Date
   and greeting words appear in German only after their items are
   introduced (R1 spirit; content stays data).

## Information hierarchy

Ranked. On a **360 × 800 dp** phone at 1.0× text, items 1–6 are above
the fold (verified in the mockup: the week strip ends at about 560 dp of
the 688 dp between the status bar and the navigation bar).

1. **Page header**: the app bar reads "Today" with the settings gear,
   like every other tab (changed 2026-10-07: a lone "Page 41" in the
   title's place read as a stray label). Under it the date (Fraunces,
   about 23 sp) with a speaker button when it's German, then one muted
   line: "Page 41 · " and the greeting (at large text, "Page 41" alone).
2. **Hero sentence** (Fraunces 600, 30 sp): what today holds.
3. **Minutes line** (body, muted): "About 6 minutes." plus at most one
   short qualifier.
4. **The plan**: 1–3 ruled lines (reviews; new + topic; or the catch-up
   line). Crossed off in the finished state.
5. **Primary button** (filled, full width, ≥ 56 dp) and **"Just 5
   minutes"** (text button, 48 dp) under it.
6. **This week**: a seven-day strip, Monday to Sunday.
7. **Course step**: "Unit 1 · Step 7 of 19", "38% secure", the 19-step
   staircase, the topic name with "Guide ›" or "Open ›".
8. **Words that keep slipping** (if any): up to 5 chips plus "Practise
   these N".
9. **TTS-missing banner** (if shown): compact, below item 8 on phones,
   at the bottom of the right column when wide.

## States

The view never infers its state from numbers. Each row is a sealed
state (or a sealed variant of the hero inside `TodayReady`). "Plan
lines" lists the ruled lines in order. Copy is final (see `Copy` for the
strings and their plurals).

| State | When (from `Next-action logic`) | Hero / sub | Plan lines | Primary | Secondary |
|---|---|---|---|---|---|
| **Loading** | Before the first emit | Nothing for 120 ms, then three rule lines of skeleton (no spinner) | none | none | none |
| **Failed** | Any read returns `Err` | "Today's page couldn't be loaded." / the failure message (muted, small) | none | **Try again** (reloads) | none |
| **First run** | `introducedTotal == 0 && answersEver == 0` | "Your first page." / "Start with the first step, {topic}: {n} new {noun}. About {m} minutes." + explainer paragraph | none | **Begin** → `general` | none |
| **Plan: reviews + new** | due > 0, new > 0, not catch-up | "{r} reviews and {n} new." / "About {m} minutes." | "{r} reviews"; "{n} new · {topic}" | **Start** → `general` | Just 5 minutes → `quick` |
| **Plan: reviews only, cap reached** | due > 0, new == 0, `anyNewLeft` | "{r} reviews today." / "About {m} minutes. You've had today's {cap} new." | "{r} reviews" | **Start** | Just 5 minutes |
| **Plan: reviews only, course introduced** | due > 0, new == 0, `!anyNewLeft` | "{r} reviews today." / "About {m} minutes. Everything in the course is introduced." | "{r} reviews" | **Start** | Just 5 minutes |
| **Plan: new only** | due == 0, new > 0 | "{n} new today." / "From {topic}. Nothing to review yet. About {m} minutes." | "{n} new · {topic}" | **Start** | none |
| **Continue** | `answersToday > 0` and anything still planned (any of the three Plan rows) | "You've done {a} today. {left} to go." / "About {m} minutes." | The same lines as the matching Plan row; a line whose part is finished today is crossed off | **Continue** | Just 5 minutes (if due > 0) |
| **Catch-up after a break** | catch-up mode and `gapDays ≥ 3` | "Welcome back." / recall line (see Copy) | "{take} of the {due} waiting reviews" + note: "Starting with the ones you're most likely to still know. About {m} minutes." + pace line | **Start catching up** → `catchup&limit={take}` | Just 5 minutes → `catchup&limit={quick}` |
| **Overloaded** | catch-up mode and `gapDays < 3` | "{take} of {due} reviews today." / "That's more than one sitting should hold, so today takes the ones you're most likely to still know. About {m} minutes." + pace line | "{take} reviews" | **Start** → `catchup&limit={take}` | Just 5 minutes → `catchup&limit={quick}` |
| **Welcome back, small** | not catch-up, `gapDays ≥ 3` | As the matching Plan row; the greeting line becomes "Welcome back." | As Plan | As Plan | As Plan |
| **Finished** | due == 0 and new == 0 and `answersToday > 0` | "Today's page is done." / "{a} answers, {c} right the first time. {min} minutes." + tomorrow line | Today's plan lines, all crossed off (the lines from the morning's plan, reconstructed: "{reviewsDoneToday} reviews", "{newToday} new · {topic}") | none (the extras are the actions) | Extras list (below) |
| **Nothing due, not studied** | due == 0, new == 0, `answersToday == 0` (cap 0 or course done) | "Nothing is due today." / tomorrow line | none | none | Extras list |

**Extras list** (Finished and Nothing due), in this order, each a 48 dp
ruled row with "›", under the heading "If you want more", omitted when
empty. If the list is empty, show "That's all for today." in its place.

1. "Practise {n} slipping words" → `weak` session of the leeches
   (only if ≥ 1 leech).
2. "Read the guide: {topic}" → the topic page, guide first (only if the
   topic of the next new item has an unopened guide).
3. "Practise the step: {topic}" → `topic` session of the current step
   (only if its mastery < 100% and new is 0 because of the cap).

**Overlays that combine with any Ready state:**

- **Late** (local 22:00–04:59): greeting "It's late." (always English),
  and below the secondary action the note "Five minutes now and the rest
  tomorrow works well. Sleep between sessions helps you keep what you
  practise." Not shown in Finished.
- **TTS missing**: the existing banner (same strings and behaviour),
  moved below the slipping words. The date shows without the speaker
  button.
- **Reminder offer** (once ever): in the first Finished state after
  install or update, if `reminderEnabled == false` and
  `reminderOfferShown == false`: "Want a reminder at {time} each day?"
  with **Set reminder** and **No thanks**. Either answer sets
  `reminderOfferShown = true`. Set reminder turns the reminder on at the
  current `reminderMinutes` through the existing settings flow (which
  asks for the notification permission).
- **Week strip**: hidden on First run until the first studied day.

## Next-action logic

A pure Dart function in `lib/features/today/domain/` (no Flutter
imports). Suggested names: `TodayInputs`, `TodayPlan`, `planToday`.

```text
input TodayInputs:
  nowLocal                      // from Clock, local time
  settings: newItemsPerDay, maxReviewsPerSession, weeklyTarget?  // weeklyTarget only in Variant W
  dueCount                      // unsuspended, in curriculum, due <= now
  newPlannedToday               // selectNewItems(count: max(0, newItemsPerDay - introducedToday)).length
  newCap = newItemsPerDay
  anyNewLeft                    // selectNewItems(count: 1).isNotEmpty
  nextNewTopic                  // topic of the first item selectNewItems would pick, or null
  introducedTotal, answersEver
  answersToday, firstTryCorrectToday, minutesToday, reviewsDoneToday, newToday
  lastStudiedDay                // local date, or null
  pace: secondsPerAnswer, wrongShare        // see Re-entry and estimate below
  usualDailyAnswers             // median answers on studied days in the last 30 days, or null
  dueSoonPerDay f               // cards due in (now, now + 7 days] / 7
  leeches (up to 5), meanRecall (only computed in catch-up)
  tomorrowDue                   // cards due before the end of tomorrow (local), not due now

output TodayPlan:
  kind: firstRun | plan | continuing | catchUp | overloaded | finished | nothingDue
  reviews r, newCount n, take, budget B, minutes m, quickLimit q, daysToCatchUp?
  primary: Action? (route + label), secondary: Action?, extras: [Action]
  welcomeBack: bool, late: bool, reason (string for debugging and tests)

algorithm:
  gapDays = lastStudiedDay == null ? 0
          : whole local days strictly between lastStudiedDay and today
            // studied today or yesterday => 0; last studied on Friday, now Monday => 2
  B = budget(usualDailyAnswers, wrongShare, maxReviewsPerSession)   // see Re-entry
  catchUpMode = dueCount > 2 * B
  late = hour(nowLocal) >= 22 || hour(nowLocal) < 5

  if introducedTotal == 0 and answersEver == 0:
      return firstRun(n = newPlannedToday, primary = general)
  if catchUpMode:
      take = min(B, dueCount); n = 0
      kind = gapDays >= 3 ? catchUp : overloaded
      primary = catchup(limit = take); secondary = catchup(limit = q)
  else:
      r = min(dueCount, maxReviewsPerSession); n = newPlannedToday
      if r == 0 and n == 0:
          kind = answersToday > 0 ? finished : nothingDue
          primary = null; extras = extrasList()
      else:
          kind = answersToday > 0 ? continuing : plan
          primary = general; secondary = (r > 0) ? quick(limit = q) : null
      welcomeBack = gapDays >= 3 and kind in {plan, continuing}
  m = minutes(r or take, n, pace)       // see Re-entry and estimate
  return plan

tie-breaks:
  - first run wins over everything (a fresh install has nothing due).
  - catch-up wins over continuing: after a break, even a second visit that day keeps the budget
    (take = min(B - answersTodayInCatchup, dueCount); if that is <= 0 the state is
    "finished" for today, with the tomorrow line saying how many are waiting).
  - finished needs answersToday > 0; otherwise nothingDue (no "done" for a day without practice).
  - "Just 5 minutes" is hidden when it would not differ from the primary (r <= q).
  - Leeches only count when unsuspended and their item is in the curriculum (as today).
```

`answersTodayInCatchup` is the count of today's answers in sessions of
kind `catchup`. It needs no new query beyond `todayTotals` grouped by
kind (see `Data and storage`).

## Consistency and motivation

**Exists in both variants:**

- **Page count**: "Page {N}", where N = the number of studied days
  before today + 1. It never decreases. A studied day is a local day
  with ≥ 10 answers, or with ≥ 1 finished session (`endedAt` set,
  `itemsDone ≥ 1`) of any kind except `soundlab`. Opening the app never
  counts.
- **This week strip**: Monday to Sunday of the current local week.
  Studied days show a filled ink disc with a check. Today shows an
  outlined ring until it is studied. Past unstudied days show a short
  blank dash (paper). Future days show a faint dot. Colour is never the
  only signal: the shape differs, and Semantics reads the list of
  studied days.
- **Recall kept** (catch-up state only): mean FSRS retrievability over
  unsuspended Review-state cards in the curriculum, shown in tens.
- Honest session stats in the Finished state.

**Does not exist, in either variant** (streak counters and XP superseded
2026-12-01, see the note at the top): consecutive-day streak counters,
flames, freezes, repairs, XP, gems, leagues, hearts, countdowns,
"at risk" labels, sad mascots, celebratory animations over 250 ms,
guilt copy, and rewards for opening the app.

**Variant K (R10 unchanged).** The week header reads "This week" plus
"· {d} days" when d ≥ 1 ("· 1 day"). No target, no goal-met message.
`weeklyTarget` doesn't exist.

**Variant W (only if Yavor accepts the new R10).** Adds the setting
`weeklyTarget` (3–7, default 5) in Settings → Study ("Days a week").
The header reads "This week · {d} of {t} days", and when d ≥ t: "This
week · {d} days. Goal reached." No message of any kind when the target
is missed. The week resets on Monday.

**Proposed R10 wording (a proposal for Yavor; not accepted until Yavor
says so):**

> | R10 | **Gamified apps mostly measure recognition, and streaks reward
> showing up over learning.** Streaks, XP and leagues increase use but
> encourage shallow speed-running; engagement falls when a streak
> breaks; engagement-contingent rewards undermine intrinsic motivation.
> Monitoring progress toward a chosen goal helps, and goals with built-in
> slack keep people going after a miss. One missed day doesn't harm
> habit formation. | Shortt et al. 2023, *CALL*; Bjork & Bjork 2011;
> Silverman & Barasch 2023, *JCR* 49(6); Deci, Koestner & Ryan 1999,
> *Psych. Bull.* 125(6); Harkin et al. 2016, *Psych. Bull.* 142(2);
> Sharif & Shu 2017, *JMR*, and 2021, *OBHDP* 163; Lally et al. 2010,
> *EJSP* 40(6) | **No XP, leagues, lives/hearts, gems,
> timers-as-pressure, consecutive-day streak counters, flames, streak
> freezes or repairs, or guilt wording anywhere, notifications
> included.** Allowed: (a) a weekly rhythm, the days studied this week
> against a number of days the learner chooses (3–7), restarting every
> Monday, never carried over and never shown as lost or broken; (b) a
> count of days studied that only grows; (c) honest stats. A day counts
> only for real practice (a finished session or at least 10 answers),
> never for opening the app. Nothing is taken away for a missed day.
> Friction that aids learning (typing, recall) is kept on purpose. |

*(This is R10 as approved on 2026-10-06. Its bans on streak counters and
XP were superseded on 2026-12-01; see the note at the top and BRIEF R10.)*

## Re-entry after a break

All numbers are computed in the pure domain function. Test each
boundary.

- **Daily budget B** = `clamp(round(U / (1 + w)), 20, min(80,
  maxReviewsPerSession))`, where U = the median answers over the last 30
  **studied** days before today (needs ≥ 3 studied days, else B = 40;
  studied days rather than calendar days, so a long break doesn't erase
  the learner's usual day; changed during implementation) and
  w = `wrongShare` (below). This is how many reviews the learner
  normally gets through in a day, minus re-asks.
- **Catch-up mode** when `dueCount > 2 × B`. Leave it as soon as a load
  sees `dueCount ≤ 2 × B`.
- **Order**: due cards sorted by FSRS retrievability **descending**
  (`Scheduler.getCardRetrievability` from `fsrs` 2.0.1, at `now`). Ties
  go to the earlier `due`, then the card id. Take the first `take`. This
  is a new session kind, `catchup`, built in the session builder (not in
  the UI). Interleaving rules stay as in `general`.
- **New material** is paused while in catch-up mode (`n = 0`).
  `selectNewItems` is not called for the session.
- **Days to catch up** = `max(1, ceil((dueCount − 2B) / (B − f)))` when
  `B > f`, where f = cards due in (now, now + 7 days] / 7. Show the pace
  line only when the result is 2–30. Otherwise show "This will take a
  while at your usual pace." when `B ≤ f`, and nothing when it's 1.
- **Quick limit q** in catch-up = `min(take, quickLimit)` (below), same
  order.
- **Gap**: `gapDays` as defined in the logic. "Welcome back" needs
  `gapDays ≥ 3`.
- **Recall line**: N = `round(meanRecall × 10)`, clamped to 1–10.
  N ≥ 5: "Most of it is still there: you'd likely recall about {N} in 10
  of your words." N < 5: "About {N} in 10 of your words are still within
  reach. The rest come back faster the second time." (relearning
  savings; Mazza et al. 2016). Omit the line if there are fewer than 20
  Review-state cards.

Worked examples, for the table-driven tests (U = 50, w = 0.15 → B = 43;
f = 20):

| Away | due | Mode | take | Pace line |
|---|---|---|---|---|
| 0 days | 30 | plan | — | — |
| 1 day | 60 | plan (60 ≤ 86) | — | — |
| 3 days | 95 | catch-up, welcome | 43 | ceil(9/23) = 1 → no line |
| 10 days | 274 | catch-up, welcome | 43 | ceil(188/23) = 9 → "about 9 days" |
| 30 days | 610 | catch-up, welcome | 43 | ceil(524/23) = 23 → "about 23 days" |
| 2 days | 1,000 (imported) | overloaded | 43 | ceil(914/23) = 40 > 30 → no pace line |

Above 30 days the estimate is too unsure to print, so the line is
omitted. "This will take a while…" is only for `B ≤ f`.

**Minute estimate** (all states):

- `secondsPerAnswer` = the median, over the last 10 finished sessions in
  30 days with `itemsDone ≥ 5` and kind ≠ `soundlab`, of `(endedAt −
  startedAt) / itemsDone`, clamped to [3, 60] s. This is wall-clock time
  per answer, so feedback, Continue and intro cards are inside it.
  Fallback with fewer than 3 such sessions: `medianResponseMs / 1000 +
  5`; with no attempts at all, 12 s.
- `wrongShare` = the share of first attempts in the last 30 days that
  were wrong (not overridden), clamped to [0, 0.5]. Fallback 0.15.
- `expectedAnswers = (r + k × n) × (1 + wrongShare)`, where k = the
  number of graded retrievals the session builder schedules for one new
  item in its first session. **The implementer verifies k in
  `session_builder.dart`.** The current cubit assumes 2.
- `m = max(1, round(expectedAnswers × secondsPerAnswer / 60))`.
- `quickLimit` = `max(5, floor(300 / (secondsPerAnswer × (1 +
  wrongShare))))`.
- **Tolerance:** within ±25% of a simulated session's wall time for a
  seeded learner with a known pace (acceptance check 6).

## Teaching on the surface

- **Date.** German "{Weekday}, {d}. {Month}" (e.g. "Dienstag, 6.
  Oktober") when **both** the weekday's item and the month's item are
  introduced. Otherwise English, `DateFormat('EEEE, d MMMM', 'en')`
  ("Tuesday, 6 October"). Never mix the two languages.
- **Greeting.** German when every item in its `requires` list is
  introduced; English otherwise. 22:00–04:59 is always the English
  "It's late." At text scale ≥ 1.6 the greeting is not shown.
- **Where it comes from.** A new optional block in `course.json`. No
  German is hard-coded in Dart:

```json
"todaySurface": {
  "weekdays": ["noun-montag", "noun-dienstag", "noun-mittwoch", "noun-donnerstag",
               "noun-freitag", "noun-samstag", "noun-sonntag"],
  "months": ["noun-januar", "noun-februar", "noun-maerz", "noun-april", "noun-mai",
             "noun-juni", "noun-juli", "noun-august", "noun-september", "noun-oktober",
             "noun-november", "noun-dezember"],
  "greetings": [
    { "from": "05:00", "to": "11:00", "de": "Guten Morgen!", "requires": ["phrase-guten-morgen"] },
    { "from": "11:00", "to": "17:00", "de": "Guten Tag!", "requires": ["phrase-guten-tag-herr-weber"] },
    { "from": "17:00", "to": "22:00", "de": "Guten Abend!", "requires": ["noun-abend", "phrase-guten-tag-herr-weber"] }
  ]
}
```

  The weekday and month words are the items' `lemma` fields (all 19 ids
  verified to exist on 2026-10-06; most are in topic `calendar`, step 9;
  `noun-montag`, `noun-mai` and `noun-juli` also appear in
  `sound_words`). The greetings unlock with `du_sie` (step 13) and
  `calendar`. The English greetings ("Good morning.", "Hello.", "Good
  evening.", "It's late.") are UI strings. The content integrity test
  checks that every id exists and that there are 7 weekdays and 12
  months. Document the block in `CONTENT_GUIDE.md`. A course without it
  shows English only.
- **Audio.** When the date or greeting is German, a 48 dp speaker button
  (tooltip and label "Hear it in German") speaks "{date}. {greeting}"
  through `SpeechAvailabilityCubit.speak(...)`. The German `Text` widgets
  set `locale: Locale('de')`. With no German voice, the button is hidden
  and the text still shows.
- **Not on the surface:** a sentence of the day, and answering a
  question on Today (rejected in the research, §8).

## Copy

All strings go in `lib/core/l10n/strings.dart`. `{x}` is a parameter. A
plural is written `one / other`. Numbers use plain digits.

| Key (suggested) | English |
|---|---|
| `todayPage(n)` | Page {n} |
| `greetMorning` / `greetDay` / `greetEvening` / `greetLate` | Good morning. / Hello. / Good evening. / It's late. |
| `welcomeBack` | Welcome back. |
| `hearInGerman` | Hear it in German |
| `planBoth(r, n)` | {r} review / {r} reviews and {n} new. |
| `planReviews(r)` | {r} review today. / {r} reviews today. |
| `planNew(n)` | {n} new today. |
| `minutes(m)` | About 1 minute. / About {m} minutes. |
| `capReached(cap)` | You've had today's {cap} new. |
| `courseIntroduced` | Everything in the course is introduced. |
| `newOnlySub(topic)` | From {topic}. Nothing to review yet. |
| `continuing(a, left)` | You've done {a} today. {left} to go. |
| `lineReviews(r)` | {r} review / {r} reviews |
| `lineNew(n, topic)` | {n} new · {topic} |
| `lineCatchUp(take, due)` | {take} of the {due} waiting reviews |
| `catchUpNote` | Starting with the ones you're most likely to still know. |
| `overloadedHero(take, due)` | {take} of {due} reviews today. |
| `overloadedSub` | That's more than one sitting should hold, so today takes the ones you're most likely to still know. |
| `paceLine(d)` | At this pace you're caught up in about {d} days. New material waits until then. |
| `paceLong` | This will take a while at your usual pace. New material waits until you've caught up. |
| `recallHigh(n)` | Most of it is still there: you'd likely recall about {n} in 10 of your words. |
| `recallLow(n)` | About {n} in 10 of your words are still within reach. The rest come back faster the second time. |
| `firstRunHero` | Your first page. |
| `firstRunSub(topic, n, noun, m)` | Start with the first step, {topic}: {n} new {noun}. About {m} minutes. (`m` minutes with the same plural rule as `minutes`) |
| `firstRunExplainer` | Each day, Stufe asks you to recall what you've learned just before you'd forget it, and adds a few new things. This page tells you what today holds. |
| `finishedHero` | Today's page is done. |
| `finishedStats(a, c, min)` | {a} answer / {a} answers, {c} right the first time. 1 minute. / {min} minutes. |
| `tomorrow(r, m)` | Tomorrow: about {r} review / {r} reviews, {m} minute / {m} minutes. |
| `nextOn(weekday)` | Next reviews: {weekday}. (English weekday, when tomorrow has 0) |
| `nothingScheduled` | Nothing is scheduled yet. |
| `nothingDueHero` | Nothing is due today. |
| `ifYouWantMore` | If you want more |
| `practiseSlipping(n)` | Practise {n} slipping word / Practise {n} slipping words |
| `readGuide(topic)` | Read the guide: {topic} |
| `practiseStep(topic)` | Practise the step: {topic} |
| `allForToday` | That's all for today. |
| `lateNote` | Five minutes now and the rest tomorrow works well. Sleep between sessions helps you keep what you practise. |
| `btnStart` / `btnContinue` / `btnBegin` / `btnCatchUp` / `btnFive` / `btnRetry` | Start / Continue / Begin / Start catching up / Just 5 minutes / Try again |
| `weekTitle` | This week |
| `weekDays(d)` (Variant K) | This week · 1 day / This week · {d} days |
| `weekOfTarget(d, t)` (Variant W) | This week · {d} of {t} days |
| `weekGoalReached(d)` (Variant W) | This week · {d} days. Goal reached. |
| `weekFresh` | A new week starts every Monday. (shown only when d == 0 and not first run) |
| `weekSemantics(list, d)` | This week: studied on {Monday, Tuesday}. / This week: no days studied yet. (Variant W appends " {d} of {t} days.") |
| `courseStep(unit, s, total)` | {unit} · Step {s} of {total} |
| `courseAllStarted(unit, total)` | {unit} · All {total} steps started |
| `courseSecure(p)` | {p}% secure |
| `courseGuide` / `courseOpen` | Guide › / Open › |
| `slippingTitle` | Words that keep slipping |
| `practiseThese(n)` | Practise this one / Practise these {n} |
| `loadFailed` | Today's page couldn't be loaded. |
| `reminderOffer(time)` | Want a reminder at {time} each day? |
| `reminderSet` / `reminderNo` | Set reminder / No thanks |
| `settingsWeeklyTarget` (Variant W) | Days a week |
| `settingsWeeklyTargetSub` (Variant W) | How many days a week you want to practise. Today shows your week against it. Nothing happens if you miss it. |

**`{noun}` in First run** comes from a new optional topic field
`"newNoun": {"one": "letter", "other": "letters"}` in `course.json`
(default "item" / "items"). Set it for `alphabet` (letter/letters),
`sounds` (sound/sounds) and the noun topics (word/words). `{unit}` is the
lesson title up to " — " ("Unit 1"). `{topic}` is the topic title
rendered with `MarkupText`, so "Which nouns are *die*" keeps its
italics.

**Removed strings:** `startSession` as a Today heading, `quick5`,
`quick5Sub`, `studyCalendar`, `todaySummary`, `allDone`, and the inline
cap note in `today_page.dart`. Keep `S.weakSpots` only if other screens
use it.

## Visual direction

- **One primitive: the ruled line.** Hairlines in `tokens.rule` separate
  the header, plan lines, sections and extras rows. No cards, no
  coloured edges, no shadows on Today. The page *is* the paper
  (`tokens.paper`). Chips keep their existing `paperRaised` surface.
- **Typography.** App bar: the theme's, as on every tab. Date: Fraunces
  400, 23 sp, height 1.2. Page number and greeting: `bodyMedium`,
  `inkMuted`, the number in tabular figures. Hero: Fraunces 600, 30 sp (40 sp wide),
  height 1.12, letter spacing −0.3. Minutes and sub: `bodyLarge`,
  `inkMuted` (`ink` for the recall line). Plan lines: `bodyLarge`,
  `ink`, min height 44 dp, the box an 18 dp rounded square (radius 4).
  Section titles: `titleSmall` 600. German words and topic italics in
  Fraunces through `GermanText` / `MarkupText`.
- **Colour.** Paper, ink, inkMuted and rule do 95% of the work. The
  single colour moment is the primary button (theme `FilledButton`,
  plum seed). Gender colours only inside gender badges on slipping
  chips. The staircase: unfilled steps in `rule`, mastery fill in `ink`
  at 82% opacity, the current step outlined 2 dp in the `primary`
  colour.
- **Spacing.** 16 dp side gutter (`lg`), `lg` between header lines and
  rules, `xl` around the button block. All values from `StufeTokens`.
- **Phone layout (< 840 dp).** One column: header → hero → minutes →
  plan → button → Just 5 minutes → (late note) → rule → week → rule →
  course → rule → slipping → TTS banner. At text scale ≥ 1.6: no
  greeting, and the plan lines move below the buttons (the button must
  stay above the fold on 360 × 800 in the normal state).
- **Wide layout (≥ `twoPaneBreakpoint`, 840 dp).** Two columns, 7 : 5,
  48 dp gap, content max width 1200 dp, centred. Left: header, hero,
  minutes, plan (max 520 dp wide), button + "Just 5 minutes" in one row.
  Right column, starting level with the date: week, course, slipping,
  TTS banner.
- **Icons.** Material outlined: `settings_outlined`,
  `volume_up_outlined`, `check` (inside week discs and plan boxes),
  `chevron_right`. The staircase is a `CustomPainter` (19 bars, heights
  from 30% to 100%, 3 dp gaps, 44 dp tall).
- **Motion** (150–250 ms, `StufeTokens.easeOut`; all off when
  `MediaQuery.disableAnimations`):
  - First content after loading: 150 ms fade.
  - Returning from a session: hero text cross-fade (`AnimatedSwitcher`,
    200 ms). Plan lines that became done get their strike-through
    drawn left to right and the box fills, 200 ms, staggered 50 ms.
  - Week: today's ring fills, 200 ms.
  - Nothing else moves. No confetti, no bounce, no springs.
- **Dark mode**: the existing dark tokens. No new colours.

## Beyond the screen

| Surface | Decision | Reason |
|---|---|---|
| Daily reminder | **Now:** unchanged wording and mechanism. **Next, if Yavor says yes:** one-shot reminders for the next 7 days, each carrying that day's projected count ("18 reviews, about 4 minutes" / "New words are ready, about 4 minutes"), rescheduled at every app start and after every session, skipped on a day already studied, and none at all after 7 days without opening the app | Honest specific content is what made reminders work at Duolingo (Yancey & Settles 2020); stopping after a week is calm technology. It changes behaviour, so it's Yavor's call |
| App shortcut "Just 5 minutes" (`quick_actions`) | **Now, if Yavor approves the dependency**; otherwise later | One press from the launcher, no permission, offline, first-party package |
| Home-screen widget | **Later** | Cost and battery; the public evidence is selection-biased |
| Notification action button | **Later**, with the reminder change | Depends on it |
| Wear OS, iOS widgets | **Never** for now | Out of the project's scope |

## Data and storage

**Existing reads reused:** `dueCards(now)`, `introducedItemIds()`,
`introducedSince(startOfLocalDay)`, `medianResponseMsSince(30 d)`,
`attemptsPerLocalDaySince(30 d)` (was 14 d; also gives U and the week),
`allCards()` (leeches, mastery, mean recall), `openedGuideTopicIds()`.

**New SQL aggregates** (in the drift repository behind
`StudyRepository`, each a single query, run in parallel with the rest):

1. `studiedDays()` → the list of local dates that count as studied (≥ 10
   answers or a finished non-soundlab session with `itemsDone ≥ 1`).
   Gives the page count, `lastStudiedDay` and this week. One row per
   studied day (about 365 a year).
2. `todayTotals(startOfLocalDayUtc)` → answers, first-try correct, new
   introduced, reviews answered, and summed finished-session minutes,
   **grouped by session kind**.
3. `sessionPace(sinceUtc, limit: 10)` → the median wall seconds per
   answer over recent finished sessions (as defined above). Can be
   computed in Dart from ≤ 10 rows.
4. `firstAttemptWrongShare(sinceUtc)` → (first attempts, wrong first
   attempts).
5. `dueBetween(fromUtc, toUtc)` → count of unsuspended curriculum cards
   with due in the range (used for f and for tomorrow).

**Session builder:** add `SessionKind.catchup` (reviews only, ordered by
retrievability descending, `limit`) and `SessionKind.weak` (the given
item ids' due-or-not cards, retrieval exercises only, no new items).
Route: `/session?kind=catchup&limit=N` and
`/session?kind=weak&items=id1,id2,…`. Add values only; never rename.
`SessionKind.values.byName` in `study_repository_impl.dart` will throw
on an unknown name if an *older* app imports a newer backup. Note it in
`DECISIONS.md`; don't fix it in this change.

**Settings** (key-value rows, no migration, included in backups
already): `reminderOfferShown` (bool, default false). Variant W only:
`weeklyTarget` (int 3–7, default 5, a row in Settings → Study).

**Content:** the optional `todaySurface` block and the optional topic
`newNoun` field in `course.json`, plus their integrity tests.

**Tables:** none. **Migration:** none. **Backup format:** unchanged
(sessions and settings are already exported). The round-trip test must
still prove identical state after export → import with the new session
kinds present.

## Performance budget

Measured the way `PERF_LOG.md` does it, on the same devices and in the
same modes.

- `TodayCubit.load` (Mac, test JIT, one-year seed): wall ≤ 14.3 ms and
  UI stall ≤ 6.8 ms (baseline 13 / 6.2 ms, +10%). Re-measure the
  baseline in Phase 0 and apply +10% to that number.
- Today first frame of content, Xiaomi, profile: ≤ 48.7 ms (baseline
  44.3 ms, +10%). Today after a session: ≤ 9.9 ms (baseline 9.0 ms).
- No frame over 16.7 ms during the return-from-session animation on the
  Xiaomi.
- Retrievability for catch-up runs only in catch-up mode and only over
  due cards. Mean recall runs over Review cards only in catch-up mode.
  Mastery for 19 topics reuses `allCards`. If any of this shows in the
  stall, move it into the existing parallel read or an isolate, and log
  it.

## Local measurement

- No new table and no new logging. The `sessions` table (kind, start,
  end, items done, first-try correct) plus `review_logs` are enough.
  The new kinds `catchup` and `weak` record which action was chosen;
  `quick` already exists.
- Add `tool/today_compare.py` (host-side, not in the app): it reads an
  exported backup and prints, for the 28 days before a given date and
  for days 15–42 after it: studied days per week, sessions per studied
  day, the share of sessions with `endedAt == null` or `itemsDone == 0`,
  the median and IQR of start hour, first-try accuracy, true retention,
  and counts by session kind. Raw numbers only, no graphs.
- Caveats to print with the numbers: n = 1, no control group, the first
  2 weeks are skipped for novelty, and season and exam weeks confound.

## Accessibility

- Semantics order: app bar (Today, settings) → date → page number and
  greeting → hero
  and minutes → plan (a list; each line "12 reviews, not done" / "12
  reviews, done") → primary → secondary → late note → week → course →
  slipping → banner. Check it with the semantics tree in a widget test.
- Labels: the week strip is one node using `weekSemantics`. The
  staircase is one node: "{unit}, step {s} of {total}, {topic}, {p}
  percent secure". German date and greeting have `locale: de`. The
  speaker button says "Hear it in German". No node reads "dot", "dash"
  or glyph names.
- Tap targets ≥ 48 dp: the button 56, "Just 5 minutes" 48, the speaker
  48, extras rows 48, chips 48 (min height 40 + padding to 48), the gear
  48.
- Colour is never the only signal: the week uses shape plus a check;
  done plan lines use a strike-through, a filled box and "done" in
  Semantics; gender badges keep shape and text.
- Contrast: body text `ink` on `paper`; muted text `inkMuted` on
  `paper` passes AA in both themes (existing tokens). Verify the plum
  button label and the late note in both themes.
- 2.0× text: nothing clips. The primary button is fully visible
  without scrolling in the normal state on 360 × 800.
- Reduced motion: every animation above is disabled.

## Out of scope

Sentence of the day; answering on Today; the home-screen widget;
vacation or pause modes; streaks of any kind; a "Rhythm" or analytics
screen in the app; changing FSRS parameters; changing the Learn,
Progress or Session screens beyond the new session kinds; the reminder
change unless Yavor says yes; iOS.

## Acceptance checks

1. `planToday` is pure Dart with a table-driven test that has one case
   per `States` row and per tie-break, named "Given … then …".
2. Re-entry: tests at 0, 1, 3, 10 and 30+ days away and with a 1,000-card
   backlog reproduce the worked-examples table. The `catchup` session
   for 10 days away contains exactly `take` cards, in descending
   retrievability.
3. Starting the primary action in catch-up produces a session of the
   promised size (app-level test with a seeded backlog).
4. Finished state: never shows a disabled button or "0 min", always
   shows the tomorrow line (or `nextOn` / `nothingScheduled`), and shows
   the extras list or "That's all for today."
5. First run shows no counts of zero, no week strip and no disabled
   control.
6. The minute estimate is within ±25% of a simulated session's wall
   time for a seeded learner with a known pace (session-driver test).
7. Clock tests: local midnight (an answer at 23:59 and at 00:01 count
   for different days), the `Europe/Sofia` DST switches (last Sunday of
   March and of October), a session spanning midnight (counts for the
   day it ended), and the week boundary on Monday 00:00.
8. The page count never decreases across a simulated 60-day history
   with gaps.
9. German date and greeting: English until all required items are
   introduced, German after, never mixed. No German string in Dart
   outside content (grep test).
10. Every string on Today comes from `strings.dart`, and
    `strings_test.dart` covers the new ones.
11. Widget tests for every state at 1.0× and 2.0×, light and dark,
    360 × 800 and 1200 × 800. The 2.0× normal state keeps the primary
    button fully on screen.
12. Accessibility test: semantics order as listed, tap targets ≥ 48 dp,
    no unlabeled nodes.
13. `TodayCubit` keeps `ReloadsOnProgressChange`, returns early when
    closed mid-load, and `tab_reload_test.dart` stays green.
14. Load time within the performance budget, logged in `PERF_LOG.md`.
15. `grep -riE "streak|flame|xp\b|league|heart|gem|don't break|you missed"`
    over `lib/` finds nothing new on Today, the reminder or Settings
    (report what it finds). *Since 2026-12-01 "streak" and "XP" are
    expected on Today (R10 as amended); the check still applies to the
    reminder text and to the other words.*
16. Release APK: no `INTERNET`, 16 KB aligned, release-signed; size
    change logged.

## Open questions for Yavor

1. **Concept.** Build "the page and the step" (recommended), or one of
   A–D, or a different mix?
2. **R10.** Keep it (Variant K), or accept the proposed wording above
   (Variant W, which adds the weekly target setting)?
3. **`quick_actions`.** Add this first-party dependency for a "Just 5
   minutes" launcher shortcut now: yes, no, or later?
4. **Reminder.** Keep the fixed daily wording, or move to one-shot
   reminders with the real projected count that stop after 7 days
   without opening the app?
5. **Default weekly target** (Variant W only): 5 days, or another
   number?

**Answers (Yavor, 2026-10-06):** 1. The page and the step. 2. R10
accepted: build **Variant W**. 3. Yes to `quick_actions`. 4 and 5 were
left to the implementer's judgement: the reminder moves to one-shot
reminders with the projected count, stopping after 7 days without
opening the app; the default weekly target is 5.

---

### Proposed replacement for `docs/BRIEF.md` §3.1 (do not edit the brief until approved)

> ### 3.1 Today (home)
> A dated page in a notebook that says what today holds and starts it in
> one tap. The contract is `docs/TODAY_DECISION.md`.
> - **Header:** "Page N" (days studied, which only grows), the date and a
>   greeting. Each switches to German once its words have been introduced
>   (from `course.json` → `todaySurface`), with tap-to-hear.
> - **One sentence and one button:** e.g. "12 reviews and 5 new. About 6
>   minutes." → **Start**. The estimate uses the learner's own wall-clock
>   seconds per answer (default 12 s) and their wrong-first-try share. A
>   secondary **Just 5 minutes** runs about five minutes of due reviews.
> - **The plan** as ruled lines (reviews; new + topic), crossed off when
>   done.
> - **Finished:** what was done, when the next reviews come, and optional
>   extras that are still practice (slipping words, the next guide).
>   Never a disabled button.
> - **After a break or when overloaded:** a catch-up plan with a daily
>   budget from the learner's usual day (20–80 reviews), highest
>   retrievability first, new material paused, and an estimate of the
>   days to catch up. No backlog total without a plan.
> - **This week:** Monday to Sunday, studied days marked, missed days
>   blank. [Variant W: against a weekly target the learner chooses.] No
>   streak counter, no flame.
>   *(Superseded 2026-12-01: a streak chip and an XP chip now replace
>   "Page N" in the header; still no flame.)*
> - **Course step:** "Unit 1 · Step 7 of 19", mastery per topic as a
>   staircase, a link to the topic and its guide.
> - **Words that keep slipping:** up to 5 leeches, with an action that
>   practises them (a `weak` session).
> - If German TTS isn't installed, a dismissible banner explains how to
>   install it (§7.1).
> - On wide screens (≥ 840 dp): two columns, today's page on the left
>   and the week, course and slipping words on the right.
