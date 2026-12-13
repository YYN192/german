# Stufe: product vision

Decided by Yavor in planning on 2026-12-07 (issue #49, Linear SHA-9).
This page says what Stufe is for, who it is for and what gets built in
which order. Where it changes an earlier rule, the rule is amended in
`docs/BRIEF.md` and the change is logged in `docs/DECISIONS.md`
("Product vision", 2026-12-07). Open questions are at the end; nothing
there is decided yet.

## 1. The idea in one paragraph

Medical students remember huge amounts of material with Anki, a
flashcard app that shows each card again just before it would be
forgotten (spaced repetition; the idea goes back to SuperMemo, 1987).
Anki is still maintained and has used the FSRS scheduler since version
23.10, but it gives you only flashcards that you make yourself. Learning
a language is the same memory problem plus grammar. Stufe uses the same
scheduler (FSRS) and adds what Anki lacks: a ready-made course, short
grammar exercises with instant feedback, audio, and a path to a real
exam. It is meant to make serious language learning accessible to
students anywhere, starting with German.

**Name:** Stufe. In Bulgarian: „Stufe: немски стъпка по стъпка“; in
English: "Stufe: German, step by step" (*die Stufe* means "the step").
The motto is in English or Bulgarian, never in German.

**Subtitle** (2026-12-13, #96): "One step ahead of forgetting"; in
Bulgarian „Една стъпка пред забравата“. It names what the app does
(each word comes back just before you would forget it) and echoes the
name. Candidates (not chosen): "Learn German like a med student",
"Every word, right before you forget it", "Learn German like an
engineer".

## 2. Who it is for

Beginners anywhere in the world who want real results, not a game.
International students come first. Each learner picks a track in
onboarding:

| Track | Exam | Taught in | Level now | Notes |
|---|---|---|---|---|
| IGCSE | Cambridge IGCSE German (0525) | English only | A1 → A2 | The exam, its questions and its syllabus are in English. The current syllabus covers exams up to 2027; a new one applies from 2028, so the track follows the 2028–2030 syllabus. |
| TestDaF | TestDaF | English or Bulgarian | A1 → A2 | TestDaF itself is B2–C1 (TDN 3–5). The honest claim is "the first stage on the road to TestDaF", never "TestDaF preparation" at A2. |

A2 is the goal for the current content. B1 and B2 stay goals for later;
they are not dropped.

## 3. Business model

- **The app is free.** Every course, exercise and review is free, with or
  without an account.
- **Stufe Plus** is the one paid feature: an AI tutor. It knows the
  learner's onboarding answers and where their mistakes usually are. It
  has two modes:
  - **Voice:** a spoken conversation, to practise speaking and
    listening. This is the main mode.
  - **Text:** for a learner who wants a topic explained.

  Like every speaking feature, the tutor never changes the FSRS
  schedule (BRIEF R4 and CLAUDE.md). There is no free trial, because every request costs money
  and requests must be limited.
- **Later:** Stufe for teachers (quizzes and classes). Not designed yet.

### What the AI tutor might cost us

An estimate from list prices on 2026-12-07, not a measurement. Assumed
text session: about 20 turns, about 5,000 input tokens per turn
(instructions, learner profile and the conversation so far) and about
150 output tokens per turn.

| Model | Price per million tokens (in / out) | One session | 30 sessions a month |
|---|---|---|---|
| Claude Haiku 5.5 | $0.10 / $0.50 | about $0.01 | about $0.35 |
| Claude Sonnet 5.5 | $2 / $10 | up to about $0.23 (less with prompt caching) | up to about $7 |

Not included: voice (speech to text and back, which the main mode
needs and which may cost more than the text), app store fees, and server
costs. The model is not chosen; it needs a small test with real
tutor prompts first. The price of Plus must cover the heaviest allowed
use, which is why there are limits.

### What this means for НОИТ

- The jury gets a test account with Plus unlocked.
- The AI key lives only on the server (a Supabase Edge Function). The
  app still ships only Supabase's public key.
- Приложение 5 needs its "AI in the running project" fields filled in:
  the module, configuration, test mode, and how to run it without
  personal keys.
- The server must stay reachable from 30 Jan to at least 8 Jun 2027.

## 4. What gets built, in order

**By 1 March 2027** (upload for the regional round), as Yavor listed
them; whether all of it fits is not yet known:

1. **Onboarding.** The top priority. See §5.
2. **Accounts and sync** (workplan C2–C3).
3. **A content system before a full curriculum.** Stufe Studio (C4–C5):
   lessons and questions are added without an app update, and Claude
   drafts new lessons on a topic for review.
4. **A native iOS app, and the web version.** Windows, macOS and
   Linux come later (decided 2026-12-07). iOS needs the Apple Developer Program
   ($99 a year), paid by Yavor's family.
5. **One home screen.** Today and Learn become one screen that works
   as one: a path of steps with a climber going up a ladder. Due reviews
   appear as a speech bubble from the climber. Viktor reworks the
   visuals of the whole app.
6. **The AI tutor** (Stufe Plus).

**By the national round** (the regulation allows an updated version
between 17 Apr and 8 May 2027):

- Bulgarian as the language of instruction on the TestDaF track.
  *(Amended 2026-12-12: Bulgarian becomes an interface language for every
  learner, planned before the 2027-02-14 freeze, `docs/BULGARIAN_PLAN.md`.)*
- Leaderboards for learners with accounts, with friends added by code.
- Reporting a problem with a question.

**Later:**

- Trusted reporters (accounts on an approved email list) describe the
  problem; an AI drafts the fix as a pull request; the existing review
  system scores it.
- Stufe for teachers.
- A website on its own domain (domain not chosen), hosted on Vercel for
  now.
- Remove the phone's system voices once the Stufe voices are better.
- Apple's frosted-glass look (Liquid Glass) on iOS.
- Performance: pages and scrolling feel slow on Android. Measure first
  (`flutter-android-perf`, `docs/PERF_LOG.md`), then fix.

## 5. Reviews: when old material comes back

Stufe uses FSRS, the scheduler Anki offers, to decide when each item
comes back. Yavor asked for the most logical way to bring earlier units
back while new ones are learned. The decision:

1. **One daily session, reviews first.** The climber's "Continue" starts
   a session that begins with the cards FSRS says are due, from every
   unit learned so far, mixed so that no topic or exercise type repeats
   too often (BRIEF §4.5, R8). Then the next lesson's new items follow.
   Anki does the same by default: reviews before new cards, so old
   material is not forgotten while new material piles up.
2. **New material depends on the review load.** When many reviews are
   due, the session brings fewer new items. This keeps a day at 10–15
   minutes and stops a backlog from growing. The exact rule is still to
   be set and tested.
3. **Inside a lesson,** new material is first practised blocked (R8).
   A short warm-up before it brings back two or three earlier items the
   lesson builds on, if FSRS has them due or nearly due. A mixed check at
   the end puts the new items next to a few old ones. These extra items
   are graded like any review, so the schedule stays correct.
4. **Strongly recommended, not mandatory.** Reviews are never a wall:
   learners can still open any lesson, and the app works without them.
   When reviews are due, the climber says so in its speech bubble, and a
   "Reviews only" session is one tap away for short days. A mandatory
   review that locks lessons would punish a missed week with a wall of
   cards, which BRIEF R10 rules out.

## 6. Onboarding

- It asks for an account at the start and again after the first lesson.
  The app still works without one (offline-first stays).
- It asks enough questions to understand the learner: goal and track,
  exam date if any, what they already know, how much time they have,
  and why they are learning. The answers shape the course and become
  context for the AI tutor.
- Design input: Yavor's archive of seven language apps' onboarding flows
  (August 2026). Findings worth keeping, in our words:
  - Long flows announce a length ("2-minute quiz") and then run longer.
    Say how long it is and keep to it.
  - Some apps test the level instead of asking. A short test is more
    honest than a self-rating.
  - Several apps follow a closed paywall with a second offer on a timer.
    Stufe does not do this.
  - Social-proof numbers change from screen to screen in some flows.
    Stufe quotes no numbers it has not measured.
  The archive is reference material only. No screenshots or text from it
  go into this repository.

## 7. Design direction

- **Paper.** The whole app should feel like paper: textures, cut-paper
  shapes, a paper climber.
- **The climber on the ladder** is the brand: *Stufe* means "step". It
  is the home screen, the logo idea and the marketing image.
- **A new font.** Fraunces is common in AI-made designs. The new fonts
  must cover German (ä, ö, ü, ß) and Cyrillic, and ship bundled.
- **A new, higher-quality logo.**
- **No page title in the top bar** (Learn, Today, Library, Progress):
  the bottom bar already names the page.
- Font, palette and logo get their own issues; they are not the main
  work now.

## 8. Content

- Written mostly by Claude from the course methods, the official
  syllabi and books on language learning, then checked: the
  `german-checker` agent on every change, and a teacher before
  learners rely on it. The exact gate before publishing is open (§10).
- Exam materials are used to plan the syllabus (topics, levels, task
  types). Exercises are our own text, because exam papers are
  copyrighted.
- The current content was written by Yavor and a German teacher. Yavor
  will ask her whether she wants to be credited.

## 9. Team

Yavor Nikolov and Viktor Devanathan are НОИТ co-authors. Yavor owns the
learning logic, content, architecture, cloud and AI. Viktor works on the
interface and visual design.

## 10. Open questions

- **Ads:** none? "Free, only the tutor is paid" suggests no ads.
- **The publishing gate:** must a person approve every lesson or fix
  before learners see it, or can some publish after automatic checks?
- **The tutor:** which model, which voice services, the price, and the
  limits.
- **Apple enrolment:** Apple's terms seem to require an adult; the
  forums disagree on how a minor enrols. Check before paying.
- **IGCSE format:** read the 2028–2030 syllabus and specimen papers
  before designing exam-style tasks.
- **The review load rule:** how many new items a day for how many due
  reviews (§5).
- **Name and domain:** "Stufe" is kept for now; check domains and
  trademarks before buying.

## 11. Reading list

Books Yavor will find and hand over; each is applied with the
`stufe-book` skill. Only books that are actually given are read; a copy
is never downloaded by an agent.

| Priority | Book | Why |
|---|---|---|
| 1 | Gabriel Wyner, *Fluent Forever* (2014) | Spaced repetition applied to language learning, start to finish |
| 2 | Brown, Roediger and McDaniel, *Make It Stick* (2014) | Retrieval, spacing and interleaving, from the researchers |
| 3 | Paul Nation, *Learning Vocabulary in Another Language* (2nd ed., 2013) | The research reference on how many words, which ones and how |
| 4 | Lightbown and Spada, *How Languages Are Learned* (5th ed., 2021) | A short overview of second-language research for teachers |
| 5 | Kató Lomb, *Polyglot: How I Learn Languages* | How a person who learned 16 languages actually did it |
| 6 | Piotr Woźniak, "Effective learning: Twenty rules of formulating knowledge" (1999, article) | How to write good flashcards; from the author of SuperMemo |
| 7 | Benedict Carey, *How We Learn* (2014) | Memory research for a general reader |
| 8 | Ericsson and Pool, *Peak* (2016) | Deliberate practice |
