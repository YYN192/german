# BUILD BRIEF — "Stufe: German, step by step", an offline-first German course (Flutter · BLoC · Clean Architecture)

> **Status (2026-12-07).** Updated for the product vision Yavor set on
> 2026-12-07 (`docs/VISION.md`): the audience and tracks (§0), the hard
> constraints (§1), the screens (§3, with onboarding, accounts, Stufe
> Plus and friends), review-first sessions (§4.3, §4.5), platforms and
> audio (§1, §7), the design direction (§10) and the plan (§12–§14).
> The learning engine (§4), the exercises (§5), the content system (§8)
> and the Unit 1 curriculum (§9) were built to this brief by 2026-09-30
> and stay as they are. Older amendments keep their dated notes:
> accounts and sync (2026-10-23, `docs/CLOUD_DECISION.md`), the Today
> page (2026-10-06, `docs/TODAY_DECISION.md`), the streak and XP
> (2026-12-01). Every other deviation is in `docs/DECISIONS.md`; the
> plan is `docs/WORKPLAN.md`; the tutor's privacy design is
> `docs/TUTOR_PRIVACY.md`.

> **For Fable:** this is a complete build brief. Read all of it before writing any code. It is long on purpose: every section settles a decision so you don't have to guess. Where it says **MUST**, treat it as a requirement. Where it says **SHOULD**, deviate only if you record why in `docs/DECISIONS.md`. Where something is truly ambiguous, choose the simplest option that keeps the architecture clean, write it down in `docs/DECISIONS.md`, and keep going. Don't stop to ask unless you are genuinely blocked.

---

## 0. Mission in one paragraph

Build **Stufe** (German *die Stufe* = "step, level", a word from Lesson 3). It is a Flutter app that takes **beginners anywhere in the world, international students first, to level A2 in German**, taught through English. Each learner chooses a track in onboarding: **Cambridge IGCSE German** (taught in English) or **the first stage on the road to TestDaF** (taught in English, and later in Bulgarian; TestDaF itself is B2–C1, so the claim is never "TestDaF preparation" at A2). B1 and B2 come later. The first unit covers **(1) the alphabet, (2) letters and sounds, (3) nouns and the definite article der/die/das, (4) personal pronouns and du/Sie, (5) present-tense verb conjugation**, plus the accusative and the Perfekt. The whole Unit 1 curriculum is in §9, translated from the Bulgarian originals into English and corrected. The app pairs a **real spaced-repetition flashcard system (FSRS)** with a **catalogue of short, targeted exercises (§5), each chosen for one specific thing to learn**. It is **free and offline-first**: every course, exercise and review is free and works without an account. Optional accounts sync progress across devices, lessons arrive as content packs from Stufe Studio without an app update, and the one paid feature is **Stufe Plus**, an AI tutor for speaking and explanations (§3.9). It runs on Android, iOS and the web from one codebase. *(Rewritten 2026-12-07, `docs/VISION.md`. Until then: one learner, Unit 1, Android first.)*

**Quality bar:** a learner who uses Stufe for 15 minutes a day for three weeks should be able to:
- say the article and plural of every noun in the unit
- conjugate every verb in the unit in the present tense without hesitating
- choose du or Sie correctly
- spell German words aloud with German letter names
- hear the difference between the sound contrasts in §9.4

This is not an app that looks busy but teaches nothing.

---

## 1. Hard constraints (non-negotiable)

1. **Free for learners; accounts are optional.** The app works fully without an account. Signing in syncs progress across devices through Supabase Cloud (free plan, EU region); Stufe Studio publishes content through the same server. No analytics, no ads, no tracking. The app ships only Supabase's public key, every table is protected by row-level security, and no other key or secret is ever in the app or the repo. *(Amended 2026-10-23, `docs/CLOUD_DECISION.md`; until then: zero accounts, no backend.)* *(Amended 2026-12-07 by Yavor, `docs/VISION.md`: everything stays free except one paid feature, Stufe Plus, an AI tutor. Its AI key lives only on the server (a Supabase Edge Function); the app still ships only the public key. Plus is bought only through Google Play and the App Store. No ads.)*
2. **Offline-first.** Every screen works with no network; the device's Drift database is the source of truth and the server is a copy to sync with. Content ships as bundled JSON assets, and newer content packs are downloaded on top. Fonts ship as bundled assets: do **not** use `google_fonts` runtime fetching. Until phase C2 of the cloud plan, the release Android manifest MUST NOT request `INTERNET`. From C2 on, it requests only the network permissions sync needs (`INTERNET`, plus `ACCESS_NETWORK_STATE` if the connectivity check needs it). Debug builds get `INTERNET` automatically for hot reload, and that's fine. *(Amended 2026-10-23, `docs/CLOUD_DECISION.md`.)*
3. **Platforms:** Android, a native iOS app and the web, from one Flutter codebase, by 01.03.2027. Android is tested on a physical Xiaomi 17 (HyperOS) and the emulator; iOS on the simulator and TestFlight; the web in a desktop and a phone browser. Windows, macOS and Linux come later; keep the code platform-agnostic and put every platform-specific package behind a domain interface so a desktop build needs no feature changes. *(Amended 2026-12-07, `docs/VISION.md`; before: Android first, a web build for iPhones, desktop later.)*
4. **Interface language: English.** The German content has English translations. No Bulgarian appears anywhere in the UI. *(Amended 2026-12-07 by Yavor, `docs/VISION.md`: the TestDaF track may be taught in English or Bulgarian, planned for the national round. Until that ships, the UI stays English.)* *(Amended 2026-12-12 by Yavor, `docs/BULGARIAN_PLAN.md`: the interface language is English or Bulgarian, a free setting for every learner on either track. Bulgarian appears in the language setting only when the whole interface and the guides are translated and Yavor has signed them off.)*
5. **Architecture: Clean Architecture + BLoC**, feature-first, following the local skills `flutter-bloc` (architecture, responsive layout) and `flutter-distinctive-design` (visual design) in `~/.claude/skills/`. **Load both skills before you write Dart.** For tests, `flutter-tester` exists, but its examples use Riverpod and Mockito. Translate them to `bloc_test` + `mocktail`.
6. **Audio:** the device's own TTS (`flutter_tts`) and speech recognizer (`speech_to_text`), plus the optional bundled Stufe voices (pre-rendered clips, shipped 2026-10-03, `docs/TTS_DECISION.md`). The system voices are to be dropped once the Stufe voices cover all content. Speech is recognised on the device where possible; Stufe never uploads audio itself. *(Amended 2026-12-07.)*
7. **Local persistence:** SQLite through `drift`. Backup/restore is a single JSON export/import file, and it keeps working without an account. Sync and content packs follow the rules in `docs/CLOUD_DECISION.md`. *(Amended 2026-10-23.)*
8. **Extensible content:** adding "Lesson 6" later means adding JSON files and nothing else. No exercise may hard-code German words. Exercises get their data from content. *(Amended 2026-12-14 by Yavor, `docs/DECISIONS.md`: grammar forms may be in Dart: articles, pronoun labels, verb endings and the Perfekt auxiliaries.)*
9. **applicationId:** don't use `com.example.*` (it blocks a Play release). Use `dev.yyn192.stufe`.
10. **Learners under 18.** Accounts and Stufe Plus follow `docs/TUTOR_PRIVACY.md`: no account or tutor under 13, a parent's email consent from 13 to 15, the learner's own consent from 16; Stufe adds no name, email or age to the tutor's requests (what the learner types or says in the chat is sent as it is, and the tutor screen says so), Stufe uploads no audio, and the server stores no conversation text. The tutor says it is an AI. *(Added 2026-12-07.)*
11. **НОИТ requirements** (`.claude/skills/noit-grader/references/`): GPL-3.0, full source, test accounts for every role (learner, Plus learner, Studio author, Studio reviewer/admin), and every online part reachable from 30.01 to 08.06.2027. *(Added 2026-12-07.)*

---

## 2. What the research says, and the design rules that follow

This section is short on purpose. It explains *why* the exercise catalogue in §5 looks the way it does, so you implement the intent and not only the letter.

| # | Finding | Source (for `docs/RESEARCH.md`) | Rule for Stufe |
|---|---|---|---|
| R1 | **Retrieval beats re-study.** Actively recalling a word, followed by corrective feedback, produces much better long-term retention than rereading it. Retrieval without feedback loses much of its advantage. | Webb, Yanagisawa & Uchihara (2020) meta-analysis via *Behav. Sci.* 2025 (PMC12649105); Li et al. 2024 (feedback moderates the effect) | Almost every screen asks the learner to **produce or choose before being shown**. Every answer gets **immediate, specific feedback**: the correct form, what was wrong, why, and audio. |
| R2 | **Flashcards are the most effective of the common deliberate vocabulary activities.** They beat word lists, writing tasks and fill-in-the-blank for form–meaning links. | Webb et al. 2020 meta-analysis | Flashcards with FSRS scheduling are the **backbone** of the app, not an add-on. |
| R3 | **Spacing + retrieval combined** ("optimized regimen") beats study-then-cram by a wide margin, especially for retention. | *Language Teaching Research* 2021, doi 10.1177/13621688211053525; Cepeda et al. 2006 | Use the **FSRS** scheduler (`fsrs` Dart package, v2.x), which currently tops the open SRS benchmark (expertium.github.io/Benchmark). Default desired retention is 0.90. |
| R4 | **Retrieval beats imitation for pronunciation too.** Trying to produce a word before hearing it beats "repeat after me", with no loss of pronunciation quality. | Kang, Gollan & Pashler 2013, *Psychon. Bull. Rev.* | Speaking drills: **show the prompt, have the learner attempt it, then play the model.** Never just "listen and repeat". |
| R5 | **Hybrid tests work best.** A mix of recognition (multiple choice) and recall (typed) practice beats either one alone. Recall is harder and builds stronger productive knowledge. | Adesope et al. 2017 meta-analysis (217 studies); Nakata 2016 | Each item climbs a **ladder**: first exposure → recognition → typed production (§4.4). Multiple choice is **only a stepping stone** and never the main mode. |
| R6 | **German gender sticks best with image-based coding.** In a study of 283 learners, images that coded gender **and** meaning beat colours alone and voices. Gender is also partly predictable from **suffix rules**. | "Can colors, voices, and images help learners acquire the grammatical gender of German nouns?" *Language Teaching Research* (2016); Desrochers et al. 1989/1991 (keyword/imagery mnemonics) | Gender is shown consistently: colour **plus** a shape/letter badge, so it never depends on colour alone. Each noun can hold a personal **mnemonic image note**. Gender **rules** are taught explicitly and tested on words the learner hasn't seen, with the exceptions called out (§5 E06). |
| R7 | **High-Variability Phonetic Training** (identifying minimal pairs spoken by *many different voices*) improves L2 sound perception (g ≈ 0.92 pre/post, 79 studies). The gains last and generalise. **The number of talkers** is one of the key factors. | Uchihara, Karas & Thomson 2025, *SSLA* 47(3) | Minimal-pair training rotates across **all installed German TTS voices** and several speech rates (§7). |
| R8 | **Interleaving helps conjugation, but only after some blocked practice and across multiple sessions.** In Pan et al.'s experiments, interleaving beat blocking once training spanned two sessions. The authors recommend a hybrid: block first, then interleave. | Pan, Tajran, Lovelett, Osuna & Rickard 2019, *J. Educ. Psych.* | New verb patterns are first practised **blocked** in a topic lesson. Scheduled reviews then **interleave** across verb groups, pronouns and nouns (§4.5). |
| R9 | **Rules plus lots of practice leads to automatic use.** Explicit declarative knowledge becomes proceduralised through practice that stays meaningful, and speeds up with repetition. | DeKeyser, Skill Acquisition Theory (DeKeyser & Criado 2013) | Each grammar topic has a short **explicit guide**, then many fast, varied production items. Response time is logged so you can show the move from "correct but slow" to "fast". |
| R10 | **Gamified apps mostly measure recognition, and streaks reward showing up over learning.** Streaks, XP and leagues increase use but encourage shallow speed-running; engagement falls when a streak breaks; engagement-contingent rewards undermine intrinsic motivation. Monitoring progress toward a chosen goal helps, and goals with built-in slack keep people going after a miss. One missed day doesn't harm habit formation. *(Amended 2026-10-06, `docs/TODAY_DECISION.md`.)* | Shortt et al. 2023, *CALL*; Bjork & Bjork 2011; Silverman & Barasch 2023, *JCR* 49(6); Deci, Koestner & Ryan 1999, *Psych. Bull.* 125(6); Harkin et al. 2016, *Psych. Bull.* 142(2); Sharif & Shu 2017, *JMR*, and 2021, *OBHDP* 163; Lally et al. 2010, *EJSP* 40(6) | *(Amended 2026-12-01 by Yavor, `docs/DECISIONS.md` → "Streak and XP".)* **Allowed since 2026-12-01:** (d) a consecutive-day streak of days that count (below), with one rest day each Monday–Sunday week forgiven automatically but never two missed days in a row, computed and never bought, shown with a neutral calendar icon; (e) XP earned only by graded first attempts, weighted by the result (correct 10, almost 5; wrong, "Don't know" or "I knew it" 2), so retries, practice-only answers and opening the app earn nothing, and "I knew it" earns no more than a wrong answer. *(Amended again 2026-12-07 by Yavor, `docs/VISION.md`: leaderboards are allowed for learners with accounts, among friends added by code. Public leagues with promotion and demotion stay banned.)* **Still banned: leagues, lives/hearts, gems, timers-as-pressure, flames, bought or paid freezes and repairs, "at risk" badges, countdowns, and guilt wording anywhere, notifications included** (reminders never mention the streak). Also allowed: (a) a weekly rhythm, the days studied this week against a number of days the learner chooses (3–7), restarting every Monday, never carried over and never shown as lost or broken; (b) a count of days studied that only grows; (c) honest stats. A day counts only for real practice (a finished session or at least 10 answers), never for opening the app. Nothing is taken away for a missed day except the streak, which resets after two missed days in a row or a second missed day in one week; the week, XP and the days studied never go down. Friction that aids learning (typing, recall) is kept on purpose. |
| R11 | **Guessing before instruction helps**, even if the guess is wrong, as long as feedback follows. | Pretesting / errorful generation literature (Kornell, Hays & Bjork 2009; Richland et al. 2009) | Each grammar guide opens with **1–2 "try first" questions** before the rule is explained. |

### Anti-patterns: MUST NOT build these

- Timed matching games (people learn tile positions, not words).
- Word-bank tapping as the *main* production mode. It's allowed only as a scaffold (E26), and must always be followed by typed recall.
- Listen-and-repeat without a retrieval attempt first.
- Multiple choice with silly distractors (distractors must be plausible; see §4.6).
- Hearts or lives that block learning after mistakes.
- Big celebratory animations after every answer (at most a 150–250 ms state transition).
- Rereading word lists as a "study" mode. The Library is for reference, and practice always means retrieval.
- Letting the learner drown in new cards. There's a daily new-item cap and facets unlock gradually (§4.3).
- "Learning styles" personalisation. It doesn't hold up.

---

## 3. Product: screens and flows

**Target (2026-12-07, `docs/VISION.md`):** a first run through onboarding (§3.7), then three destinations, **Home · Library · Progress**. Home is the ladder (§3.0), which merges Today and Learn into one screen. No page titles in the top bar: the bottom bar already names the page. Settings and the account open from Home. The tutor (§3.9) opens from Home and from the session summary.

**As built (until the ladder ships):** 4 tabs, **Today · Learn · Library · Progress**, with Settings in the Today app bar (§3.1–§3.2).

### 3.0 Home: the ladder (target)
One screen that says what today holds and where the learner is in the course. Viktor designs the visuals; the behaviour is fixed here.
- **The ladder:** the course as a path of steps (topics, then lessons), with a paper climber on the current step. Steps done look done; the next step is one tap away; later steps are visible but quiet.
- **The speech bubble:** the climber says what is due, e.g. "12 words to review first, then today's new step", with one **Continue** button that starts the daily session (§4.5: reviews first, then new). A second action, **Reviews only**, runs a short review session.
- **Nothing locks.** Any open step can be started; reviews are strongly recommended, never a wall (VISION §5, R10).
- Everything §3.1 does today moves here: the plan sentence and estimate, the catch-up plan after a break, the week, the streak and XP chips, slipping words, the TTS banner and the launcher shortcut.
- Accessibility: the ladder is a list to TalkBack ("Step 7 of 19, Which nouns are die, in progress"), and every step is a 48 dp target.



### 3.1 Today (as built; merges into §3.0)
A dated page in a notebook that says what today holds and starts it in
one tap. The contract is `docs/TODAY_DECISION.md`; the research is
`docs/TODAY_RESEARCH.md`.
- **Header:** "Page N" (days studied, which only grows), the date and a
  greeting. *(Changed 2026-12-01: "Page N" gave way to a streak chip and
  an XP chip under the date; R10 as amended.)* Each switches to German once its words have been introduced
  (from `course.json` → `todaySurface`), with tap-to-hear.
- **One sentence and one button:** e.g. "12 reviews and 5 new. About 6
  minutes." → **Start**. The estimate uses the learner's own wall-clock
  seconds per screen (default 12 s) and their wrong-first-try share. A
  secondary **Just 5 minutes** runs about five minutes of due reviews.
- **The plan** as ruled lines (reviews; new + topic), crossed off when
  done.
- **Finished:** what was done, when the next reviews come, and optional
  extras that are still practice (slipping words, the next guide). Never
  a disabled button.
- **After a break or when overloaded:** a catch-up plan with a daily
  budget from the learner's usual day (20–80 reviews), highest
  retrievability first, new material paused, and an estimate of the days
  to catch up. No backlog total without a plan.
- **This week:** Monday to Sunday, studied days marked, missed days
  blank, against a weekly target the learner chooses (Settings → Days a
  week, 3–7, default 5). No streak counter, no flame. *(Superseded
  2026-12-01, R10 as amended: a streak chip with a neutral calendar icon
  and an XP chip sit under the date; still no flame.)*
- **Course step:** "Unit 1 · Step 7 of 19", mastery per topic as a
  staircase, a link to the topic and its guide.
- **Words that keep slipping:** up to 5 leeches, with an action that
  practises them (a `weak` session).
- If German TTS isn't installed, a dismissible banner explains how to
  install it (§7.1).
- On wide screens (≥ 840 dp): two columns, today's page on the left and
  the week, course and slipping words on the right.
- A launcher shortcut (long-press the icon) offers **Just 5 minutes**.

### 3.2 Learn (as built; merges into §3.0)
- A list of **Lessons**. Each lesson → **Topics**. Each topic card shows a mastery ring. Mastery = the share of the topic's facets in FSRS `Review` state with stability ≥ 7 days.
- A topic page has three parts:
  1. **Guide**: 3–8 swipeable explanation cards (English text, German examples with tap-to-hear audio, tables), opened by 1–2 "try first" questions (R11).
  2. **Practice topic**: a blocked session built only from this topic's items (R8). New items are introduced here.
  3. **Items**: the list of the topic's words/rules with their states.
- Lesson 1 content maps to these topics (the IDs are used throughout):

| Topic ID | Title (UI) | Source |
|---|---|---|
| `alphabet` | The German alphabet | Doc 1 + deck §1 |
| `alphabet_words` | A–Z words | Doc 1 + deck §1 |
| `sounds` | Letters & sounds | Doc 2 + deck §2 |
| `sound_words` | Sound-rule words | Doc 2 + deck §2 |
| `nouns_basics` | Nouns: capitals, gender, plural | Doc 3 §1–5 |
| `gender_der` | Which nouns are *der* | Doc 3 DER |
| `gender_die` | Which nouns are *die* | Doc 3 DIE |
| `gender_das` | Which nouns are *das* | Doc 3 DAS |
| `calendar` | Days, months, seasons, times of day | Doc 3 DER §2 + deck |
| `compass_weather` | Directions & weather | Doc 3 DER §3–4 |
| `countries` | Countries & "Ich komme aus…" | Doc 3 DAS §2 |
| `pronouns` | Personal pronouns | Doc 4 |
| `du_sie` | du or Sie? Greetings & small talk | Doc 4 |
| `verbs_regular` | Regular present tense | Doc 5 |
| `verbs_special_stems` | Stems in -s/-ß/-z, -t/-d, -eln | Doc 5 §1–3 |
| `verbs_vowel_change` | Vowel-changing verbs | Doc 5 §4 |
| `verbs_irregular` | sein, haben, wissen | Doc 5 (+ haben, see §9) |

### 3.3 Session (the core loop)
- One exercise per screen. A thin progress bar sits on top, then the exercise, then the answer area. The on-screen keyboard is expected for typed items.
- **German character row** above the keyboard for typed German answers: `ä ö ü ß Ä Ö Ü`. Tapping inserts at the cursor.
- **Check** submits. The **feedback panel** then slides up from the bottom and shows:
  - a verdict: *Correct* / *Almost* / *Not quite*
  - the correct answer, with **character-level diff highlighting** against the learner's answer
  - the **why**: one sentence taken from the rule tag, e.g. "-ung nouns are always *die*", "stem ends in -t → du bildest"
  - a speaker button (auto-plays if the setting is on)
  - the example sentence (DE + EN), where the item has one
  - a small "**Rule**" link that opens the relevant guide card in a bottom sheet
  - **Continue**
- For self-graded flashcards (E01), the feedback area has **Again · Hard · Good · Easy** buttons, with the next interval shown under each (e.g. "10m · 1d · 3d · 8d"), computed by the scheduler.
- Wrong items come back **3–5 items later in the same session** (not immediately) until they are answered correctly once. The FSRS rating recorded is the *first* attempt's.
- "**I knew it**" override: after an objective exercise is marked wrong, the learner can mark it correct once, e.g. an accepted synonym the grader missed. Log the override.
- **End-of-session summary**: items done, accuracy, time, "new words learned", and "to watch" (items that failed). No confetti.

### 3.4 Library (reference; lookup, not study)
- **Words**: search plus filters (lesson, topic, gender, part of speech, state). Each word shows its article badge, plural, English, audio, example, the gender-rule tag, a personal mnemonic note (editable), and per-facet FSRS stats (due date, stability, lapses).
- **Tables**: the alphabet with letter names (tap to hear), the sound rules (tap to hear examples), conjugation tables with endings highlighted, and pronouns.
- **Sound lab**: a free-play minimal-pair trainer (E11, unscheduled) plus the alphabet speller.

### 3.5 Progress
- Reviews per day (last 30 days), true retention (the share of review-state first attempts answered correctly), a due forecast for the next 14 days, mastery by topic, a list of the slowest items (median response time), and a leech list. Keep charts simple: a small `CustomPainter` or `fl_chart` (free).

### 3.6 Settings
- New items per day (default 10, range 0–30)
- Maximum reviews per session (default 150)
- Desired retention (0.80–0.95, default 0.90)
- Speech: German voice picker (lists installed de-* voices), normal rate, slow rate, auto-play on reveal (on/off), "vary voices in listening drills" (on by default)
- Speaking exercises (on/off; off if no recognizer is available)
- Typing strictness: *strict* / *normal* (default) / *lenient*, see §4.6
- Gender colours (on/off; the badges always remain)
- Daily reminder (off by default; one local notification a day saying what is due, no guilt; it stops after a week without the app)
- Days a week (3–7, default 5): the weekly rhythm Today shows (R10)
- **Export backup** (JSON file through the share sheet / save dialog), **Import backup**, **Reset progress** (double confirmation)
- About / licences
- *(Added 2026-12-07.)* **Account** (sign in, sign out, delete account), **Stufe Plus** (status, limits, restore purchase), **Track** (change the track chosen in onboarding)

### 3.7 Onboarding (first run)
Top priority of the 2026-12-07 plan (VISION §6). It says how long it takes and keeps to it.
- **Account offer** at the start ("Save your progress on every device") with a clear **Continue without an account**. Offered once more after the first lesson. Sign-up follows the age rule in §1.10.
- **Questions** (one per screen, about 2 minutes): goal and track (IGCSE or the road to TestDaF), exam date if any, what the learner already knows, minutes a day, why they are learning (a fixed list).
- **A short placement check** instead of a self-rating when the learner says they know some German: a few items from the course, graded like any exercise, which mark known topics as done.
- **The result:** the track and pace are set, the first session starts, and the answers become the tutor's learner profile (only the fields `docs/TUTOR_PRIVACY.md` lists).
- No fake social proof, no countdown offers, no paywall in onboarding.

### 3.8 Accounts and sync
As designed in `docs/CLOUD_DECISION.md`: optional email or Google sign-in, sync of progress across devices, the device database as the source of truth, delete account in Settings. Accounts are needed for sync, friends and Stufe Plus, never for learning.

### 3.9 Stufe Plus: the AI tutor
- **Voice mode (main):** a spoken conversation at the learner's level about the course's topics, to practise speaking and listening. Speech is recognised on the device; replies are spoken by the device or Stufe voices.
- **Text mode:** the learner asks for a topic or a mistake to be explained.
- The tutor knows the learner profile and up to 20 most frequent mistakes. It **never changes the FSRS schedule** (like every speaking feature, R4).
- Bought in the app stores; daily and monthly limits; no free trial. Privacy and safeguards: `docs/TUTOR_PRIVACY.md`.
- The jury test account has Plus unlocked.

### 3.10 Friends (for the national round)
Learners with accounts can add friends by code and see a weekly leaderboard among friends only (R10 as amended 2026-12-07). What it ranks is still open (`docs/research/VISION_AUDIT.md`); it must reward learning, not opening the app. No public leagues.

### 3.11 Reporting a problem (for the national round)
A "Report" action on every exercise and tutor reply: the learner says what is wrong; the report reaches the review queue with the item id and `rev`. Later, trusted reporters' reports may get an AI-drafted fix as a pull request (VISION §4).

---

## 4. The learning engine (domain layer; pure Dart, fully unit-tested)

### 4.1 Core concepts
- **ContentItem**: an immutable piece of curriculum loaded from JSON: a noun, verb, phrase, letter, sound rule, minimal pair, gender rule, sequence set, and so on (full schema in §8.4).
- **Facet**: one learnable, independently schedulable aspect of a content item. **FSRS schedules facets, not items.** This one idea lets many exercise types share one schedule without the learner drowning.
- **StudyCard**: `(itemId, facet)` plus its FSRS `Card` state. It's persisted.
- **Exercise**: a concrete question generated for a StudyCard at a given moment. There are many exercise types per facet, chosen by the ladder (§4.4).
- **Attempt**: the learner's answer, its evaluation, the response time and the resulting FSRS rating. Everything is logged as `ReviewLog` rows.

### 4.2 Facets per item kind

| Item kind | Facets (unlock order) | Unlock rule |
|---|---|---|
| Noun | `meaning` (DE→EN) → `production` (EN→DE incl. article) → `gender` → `plural` → `dictation` | The next facet unlocks when the previous one reaches FSRS `Review` state. `gender` also unlocks immediately if the noun belongs to the currently studied gender-rule topic. Plural-only / singular-only nouns skip `plural` and get a single "number" check instead (E05b). |
| Verb | `meaning` → `production` (EN→DE infinitive) → `conjugation` (full table) → `form:<person>` for each **unpredictable** cell | Unpredictable cells = the du and er/sie/es cells of vowel-change verbs, all cells of sein/haben/wissen, and ihr for -t/-d stems. Regular verbs get no form facets. The table facet covers them. |
| Letter | `name` (hear the name → letter; letter → name) | Available immediately. |
| SoundRule | `rule` (grapheme → sound) | Available immediately. |
| MinimalPair | `discriminate` | Unlocks when the pair's SoundRule is in `Review`. |
| GenderRule | `apply` (predict the article of an example or transfer noun) | Unlocks after the topic guide is opened. |
| Pronoun / Register phrase | `produce` | Available immediately. |
| SequenceSet (weekdays, months, …) | `order` | Available immediately. |
| Chunk (e.g. "Ich komme aus der Schweiz") | `production` | Available immediately. |

### 4.3 New-item pacing
- The daily cap is on new **items**, not facets; the default is 10. Facets unlock by the rules above and are then scheduled; unlocked facets **don't** count against the new cap. This is deliberate: the load grows as knowledge grows.
- *(Added 2026-12-07, VISION §5.)* **New items shrink with the review load:** when many reviews are due, the daily session brings fewer new items, so a day stays at 10–15 minutes and a backlog cannot grow. The exact rule (how many new items for how many due reviews) is set and tested before the ladder ships; until then the cap and the catch-up plan in §3.1 apply.
- Within Learn → Practice topic, new items come in **sets of 5**. Each new item gets an **introduction card**: the German word with its article badge, plural, audio (auto-played), English, an example sentence DE + EN, and the rule tag, plus an optional "add a mnemonic" field. Its first retrieval attempt happens **after 2–3 other items**, never right away.

### 4.4 The ladder: which exercise type a facet gets
Choose the exercise type from the facet **and** the card's current FSRS state/stability. Where several types fit, rotate among them at random, weighted toward the less recently used type for that card (store `lastExerciseType` on the card).

| Card stage | Noun `meaning` | Noun `production` | Noun `gender` | Verb `conjugation` / `form` | Letter / Sound |
|---|---|---|---|---|---|
| Learning step 1 | E02 MC meaning | E02 MC reverse (EN → pick DE incl. article) | E04 article buttons | E15 group sort → E14 | E09 / E10 MC |
| Learning step 2+ | E01 flashcard | E03 typed | E04 | E14 typed single form | E09 typed / E10 |
| Review, stability < 21 d | E01, E08 (audio→meaning) | E03, E07 cloze | E04, E06 | E13 grid, E14, E16 | E09, E11 |
| Review, stability ≥ 21 d | E01 | E03, E07, E27 (in-sentence use) | E04 (sprint mode) | E14, E16, E27 | E11, E08 spelling dictation |

Speaking (E12) can be inserted **after** a correct answer to a noun/verb production item as an optional "Say it" step. It is never graded into FSRS (see E12).

### 4.5 Building a session
1. **Due cards** (the FSRS `due <= now`), sorted by `due` ascending, capped at the "max reviews per session" setting.
2. **New intro items** up to the remaining daily cap. In a general session, take them from the **earliest incomplete topic**, in course order, so the curriculum order is respected.
3. **Interleave (R8):** shuffle the due list so that no more than **2 consecutive exercises share the same topic** and no more than **3 share the same exercise type**. A topic practice session skips this and stays blocked by design.
4. **Sibling burying:** don't show two facets of the same item within 5 positions of each other. (If the `gender` card of *das Kind* appears, the `plural` card of *das Kind* is pushed further back.)
5. **Retry queue:** failed exercises go back in 3–5 positions later. They don't re-rate FSRS.
6. **Session end:** the queue is empty, or the learner taps "Finish" (progress already graded is kept).
7. *(Added 2026-12-07, VISION §5.)* **One daily session, reviews first:** the Home **Continue** button builds steps 1–5 with every due card from every unit learned so far first, then the next step's new items. Anki does the same by default.
8. *(Added 2026-12-07.)* **Inside a lesson:** a short warm-up first brings back two or three earlier items the lesson builds on, if they are due or nearly due; a mixed check at the end puts the new items next to a few old ones. Both are graded like any review, so the schedule stays correct.

### 4.6 Grading (evaluator rules; one pure function per answer kind, each with unit tests)
- **Normalisation:** trim, collapse internal whitespace, normalise Unicode to NFC, strip trailing punctuation for single words, and treat `’`/`'` the same.
- **Umlaut transliteration:** `ae/oe/ue/ss` in place of `ä/ö/ü/ß` → **Almost**, with the note "Use ä — tap the key row". *Strict* mode counts it as wrong.
- **Capitalisation:** a German noun typed lowercase → **Almost**, with the note "German nouns are always capitalised". Capitalisation exercises (E22) are strict. Other words: case-insensitive, except `Sie` (formal) vs `sie`, which is **always** checked when the item's meaning depends on it.
- **Typos:** for words longer than 4 characters, Damerau–Levenshtein distance 1 → **Almost** (normal mode). In lenient mode, distance ≤ 2 counts on words of 8+ characters. **Never** for the article, the plural ending or the verb ending, because those *are* the thing being learned. Rule: if the edit touches the article, the last 3 characters of a verb form, or the plural suffix region, it's **wrong**, not almost.
- **Article errors:** in noun production (E03), a correct noun with the wrong article → **Not quite**. The production card is rated `Hard` (the meaning was known), and the item's `gender` card, if unlocked, gets **due = now** so it comes up soon.
- **Multiple accepted answers:** every item has `acceptedAnswers` (German) and `englishAlternatives` (English). For backen, both `du bäckst` and `du backst` are accepted.
- **FSRS rating mapping:**

| Evaluation | Rating |
|---|---|
| Wrong / not quite | `Rating.again` |
| Almost (typo, transliteration, capitalisation) or correct after pressing "hint"/"slow audio" twice | `Rating.hard` |
| Correct | `Rating.good` |
| Self-graded (E01) | whichever button the learner presses |

  Never auto-assign `easy`; only self-grading may produce it.
- **Distractors for multiple choice (MC):** always from the **same item kind and topic**, preferring items the learner has already seen. For article MC, always offer all three articles. For meaning MC, don't use items whose English overlaps the answer's English. For plural MC, generate distractors by applying the *other* plural patterns to the singular (e.g. for *Buch*: *Buche, Buchen, Buchs*). These must never be real forms of that word.

### 4.7 Leeches
A card with **4 or more lapses** is a leech. When it lapses the 4th time, show a one-off "**Make it stick**" sheet that:
- shows the item's rule tag and any related minimal pair
- asks the learner to write a short mnemonic, stored on the item and shown in all future feedback for it
- offers "**Suspend for now**", which excludes the card until it's unsuspended in the Library

Leeches appear under Today → Weak spots and on Progress.

### 4.8 FSRS integration details
- Use the `fsrs` package (pub.dev, **^2.0.1**, MIT). Its API: `Scheduler(desiredRetention:, learningSteps:, relearningSteps:, maximumInterval:, enableFuzzing:)`, `scheduler.reviewCard(card, rating)` returns `(card:, reviewLog:)`, `scheduler.getCardRetrievability(card)`, and `toMap()` / `fromMap()` on Card, ReviewLog and Scheduler. **It works in UTC only**, so always pass `DateTime.now().toUtc()`.
- Learning steps: `[1 min, 10 min]`. Relearning: `[10 min]`. Maximum interval: 365 days (this is a course app, and yearly refreshers are enough). Fuzzing on.
- Wrap the package behind a domain interface, `SpacedRepetitionScheduler`, so it can be swapped and so the domain stays free of package types. The data layer holds the adapter. Persist each Card as columns (due, stability, difficulty, state, step, lastReview), not only as a JSON blob, so SQL can query due items.
- "**Preview intervals**" for the E01 buttons: call `reviewCard` on a *copy* for each rating and show the resulting `due - now`, formatted as `10m`, `1d`, `3d`, `2w`, `3mo`.

### 4.9 Response-time tracking
Store `responseMs` per attempt, measured from the exercise becoming visible to Check being pressed, and **excluding audio playback time before the first interaction**. It powers "slowest items" and the session time estimate. It is **never** used to penalise.

---

## 5. Exercise catalogue

Every exercise is:
- a `sealed class Exercise` subtype in the domain layer, generated from content by an `ExerciseGenerator`
- graded by an `AnswerEvaluator`
- rendered by exactly one widget, chosen with an exhaustive `switch` in the presentation layer

Each exercise has a **single, stated learning purpose**. If an exercise doesn't serve its purpose better than a flashcard would, it doesn't exist. Keep every one visually simple: a prompt, one interaction, then feedback.

Format of each entry: **Purpose · Prompt → Response · Grading · Facets · Notes**.

### Vocabulary core

**E01 — Flashcard (self-graded)**
- **Purpose:** the classic retrieval of meaning (R1, R2). This is the base flashcard feature the learner explicitly asked for.
- **Prompt → response:** the front shows the German word with its article badge (nouns) or infinitive (verbs), and audio plays automatically. The learner **thinks of the answer** and taps "Show". The back shows the English, the plural, the example sentence DE + EN, the rule tag and the mnemonic.
- **Grading:** Again / Hard / Good / Easy, with interval previews.
- **Facets:** `meaning` (and optionally production in reverse mode, EN → DE, for self-study decks the learner creates; see §6.6).
- **Notes:** swipe gestures are optional (left = Again, right = Good), but the buttons must always be there.

**E02 — Multiple-choice meaning (stepping stone)**
- **Purpose:** a low-effort first retrieval that builds the link before recall (R5).
- **Prompt → response:** German word + audio → pick 1 of 4 English meanings. *Reverse mode:* English → pick 1 of 4 German forms, **each shown with its article**. The distractors differ in article and noun to train both at once (e.g. "the child": *das Kind / der Kind / die Kinder / das Bild*). Distractors are either **real lesson words**, or the right noun with a **wrong article or number**. Never invent nonsense words.
- **Grading:** objective.
- **Facets:** `meaning`, `production` (learning step 1 only).

**E03 — Typed production (EN → DE)**
- **Purpose:** productive recall of the full form: article, capitalised noun, correct spelling (R5).
- **Prompt → response:** the English meaning, plus a category hint when the English is ambiguous (e.g. "(the) exercise — school/grammar") → type `der/die/das + Noun`, or the infinitive for verbs.
- **Grading:** as in §4.6, including the article rule and the umlaut row.
- **Facets:** `production`.
- **Notes:** a hint button reveals the first letter plus the letter count (`d__ K___`). Using it caps the rating at `hard`.

**E04 — Article sprint (der / die / das)**
- **Purpose:** automatic gender recall. The article must become reflexive, not something worked out each time.
- **Prompt → response:** the noun without its article, plus the English in small text → three big buttons **der · die · das**, colour- and shape-coded. There is no plural button: plural-only nouns (die Eltern, die Ferien, die Leute) are always *die*, and feedback notes "plural only".
- **Grading:** objective. The feedback shows the rule tag if the noun follows a rule, or "No rule — just learn it" plus the mnemonic field.
- **Facets:** `gender`.
- **Notes:** *sprint mode* (stability ≥ 21 d) chains 10 gender cards back to back. It's still self-paced: no timer. It only shows the median response time at the end.

**E05 — Plural forge**
- **Purpose:** learn each noun's plural, a separate memory load that lesson 3 explicitly says to memorise.
- **Prompt → response:** `das Buch` → type the plural `die Bücher`. Typing the article is optional (it's always *die*). If it's typed, it must be *die*.
- **Grading:** strict on the umlaut and ending.
- **Facets:** `plural`.
- **Notes:** after the answer, show the **plural pattern chip**: one of `-e`, `¨-e`, `-er`, `¨-er`, `-(e)n`, `-nen`, `-s`, `–` (no change), `¨` (umlaut only), `irregular`. Also show 2–3 other lesson nouns with the same pattern, so patterns emerge on their own.
  - **E05b "Number check":** for singular-only or plural-only nouns, ask "Does *das Obst* have a plural?" → *Singular only* / *Plural only* / *Has both*.

**E06 — Gender-rule detective (transfer)**
- **Purpose:** apply the rules in Doc 3 to predict gender, **including for new words**, and learn the exceptions (R6).
- **Prompt → response:** a noun with its suffix highlighted (e.g. *Gesund**heit***), plus the English → pick the article. Afterwards, feedback names the rule (e.g. "-heit → die").
- **Item pool:**
  - (a) lesson nouns tagged with a rule
  - (b) **transfer nouns**: extra, unscheduled nouns that follow the same rule and that the learner has never seen (§9.5.9). They test whether the rule itself is known.
  - (c) **exception traps**, weighted to about 25%: *das Quadrat* (-at is usually der), *der Apfel / der Pfirsich* (fruits are usually die), *die Nacht / die Woche* (time words are usually der), *das Bier* (alcohol is usually der), *die Brise* (winds are usually der), *die Antarktis* (continents are usually das), *der Junge / der Löwe / der Name / der Käse* (-e nouns are usually die), *der Reichtum* (-tum is usually das), *die Schweiz / die Türkei* (countries are usually das)
- **Grading:** objective.
- **Facets:** `GenderRule.apply`, one card per rule. Answering a transfer noun grades the rule's card.

**E07 — Cloze in context**
- **Purpose:** retrieve the form inside a real sentence, not only in isolation.
- **Prompt → response:** an example sentence from the content with a gap, plus the English sentence below it → type the missing word(s).
  - For nouns, the gap includes the article when the sentence uses the definite article: "___ ___ fliegt auf einem Besen." → *Die Hexe*. Only gap nouns whose article in that sentence is nominative *der/die/das*, or that have no article. Never gap words in dative or accusative forms.
  - For verbs: "Du ___ (lesen) ein Buch." → *liest*.
- **Grading:** objective, as in §4.6.
- **Facets:** noun `production`, verb `form:*` / `conjugation`.
- **Notes:** content items carry a `clozeSafe: true|false` flag per sentence, so the generator never produces an unfair gap (§8.4).

**E08 — Dictation (listen → type)**
- **Purpose:** link sound to spelling, and train listening. This matters especially here, because German spelling is quite regular and lesson 2 is entirely about grapheme–sound rules.
- **Prompt → response:** audio only, with a replay button and a 🐢 slow button → type the word (later stages: the short example sentence).
- **Grading:** character diff. Sentence mode is word-level: each word is marked right, almost or wrong.
- **Facets:** noun `dictation`, `meaning` (audio → pick the meaning, a variant at stability < 21 d).
- **Notes:** *Spelling-dictation variant (Buchstabieren):* the audio spells a word letter by letter using German letter names (e.g. "Ha – A – U – Ess") → type the word. This trains letter names (lesson 1) in the real-world way: spelling your name or address on the phone.

### Alphabet & sounds

**E09 — Letter names**
- **Purpose:** know the German names of all 30 letters (26 + Ä Ö Ü ß).
- **Modes:**
  - (a) hear a letter name → type the letter
  - (b) see a letter → pick which of 3 audio buttons says its name. The distractors are the confusable ones: E/I, A/R (for English speakers), G/J, V/F/W, Y/Ü, Z/C.
  - (c) see a letter → say its name (E12-style STT, practice only)
- **Facets:** `Letter.name`.

**E10 — Sound-rule quiz**
- **Purpose:** know how each spelling is pronounced (the Doc 2 table).
- **Prompt → response:** a lesson word with the target grapheme highlighted (e.g. *Ta**g***, ***sp**rechen*, ***V**ater*, *Informa**tion***) → pick the sound from 2–4 options. Each option shows an IPA symbol, a plain-English hint (e.g. "[k] like *k* in *kit*") and a ▶ button that plays a *different* example word with that sound.
- **Sub-mode "Long or short?":** a word with its vowel highlighted → *long* / *short*. The feedback names the cue:
  - double consonant → short (Komma)
  - vowel + h / double vowel / ie → long (Zahl, Tee, sieben)
  - single consonant → usually long (Koma)
- **Facets:** `SoundRule.rule`.

**E11 — Minimal-pair discrimination (HVPT)**
- **Purpose:** hear contrasts that don't exist or behave differently in English and Bulgarian (R7). Examples: ü/u, ö/o, long/short vowels, ie/ei, ich-sound/ach-sound, v→f / w→v.
- **Prompt → response:** one word from a pair is played → pick which spelling was heard (2 buttons). **Each trial uses a random installed German voice and a rate in {0.40, 0.50, 0.55}** (flutter_tts scale). A replay button is available.
- **Grading:** objective.
- **Facets:** `MinimalPair.discriminate`, one card per pair.
- **Notes:** also available unscheduled in the Library's Sound lab: 20 trials drawn from all pairs, with a final accuracy per contrast. If only **one** German voice is installed, say so once ("Install more voices for better training") and vary the rate only.

**E12 — Say it (speech recognition, practice only)**
- **Purpose:** retrieval-first speaking (R4) with an intelligibility check.
- **Prompt → response:** show the English (production mode) or the German text (read-aloud mode) → the learner taps 🎤 and speaks → the phone's German recogniser transcribes (on-device first, then with that requirement dropped; DECISIONS 2026-12-14) → compare the normalised transcript with the accepted answers (ignoring case and punctuation) → show ✅ "Understood as: …" or ❌ "Heard: …". The model audio then plays automatically, **after** the attempt, never before.
- **Grading:** **not fed into FSRS.** Speech recognisers are too noisy to be trusted with a schedule. Log the result for stats only.
- **Where it appears:** as an optional "Say it" step after correct production answers (setting on) and in the Sound lab.
- **Notes:** say honestly in the UI that this checks *intelligibility to a recogniser*, not native-like pronunciation.

### Verbs & grammar

**E13 — Conjugation grid**
- **Purpose:** produce the whole paradigm and see the ending pattern (R9).
- **Prompt → response:** the infinitive plus its English, and a 6-row grid (ich · du · er/sie/es · wir · ihr · sie/Sie) → type every form. Tab/Enter moves to the next cell.
- **Grading:** per cell. After checking, the endings are coloured: the stem is neutral, the ending is highlighted, and changed stem vowels (ä, i, ie, äu) are highlighted in a second colour. Cells the learner got wrong are named in the feedback, e.g. "du **i**sst — e→i in du/er forms; stem in -ss: only -t added".
- **Facets:** verb `conjugation`. The card is rated by the worst cell: any wrong cell → `again`, any "almost" → `hard`.

**E14 — Quick conjugate**
- **Purpose:** fast, interleaved retrieval of single forms (R8, R9).
- **Prompt → response:** `du + lesen` → type `liest`. Typing the pronoun is optional; if typed, it's accepted.
- **Grading:** strict on the ending and stem vowel.
- **Facets:** `form:<person>` and `conjugation`. For regular verbs, choose a random person.
- **Notes:** in scheduled sessions these naturally interleave across verb groups. That is the point.

**E15 — Verb group sort**
- **Purpose:** decide which rule applies *before* producing. This is the step learners skip, and then they write *du heißst* or *er fahrt*.
- **Prompt → response:** the infinitive → pick its pattern:
  - **Regular**
  - **Stem ends in -s/-ß/-z** (du only adds -t)
  - **Stem ends in -t/-d/consonant+n** (adds -e-)
  - **-eln verb** (ich …le)
  - **a→ä**
  - **e→i**
  - **e→ie**
  - **Irregular**
  
  Then immediately ask the one form that the rule changes (E14).
- **Facets:** attached to the verb's `conjugation` card (learning step 1).

**E16 — Spot the error**
- **Purpose:** noticing, so the learner can monitor their own writing.
- **Prompt → response:** a sentence where one form is either correct or wrong, taken from a curated **error bank** (§9.7.6). Examples: *Du heißst Anna.* (wrong → heißt), *Er fahrt nach Berlin.* (wrong → fährt), *Ihr bildt Sätze.* (wrong → bildet), *Ich sammle Bilder.* (correct). The learner either taps the wrong word or taps **"All correct"**. If they tapped a word, they then type the correction.
- **Grading:** both the detection and the fix must be right for `good`.
- **Facets:** verb `form:*` / `conjugation`, noun `gender` (article errors such as *Das Mond scheint.*).

**E17 — Pronoun swap**
- **Purpose:** link noun gender to the 3rd-person pronoun (der→er, die→sie, das→es) and learn the pronoun system.
- **Prompt → response:** a sentence with a noun-phrase subject → type the pronoun that replaces it. Examples:
  - *Der Computer ist neu.* → **Er** ist neu.
  - *Die Uhr ist kaputt.* → **Sie**
  - *Das Mädchen…*: not in the lesson, don't use it
  - *Das Kind spielt.* → **Es**
  - *Max und ich lernen.* → **Wir**
  - *Du und Anna tanzt.* → **Ihr**
  - *Frau und Herr Schumacher kommen.* → **Sie**
  
  Things (*der Tisch* → *er*) are included deliberately, because English speakers say "it".
- **Grading:** case-sensitive for the sentence-initial capital. The feedback explains the gender → pronoun link.
- **Facets:** `Pronoun.produce`, plus it touches the noun's `gender` card: a correct answer here is logged but doesn't re-rate gender. Only E04/E06 rate gender.

**E18 — Who could it be?**
- **Purpose:** read verb endings for the subject. It also clears up the *sie / Sie / sie* ambiguity.
- **Prompt → response:** a bare verb form (e.g. *spielt*) → select **all** possible subjects from `ich du er sie(she) es wir ihr sie(they) Sie(formal)`. For *spielt*: er, sie(she), es, ihr. **Variant:** a sentence plus context (*"Sie kommen aus Sofia." — talking to your teacher*) → pick the meaning: she / they / you (formal).
- **Grading:** exact set match; partial → `hard`.
- **Facets:** verb `conjugation` (bonus review, doesn't reschedule) or the pronoun items.

**E19 — du or Sie?**
- **Purpose:** choose the register and produce the matching form (Doc 4).
- **Modes:**
  - (a) Situation card, e.g. "You meet your friend's grandmother" / "A classmate" / "A shop assistant" / "Your little cousin" / "Two police officers" → choose **du / ihr / Sie**.
  - (b) Transform informal ↔ formal: *Wie heißt du?* → *Wie heißen Sie?*; *Tschüs!* → *Auf Wiedersehen!*; *Wie geht es dir?* → *Wie geht es Ihnen?*; *Woher kommst du?* → *Woher kommen Sie?*; *Hallo, Max!* → *Guten Tag, Herr Weber!*
  - (c) Order the answers to "Wie geht's?" from best to worst: *Sehr gut, danke! › Gut, danke! › Auch gut! › Es geht. › Nicht so gut.*
- **Facets:** `Register.produce` per phrase pair, and the sequence set `how_are_you_scale`.

**E20 — Sequences & time**
- **Purpose:** weekdays, months, seasons and times of day as ordered systems, not isolated words.
- **Modes:**
  - (a) Drag to order (weekdays, months, seasons, times of day). This is fine here, because order *is* the knowledge.
  - (b) "What comes after **Mittwoch**?" → type **Donnerstag** (with or without the article; if given, it must be *der*).
  - (c) A clock time → type the part of day with its article. Use the course's time bands:

    | Time | Part of day |
    |---|---|
    | 06–10 | der Morgen |
    | 10–12 | der Vormittag |
    | 12–14 | der Mittag |
    | 14–18 | der Nachmittag |
    | 18–22 | der Abend |
    | 22–06 | die Nacht |

    For example, **15:30** → *der Nachmittag*.
- **Facets:** `SequenceSet.order` for (a); the nouns' `production` for (b) and (c).

**E21 — Compass**
- **Purpose:** the 8 compass directions and their shared *der*.
- **Prompt → response:** a simple compass rose with 8 tap targets. Given *der Südwesten* → tap SW. Reverse: a highlighted point → type *der Nordosten*.
- **Grading:** objective.
- **Facets:** the direction nouns' `production` / `meaning`.
- **Notes:** a single `CustomPainter`, drawn flat. No 3D, no animation beyond a highlight.

**E22 — Capitalisation fix**
- **Purpose:** German capitalises all nouns (Doc 3, rule 1). This trains noticing it in text.
- **Prompt → response:** a short sentence in all lowercase, e.g. *der vogel sitzt auf dem roten dach.* → tap every word that needs a capital (nouns and the first word). The learner taps the words; nothing is typed.
- **Grading:** exact set match.
- **Facets:** attached to the `nouns_basics` topic's rule card (a GenderRule-type rule item with id `rule_capitalisation`).

**E23 — Nominalise**
- **Purpose:** verbs and adjectives used as nouns become *das* + a capital letter (Doc 3, DAS §3).
- **Prompt → response:** *lesen* → type **das Lesen**; *gut* → **das Gute**; *schön* → **das Schöne**.
- **Facets:** rule card `rule_das_nominalised`. Uses the lesson's pairs plus transfer verbs from lesson vocabulary (*spielen, lernen, essen, singen, schwimmen, tanzen, reisen*).

**E24 — Animal families**
- **Purpose:** the male / female / young forms, each with its article. The young are always *das* (Doc 3, DAS §4).
- **Prompt → response:** a 4-cell card: an umbrella word (*das Pferd*) plus male / female / young slots → type the three nouns with articles. Expected: *der Hengst, die Stute, das Fohlen*.
- **Grading:** per cell.
- **Facets:** the component nouns' `production`.

**E25 — Country chunks**
- **Purpose:** "Where are you from?" answers, including the countries that take an article. These are fixed chunks, learned whole; the dative isn't taught yet.
- **Prompt → response:** "I'm from Switzerland." → type *Ich komme aus der Schweiz.*
- **Grading:** objective, sentence level.
- **Facets:** `Chunk.production`.
- **Notes:** the feedback explains that most countries take no article (*aus Deutschland, aus Bulgarien*), while a few do: *aus der Schweiz, aus der Türkei, aus den USA, aus den Niederlanden, aus dem Iran, aus dem Irak*. Tell the learner the article *changes* after *aus* and that the reason comes in a later lesson; for now, learn the chunk.

**E26 — Sentence builder (scaffold only)**
- **Purpose:** first contact with verb-second word order (Doc 3 note: *"sind" always in 2nd position*), before free typing.
- **Prompt → response:** English sentence → arrange 4–7 German word tiles.
- **Grading:** exact order. Accept alternative V2 orders listed in the content, e.g. *Heute spielt das Kind im Park* and *Das Kind spielt heute im Park*.
- **Facets:** none directly. It is used **only** in Practice-topic sessions for `verbs_regular`, and **must be followed by E27 for the same sentence** in the same session.

**E27 — Translate the sentence (EN → DE, typed)**
- **Purpose:** the top of the ladder: free production of a short sentence combining pronoun + conjugated verb + lesson nouns.
- **Prompt → response:** "We live in Sofia." → type *Wir wohnen in Sofia.*
- **Grading:** normalise, then compare against the `accepted` list for the sentence. On a mismatch, run a word-level diff and name the first wrong token's category if it can be detected (verb ending, article, capitalisation, word order).
- **Facets:** verb `form:*` / `conjugation` or noun `production` at stability ≥ 21 d.
- **Content:** only sentences from §9.7.5. Never generate free sentences at runtime.

### 5.1 Topic → exercise matrix (what each topic is practised with)

| Topic | Primary exercises | Secondary |
|---|---|---|
| alphabet | E09 (all modes), E08 spelling-dictation | E12 (say letter names) |
| alphabet_words / sound_words (all nouns) | E01, E02, E03, E04, E05, E07, E08 | E06, E12, E22 |
| sounds | E10, E11 | E08, E12 |
| nouns_basics | Guide + E04, E05/E05b, E22 | E06 |
| gender_der / gender_die / gender_das | E06, E04 | E03, E23, E24 |
| calendar | E20, E03, E04 | E07 |
| compass_weather | E21, E04, E06 (winds/precipitation rule + *die Brise* trap) | E03 |
| countries | E25, E06 (countries rule + traps) | E04 |
| pronouns | E17, E18 | E19 |
| du_sie | E19 (all modes) | E18 variant |
| verbs_regular | E13, E14, E26→E27 | E07, E16 |
| verbs_special_stems | E15, E14, E13, E16 | E27 |
| verbs_vowel_change | E15, E14, E13, E16 | E07, E27 |
| verbs_irregular | E13, E14 | E27, E18 |

### 5.2 Exercise-quality checklist (apply to every exercise)
- [ ] It asks for **retrieval** (or discrimination), not recognition only, from learning step 2 onward.
- [ ] The feedback shows the correct form, the **reason**, and audio.
- [ ] It works with the screen reader (TalkBack): every button has a semantic label, and gender badges are announced as "masculine, der".
- [ ] It works on a 360-dp-wide phone in portrait **and** with the keyboard open (no overflow; the answer field stays visible).
- [ ] No German string is hard-coded. Everything comes from content.
- [ ] It has a generator unit test, an evaluator unit test, and a widget test for render + submit.

---

## 6. Architecture

Follow `~/.claude/skills/flutter-bloc/SKILL.md`: feature-first, three layers, dependencies pointing inward, a sealed `Result<T>` at repository boundaries, and Cubit/Bloc states as immutable sealed classes with `Equatable`. The details below are specific to this app. Where they conflict with the skill, **this brief wins** and you record the conflict in `docs/DECISIONS.md`.

### 6.1 Packages
Add these with `flutter pub add` so you get the latest versions compatible with the installed Flutter. Don't hand-pin guessed versions. Run `flutter --version` first and note it in `docs/DECISIONS.md`.

- **Runtime:** `flutter_bloc`, `bloc`, `equatable`, `get_it`, `go_router`, `drift`, `drift_flutter`, `path_provider`, `path`, `fsrs` (^2.0.1), `flutter_tts`, `speech_to_text`, `share_plus`, `file_picker`, `flutter_local_notifications` (reminder only), `collection`, `intl`, `uuid`
- **Optional:** `fl_chart` for Progress charts. A small hand-written `CustomPainter` is also fine.
- **Dev:** `build_runner`, `drift_dev`, `bloc_test`, `mocktail`, `very_good_analysis` (or `flutter_lints` plus the stricter rules below)
- **Don't use:** `google_fonts` (the fonts are bundled), `freezed` (sealed classes + Equatable are enough; keep code generation to drift only), `dartz`/`fpdart` (use the skill's `Result`), any Firebase SDK or any cloud SDK other than `supabase_flutter`. *(Amended 2026-10-23, `docs/CLOUD_DECISION.md`: `supabase_flutter` is allowed from phase C2.)*

`analysis_options.yaml`: strict-casts, strict-inference, strict-raw-types; `prefer_const_constructors`, `require_trailing_commas`, `always_declare_return_types`, `avoid_dynamic_calls`, `unawaited_futures`. `flutter analyze` MUST report **0 issues** at every milestone.

### 6.2 Folder structure

```
lib/
  main.dart                      # bootstrap: DI, DB open, content load, runApp
  app/
    app.dart                     # MaterialApp.router, theme, BlocProviders for app-wide cubits
    router.dart                  # go_router: StatefulShellRoute for the 4 tabs
    di.dart                      # get_it registrations, grouped per feature
  core/
    result/result.dart           # sealed Result<T> { Ok, Err } + Failure hierarchy
    text/normalize.dart          # NFC, whitespace, transliteration detection
    text/diff.dart               # char-level + word-level diff (pure Dart)
    text/damerau_levenshtein.dart
    time/clock.dart              # abstract Clock { DateTime nowUtc(); } → injectable for tests
    random/rng.dart              # seeded Random wrapper → deterministic tests
    theme/                       # tokens (ThemeExtension), typography, gender colours, app_theme.dart
    widgets/                     # GenderBadge, SpeakerButton, UmlautKeyRow, DiffText, FeedbackPanel, EmptyState
    l10n/                        # English UI strings in one place (ARB via flutter gen-l10n)
  features/
    content/                     # curriculum: loading + querying
      domain/ entities/ (Lesson, Topic, ContentItem sealed + subtypes, GenderRule, SoundRule, …)
              repositories/content_repository.dart
              usecases/ (GetCourse, GetTopic, GetItem, SearchItems)
      data/   datasources/asset_content_datasource.dart   # reads assets/content/**.json
              models/ (*.fromJson → entity; DTOs never leave data/)
              repositories/content_repository_impl.dart
    srs/                         # facets, study cards, scheduling
      domain/ entities/ (Facet sealed, StudyCard, CardState, Rating, ReviewRecord)
              services/spaced_repetition_scheduler.dart  # abstract; no fsrs import here
              services/facet_unlocker.dart               # pure unlock rules (§4.2)
              repositories/study_repository.dart
              usecases/ (GetDueCards, RecordReview, PreviewIntervals, UnlockFacets, GetLeeches, SuspendCard)
      data/   fsrs_scheduler_adapter.dart                # the ONLY file importing package:fsrs
              study_repository_impl.dart (drift)
    practice/                    # session engine + all exercises
      domain/ entities/exercise.dart   # sealed class Exercise + 27 subtypes
              entities/evaluation.dart # sealed Evaluation { Correct, Almost(reason), Wrong(expected, diff, reason) }
              generators/ (one per exercise type) + exercise_picker.dart (§4.4 ladder)
              evaluators/ (typed_answer_evaluator, choice_evaluator, set_evaluator, grid_evaluator, order_evaluator)
              services/session_builder.dart   # §4.5 (interleave, bury siblings, cap)
              services/distractor_service.dart
              usecases/ (BuildSession, SubmitAnswer, OverrideAnswer, FinishSession)
      presentation/
              bloc/session_bloc.dart (+ events/states)   # event-driven: Started, AnswerSubmitted, Continued, Overridden, Finished
              pages/session_page.dart, session_summary_page.dart
              exercises/ (one widget per Exercise subtype) + exercise_view.dart (exhaustive switch)
    speech/                      # TTS + STT behind domain interfaces
      domain/ services/text_to_speech.dart, speech_recognizer.dart
      data/   flutter_tts_service.dart, speech_to_text_service.dart
      presentation/ cubit/speech_availability_cubit.dart
    today/  presentation/ (TodayCubit, TodayPage)
    learn/  presentation/ (CourseCubit, TopicCubit, GuideCubit, pages)
    library/presentation/ (WordListCubit with search/filter, WordDetailPage, TablesPage, SoundLabPage)
    progress/ domain/usecases (ComputeStats) + presentation
    settings/ domain (Settings entity, SettingsRepository) + data (drift key-value table) + presentation
    backup/  domain (ExportBackup, ImportBackup) + data (JSON serialiser, versioned)
  db/
    app_database.dart            # drift database + tables + migrations
assets/
  content/
    course.json                  # lesson + topic index and order
    lesson01/ alphabet.json, sounds.json, nouns.json, verbs.json, phrases.json,
              gender_rules.json, minimal_pairs.json, sequences.json, sentences.json,
              error_bank.json, transfer_nouns.json, guides.json
  fonts/ …
test/  (mirrors lib/)  +  test/content/content_integrity_test.dart
integration_test/ app_smoke_test.dart
docs/  DECISIONS.md, RESEARCH.md, CONTENT_GUIDE.md (how to add a lesson), HANDOFF.md
```

### 6.3 Key domain types (the shapes are fixed; the details are up to you)

```dart
// core/result/result.dart — per flutter-bloc skill
sealed class Result<T> { const Result(); }
final class Ok<T> extends Result<T> { const Ok(this.value); final T value; }
final class Err<T> extends Result<T> { const Err(this.failure); final Failure failure; }
sealed class Failure { const Failure(this.message); final String message; }
final class ContentFailure extends Failure { const ContentFailure(super.message); }
final class StorageFailure extends Failure { const StorageFailure(super.message); }
final class SpeechFailure extends Failure { const SpeechFailure(super.message); }

// features/content/domain/entities
enum Gender { masculine, feminine, neuter }           // article: der/die/das via extension
enum NounNumber { both, singularOnly, pluralOnly }
enum PluralPattern { e, umlautE, er, umlautEr, en, nen, s, none, umlautOnly, irregular, notApplicable }
enum Person { ich, du, erSieEs, wir, ihr, sieSie }
enum VerbGroup { regular, sibilantStem, dentalStem, elnStem, aToAe, eToI, eToIe, irregular }

sealed class ContentItem extends Equatable {
  const ContentItem({required this.id, required this.topicIds, required this.english});
  final String id;               // stable, kebab-case, never reused: 'noun-kind', 'verb-lesen'
  final List<String> topicIds;
  final String english;
}
final class Noun extends ContentItem { /* lemma, gender, plural?, pluralPattern, number,
   englishAlternatives, examples[], ruleIds[], isTransferOnly, notes? */ }
final class Verb extends ContentItem { /* infinitive, group, present: Map<Person,List<String>>
   (list = accepted variants, first = canonical), principalParts?, examples[] */ }
final class Word extends ContentItem { /* german, pos: adjective|adverb|number|pronoun|function|interjection,
   englishAlternatives, examples[] — facets: meaning + production only */ }
final class Letter extends ContentItem { /* glyph, spokenName, ipa */ }
final class SoundRule extends ContentItem { /* graphemes[], position, ipa, hint, exampleWordIds[], exampleWords[] */ }
final class MinimalPair extends ContentItem { /* a, b, contrast, soundRuleId, aIsLessonWord, bIsLessonWord */ }
final class GenderRule extends ContentItem { /* gender, description, pattern?, exampleNounIds[], exceptionNounIds[] */ }
final class Phrase extends ContentItem { /* german, register: informal|formal|neutral, pairId? */ }
final class Chunk extends ContentItem { /* german, accepted[] */ }
final class SequenceSet extends ContentItem { /* orderedItemIds[] or orderedStrings[] */ }
final class PronounItem extends ContentItem { /* pronoun, person, meaning */ }
final class ExampleSentence extends Equatable { /* de, en, clozeTargets[] (only safe gaps) */ }

// features/srs/domain
sealed class Facet extends Equatable { const Facet(); String get key; }
// NounMeaning, NounProduction, NounGender, NounPlural, NounNumberCheck, NounDictation,
// VerbMeaning, VerbProduction, VerbConjugation, VerbForm(Person), LetterName, SoundRuleFacet,
// PairDiscrimination, RuleApply, PhraseProduce, ChunkProduce, SequenceOrder
enum CardState { learning, review, relearning }
enum Rating { again, hard, good, easy }
final class StudyCard extends Equatable { /* id, itemId, facet, state, due (UTC), stability,
   difficulty, step, lastReview, lapses, reps, suspended, lastExerciseType, mnemonic? (on item level) */ }

abstract interface class SpacedRepetitionScheduler {
  StudyCard newCard(String itemId, Facet facet, DateTime nowUtc);
  ({StudyCard card, ReviewRecord record}) review(StudyCard card, Rating rating, DateTime nowUtc);
  Map<Rating, Duration> previewIntervals(StudyCard card, DateTime nowUtc);
  double retrievability(StudyCard card, DateTime nowUtc);
}

// features/practice/domain
sealed class Exercise extends Equatable { const Exercise({required this.card}); final StudyCard card; }
// final class FlashcardExercise, MeaningChoiceExercise, TypedProductionExercise, ArticleExercise,
// PluralExercise, NumberCheckExercise, GenderRuleExercise, ClozeExercise, DictationExercise,
// SpellingDictationExercise, LetterNameExercise, SoundRuleExercise, VowelLengthExercise,
// MinimalPairExercise, SayItExercise, ConjugationGridExercise, QuickConjugateExercise,
// VerbGroupSortExercise, SpotErrorExercise, PronounSwapExercise, WhoCouldItBeExercise,
// RegisterExercise, SequenceExercise, CompassExercise, CapitalisationExercise,
// NominaliseExercise, AnimalFamilyExercise, CountryChunkExercise, SentenceBuilderExercise,
// TranslateSentenceExercise
sealed class Evaluation extends Equatable { const Evaluation(); }
final class Correct extends Evaluation { const Correct(); }
final class Almost extends Evaluation { const Almost({required this.expected, required this.reason, required this.diff}); /* … */ }
final class Wrong extends Evaluation { const Wrong({required this.expected, required this.reason, required this.diff}); /* … */ }
```

**Rules:**
- Generators and evaluators are **pure functions** of `(content, card, rng, settings)`. No Flutter imports in `domain/`, no `DateTime.now()` (use `Clock`), no `Random()` (use `Rng`).
- `SessionBloc` is **event-driven** (`Bloc`, not `Cubit`), because the order of events matters (submit → feedback → continue → next). Use `transformer: sequential()` from `bloc_concurrency` (add it) for `AnswerSubmitted`, so a double-tap on Check can't grade twice.
- Everything else (Today, Topic, WordList, Settings, Progress, SpeechAvailability) uses `Cubit`.
- `ExerciseView` is a single exhaustive `switch (exercise) { FlashcardExercise() => …, … }`. Adding a new exercise type must be a compile error until it's rendered.

### 6.4 Persistence (drift)
Tables (use drift's `DateTimeColumn`, stored as UTC; add `schemaVersion` + a `MigrationStrategy` from day 1):
- `study_cards`: id (text PK = `"$itemId|${facet.key}"`), item_id, facet_key, state, due, stability, difficulty, step, last_review, lapses, reps, suspended, last_exercise_type. Index on `(suspended, due)`.
- `review_logs`: id, card_id, rating, exercise_type, evaluation (correct/almost/wrong/override), response_ms, reviewed_at, session_id.
- `item_notes`: item_id PK, mnemonic, updated_at.
- `sessions`: id, started_at, ended_at, kind (general/topic/quick/soundlab), items_done, correct_first_try.
- `speech_attempts`: id, item_id, transcript, matched, at (stats only).
- `settings`: key PK, value (JSON-encoded).
- `topic_progress`: topic_id PK, guide_opened_at, intro_completed_at.

The content is **never** stored in SQLite. It's read-only JSON loaded into memory at startup (it's small: under 1 MB). Cards refer to content by `itemId`. On startup, **orphan detection** runs: cards whose item has disappeared from the content are suspended, not deleted, and logged.

### 6.5 Backup format
`stufe-backup-YYYYMMDD-HHMM.json` = `{ "format": "stufe-backup", "version": 1, "exportedAt": ISO-UTC, "contentVersion": "…", "cards": [...], "reviewLogs": [...], "notes": [...], "sessions": [...], "settings": {...}, "topicProgress": [...] }`.
- Import validates the format and version first, shows a summary ("312 cards, 4,210 reviews — replace current progress?"), and only after confirmation replaces everything inside one transaction.
- Export goes through `share_plus` (the user can save it to Files/Drive, their choice) and through a "Save to device" option with `file_picker` `saveFile`.

### 6.6 User-made cards (Milestone 7, small)
In the Library, "**＋ My card**" lets the learner add a noun (article, singular, plural, English, optional example) or a free front/back flashcard. These are stored in a drift table `user_items` and mapped to `Noun` / a `FreeCard` content subtype with `topicIds: ['my_cards']`. They get the same facets and exercises as course nouns; free cards get E01 only. This lets Yavor keep adding German from later classes before proper lesson packs exist.

---

## 7. Audio: TTS and STT (free, on-device)

*(Note 2026-12-07.)* The details below were written for Android. On iOS and the web the same domain interfaces (§7.3) get platform implementations: the system voices and recognizer on iOS, the browser's speech APIs or none on the web (speaking then degrades as with no recognizer). The bundled Stufe voices work everywhere.

### 7.1 Text-to-speech (`flutter_tts`)
- On startup, `SpeechAvailabilityCubit` checks: `await tts.isLanguageAvailable('de-DE')` and `getVoices`, filtered to `locale` starting with `de`.
- If German isn't available, show the banner: *"German voice not installed. Open Settings → System → Languages → Text-to-speech → Google Speech Services → Install voice data → German."* Include a button that tries to open the TTS settings via an Android intent (`com.android.settings.TTS_SETTINGS`), wrapped in try/catch. Every audio button then shows a disabled state with a tooltip. **The app must remain fully usable without audio.**
- Settings for voice and rate:
  - default rate 0.5, slow rate 0.35 (flutter_tts on Android: 0.0–1.0, where 0.5 ≈ normal)
  - `setLanguage('de-DE')`, `setVoice({...})`, and `awaitSpeakCompletion(true)` so the response-time measurement can exclude playback
- **Letter names:** speak the `spokenName` string from content (e.g. `"Ha"`, `"Jott"`, `"Ypsilon"`), never the raw glyph, because TTS engines read "A" inconsistently. For Ä/Ö/Ü/ß, `spokenName` is `"Ä"`, `"Ö"`, `"Ü"`, `"Eszett"`. **Verify all 30 on the emulator** and record any that sound wrong in `docs/DECISIONS.md` together with the `spokenName` adjustment you made.
- **Minimal pairs:** before each trial, pick a random voice from the installed German voices, plus a random rate from `{0.40, 0.50, 0.55}`.
- **Android 11+ manifest:** add
  ```xml
  <queries>
    <intent><action android:name="android.intent.action.TTS_SERVICE"/></intent>
    <intent><action android:name="android.speech.RecognitionService"/></intent>
  </queries>
  ```

### 7.2 Speech-to-text (`speech_to_text`)
- `RECORD_AUDIO` goes in the manifest. Request the permission **the first time the learner taps 🎤**, not at launch. If it's denied, hide the speaking steps and explain in Settings.
- `initialize()`, then look for a locale whose `localeId` starts with `de`. If there isn't one, set speaking to unavailable, with the hint *"Install German offline speech recognition: Google app → Settings → Voice → Offline speech recognition → German."*
- Call `listen(localeId: 'de_DE', listenOptions: SpeechListenOptions(listenMode: ListenMode.dictation, partialResults: true, onDevice: <true if supported, else false>, cancelOnError: true), listenFor: 6 s, pauseFor: 2 s)`. **Check the installed package's actual API** and adapt; the option names have changed across versions. Note: `onDevice: true` fails on devices without an offline model. Catch that, retry with `onDevice: false`, and still don't send anything elsewhere yourself. (The system recogniser may use Google's service when offline isn't available. Say so in About → Privacy, and let the learner turn speaking off.)
- Comparison: lowercase, strip punctuation, compare against every accepted answer. Also accept a match if the transcript *contains* the target as a whole word, since recognisers add filler.

### 7.3 Test seams
`TextToSpeech` and `SpeechRecognizer` are domain interfaces. Tests use fakes (`FakeTts` records spoken strings; `FakeRecognizer` returns scripted transcripts).

---

## 8. Content system

### 8.1 Principles
- All German content lives in `assets/content/**.json`. The UI and domain never contain German literals, except grammar forms: the articles (der, die, das, den, ein, kein, …), the pronoun labels, the verb endings and the Perfekt auxiliaries, plus the terms and fixed samples listed in DECISIONS. *(Amended 2026-12-14 by Yavor, `docs/DECISIONS.md`.)*
- Every item has a stable `id`. IDs are **never reused** after deletion, because progress is keyed on them.
- Everything is typed at the edge: DTO `fromJson` → entity. Malformed content → `ContentFailure`, with the file path and item id in the message, surfaced as a red "Content error" screen in debug builds.

### 8.2 `course.json`
```json
{ "contentVersion": "1.0.0",
  "lessons": [ { "id": "lesson01", "title": "Unit 1 — First Steps", "subtitle": "Alphabet · Sounds · Articles · Pronouns · Present tense",
    "topics": [ {"id":"alphabet","title":"The German alphabet","files":["lesson01/alphabet.json"]}, … ] } ] }
```

### 8.3 Item JSON examples (use these shapes; extend if needed and document the change in `docs/CONTENT_GUIDE.md`)
```json
{ "kind": "noun", "id": "noun-kind", "topicIds": ["alphabet_words","gender_das"],
  "lemma": "Kind", "gender": "neuter", "plural": "Kinder", "pluralPattern": "er", "number": "both",
  "english": "child", "englishAlternatives": ["kid"],
  "ruleIds": ["rule-das-young-beings"],
  "examples": [ { "de": "Das kleine Kind spielt im Park.", "en": "The little child is playing in the park.",
                  "cloze": [ {"text":"Das kleine Kind","answer":"Kind"} ] } ] }

{ "kind": "verb", "id": "verb-lesen", "topicIds": ["verbs_vowel_change"], "infinitive": "lesen",
  "english": "to read", "group": "eToIe",
  "present": { "ich":["lese"], "du":["liest"], "erSieEs":["liest"], "wir":["lesen"], "ihr":["lest"], "sieSie":["lesen"] },
  "principalParts": { "praeteritum":"las", "partizip2":"gelesen", "auxiliary":"haben" },
  "examples": [ { "de":"Du liest ein Buch.", "en":"You are reading a book.", "cloze":[{"text":"liest","answer":"liest","person":"du"}] } ] }

{ "kind": "letter", "id": "letter-h", "topicIds": ["alphabet"], "glyph": "H", "spokenName": "Ha", "ipa": "haː", "english": "H" }

{ "kind": "soundRule", "id": "sr-final-g", "topicIds": ["sounds"], "graphemes": ["-g"], "position": "wordFinal",
  "ipa": "k", "hint": "At the end of a word, g sounds like k", "english": "final g → [k]", "examples": ["Tag"] }

{ "kind": "minimalPair", "id": "mp-zahlen-zaehlen", "topicIds": ["sounds"], "a": "zahlen", "b": "zählen",
  "english": "to pay / to count", "contrast": "a vs ä", "soundRuleId": "sr-ae-long" }

{ "kind": "genderRule", "id": "rule-die-heit-keit", "topicIds": ["gender_die"], "gender": "feminine",
  "english": "Nouns ending in -heit / -keit are die", "suffixes": ["heit","keit"],
  "exampleNounIds": ["noun-freiheit","noun-gesundheit","noun-dankbarkeit","noun-ewigkeit"], "exceptionNounIds": [] }
```

`principalParts` is stored for later lessons (Perfekt/Präteritum) but is **not practised** in Unit 1. It's only shown in the word detail under "Later: past forms".

### 8.4 Content integrity test (MUST exist; it catches source typos)
`test/content/content_integrity_test.dart` loads all JSON and asserts:
1. All IDs are unique; all referenced IDs exist; every topic in `course.json` has ≥ 1 item.
2. Every noun has a gender; the lemma is capitalised; `plural` is present iff `number == both`; `pluralPattern` matches the singular → plural (write a checker: e.g. `umlautEr` ⇒ plural == umlaut(stem) + "er").
3. **Every verb's present table matches the rule engine for its `group`.** Implement `predictPresent(infinitive, group)` in the domain for regular, sibilant, dental and -eln stems, and for a→ä, e→i and e→ie in du/er. Irregulars are exempt. It MUST pass for all lesson verbs. (This is exactly the check that catches the original handout's typos: *ihr schaft*, *ihr gibt*.)
4. Every example sentence containing a cloze target actually contains the target text.
5. Minimal pairs differ as described (a != b), and both are ≤ 2 edits apart.
6. No Cyrillic characters anywhere in the content (regex `[\u0400-\u04FF]`).
7. Every `ruleIds` noun actually has the gender its rule states, unless it's listed in that rule's `exceptionNounIds`.

---

## 9. The curriculum: Unit 1, fully translated and corrected

This section **is the content**. Convert it faithfully into the JSON files in §8. The originals are Bulgarian PDFs in `~/Downloads/`. You may open them to cross-check:
- `1. Das Alphabet_Yavor.pdf`
- `2. Buchstabe und Aussprache_Yavor.pdf`
- `3. Der definitiver Artikel_Yavor.pdf`
- `4. Personalpronomen_Yavor .pdf`
- `5. Konjugation der Verben im Präsens_Yavor.pdf`
- `Unterricht 1_Yavor-1.pdf` (a 218-slide Canva deck; ~335 MB, so read it with page ranges)

**Where this brief and the PDFs differ, this brief is correct.** The handouts contain typos, fixed below.

Notation for nouns: `article Singular, Plural — English`.
- Plural written in full (`das Buch, Bücher`) = that exact plural.
- `–` = plural identical to the singular (`der Lehrer, –` → die Lehrer).
- `sg.` = singular only. `pl.` = plural only.
- `[rule-id]` = the gender rule it demonstrates (§9.5).
- `(P)` = the plural isn't practised (months, compass points and other words whose plural is rare).

### 9.0 Corrections made to the source material (list these in `docs/DECISIONS.md` too)

| Source says | Correct | Why |
|---|---|---|
| ihr **schaft** (schlafen) | ihr **schlaft** | typo |
| ihr **gibt** (in the helfen/nehmen/geben table) | ihr **gebt** | typo; vowel change only affects du and er/sie/es |
| er **sicht** | er **sieht** | typo |
| das **Xilophon** | das **Xylophon** | spelling |
| der **Rhytmus** | der **Rhythmus**, pl. Rhythmen | spelling |
| das **Duelt** | das **Duett** | typo |
| das **Kücken** | das **Küken** | modern spelling |
| das **Buchlein** | das **Büchlein** | diminutives take the umlaut |
| der **Vobal** / "der Vokal – vocal" | der **Vokal, -e** — **vowel** | typo and mistranslation |
| die Information, **-nen** | die Information, **-en** | wrong plural |
| das Verb, **-e** | das Verb, **-en** (Verben) | wrong plural |
| der Tag, **a** | der Tag, **-e** | typo |
| das Haus, die **Hauser** | das Haus, die **Häuser** | missing umlaut |
| "-er: unstressed (**stressed**)" | "-er at the end is **unstressed**, sounds like a short 'uh' [ɐ]" | contradictory note |
| verbs with stems in "t, d, ffn, zhn, dn, **rn**" get -e-; "in 2nd, 3rd sg. **and 3rd pl.**" | stems in **-t, -d**, or **consonant + m/n** where that consonant isn't l, r or a length-marking h (-chn, -ffn, -gn, -dm, -tm) get -e- in **du, er/sie/es and ihr** | *lernen* → du lernst, with no -e-; the extra -e- appears in ihr, not in sie (pl) |
| der Buchstabe slide: "DER A / DIE BUCHSTABE A" | **der** Buchstabe (the word "letter"), but each letter is **das**: das A, das B | the handout text itself says this correctly |
| die Bücherei = "bookshop" (deck) | die Bücherei = **(small public) library**. A bookshop is *die Buchhandlung* | mistranslation |
| die Wissenschaft = "knowledge" (deck) | die Wissenschaft = **science** | the handout says "science" |
| der Zwiling | der **Zwilling**, -e | spelling |
| das Klima, "s / ate" | das Klima, **-s** or **Klimate** | formatting |
| Z named [tset] | Z = **Zett** [tsɛt] | same thing; spelled properly |
| die Sau, **-en** | die Sau, **Säue** (farm pig). *Sauen* is used for wild boar | accept both, canonical *Säue* |
| der Kuchen glossed as "muffin" | der Kuchen, – = **cake** | |
| sehen glossed as "to watch" | sehen = **to see** | |
| eben = "even" | eben = **just (now); flat, even** | |
| der Herr, -en | der Herr, **-en** — gentleman; Mr | it's a "weak noun" (des Herrn); just note it for later |

### 9.1 Topic `alphabet`: the German alphabet

**Guide cards (English):**
1. **Try first:** "How do you think Germans say the letter **W**?" Options: *double-u* / *vay* / *wee*. The answer is *vay*. Then: German has 26 letters like English, plus three **umlauts** (Ä, Ö, Ü) and **ß** (Eszett).
2. Letter-name table (below), tap any row to hear it. Letter names matter because Germans **spell things out** constantly: names, emails, addresses.
3. Umlauts: the two dots change the vowel. On a keyboard without umlauts you can write *ae, oe, ue* and *ss*, but in this app use the key row.
4. **Long vs short vowels:** German distinguishes long and short vowels, and spelling signals which is which. A **double consonant** after a vowel means the vowel is **short**: *Ko**mm**a* (short o) vs *Ko**m**a* (long o). The consonant itself isn't pronounced twice. *(Same idea as English "hopping" vs "hoping".)*
5. **Try first:** hear *Koma* or *Komma* → which one was it?

**Letters** (`glyph` · `spokenName` for TTS · IPA · English-speaker hint)

| Glyph | spokenName | IPA | Hint |
|---|---|---|---|
| A | A | aː | "ah" |
| B | Be | beː | "bay" (no y-glide at the end) |
| C | Ce | tseː | "tsay" |
| D | De | deː | "day" |
| E | E | eː | "ay", held, pure |
| F | Eff | ɛf | "eff" |
| G | Ge | ɡeː | "gay" (hard g) |
| H | Ha | haː | "hah" |
| I | I | iː | "ee" |
| J | Jott | jɔt | "yot" |
| K | Ka | kaː | "kah" |
| L | El | ɛl | "el" |
| M | Em | ɛm | "em" |
| N | En | ɛn | "en" |
| O | O | oː | "oh", pure, no w-glide |
| P | Pe | peː | "pay" |
| Q | Ku | kuː | "koo" |
| R | Er | ɛʁ | "air" with a throaty r |
| S | Es | ɛs | "ess" |
| T | Te | teː | "tay" |
| U | U | uː | "oo" |
| V | Vau | faʊ | "fow" (rhymes with *now*) |
| W | We | veː | "vay" |
| X | Ix | ɪks | "iks" |
| Y | Ypsilon | ˈʏpsilɔn | "ÜP-see-lon" |
| Z | Zett | tsɛt | "tset" |
| Ä | Ä | ɛː | like *e* in "bed", but long |
| Ö | Ö | øː | say "ay" while rounding your lips |
| Ü | Ü | yː | say "ee" while rounding your lips |
| ß | Eszett | ɛsˈtsɛt | "ess-TSET"; sounds like a sharp s |

**Spelling-dictation word pool (E08 Buchstabieren):** *Haus, Buch, Kind, Tee, Zoo, Vater, Uhr, Käse, Tür, heiß, Quadrat, Yeti, Xylophon, Sofia, Anna, Maria, Weber, Schumacher, Max, Jörg*. Letter names are spoken with ~600 ms gaps. For double letters, say each letter separately ("Te – E – E"). Also accept the German convention "Doppel-E" as an alternative script.

### 9.2 Topic `alphabet_words`: an A–Z word for every letter
Every entry is a noun unless marked otherwise, and every entry has an example sentence. Stored as `noun` items with topicIds `["alphabet_words", <gender topic>]`.

| # | German | English | Example (DE) | Example (EN) |
|---|---|---|---|---|
| A | die Ameise, -n | ant | Eine kleine Ameise läuft auf dem Tisch. | A small ant is running across the table. |
| B | das Bild, -er | picture | An der Wand hängt ein schönes Bild. | A beautiful picture hangs on the wall. |
| C | der Computer, – | computer | Ich spiele oft am Computer. | I often play on the computer. |
| D | das Dach, Dächer | roof | Der Vogel sitzt auf dem roten Dach. | The bird is sitting on the red roof. |
| E | der Elefant, -en `[rule-der-foreign-suffix]` | elephant | Der Elefant ist sehr groß und grau. | The elephant is very big and grey. |
| F | der Fisch, -e | fish | Der Fisch schwimmt im klaren Wasser. | The fish is swimming in the clear water. |
| G | die Gans, Gänse | goose | Auf der Wiese läuft eine weiße Gans. | A white goose is walking on the meadow. |
| H | die Hexe, -n `[rule-die-e-ending]` | witch | Die Hexe fliegt auf einem Besen. | The witch flies on a broom. |
| I | der Igel, – | hedgehog | Im Garten sehe ich einen kleinen Igel. | I see a little hedgehog in the garden. |
| J | die Jacke, -n `[rule-die-e-ending]` | jacket | Es ist kalt, ich ziehe meine warme Jacke an. | It's cold, I'm putting on my warm jacket. |
| K | das Kind, -er `[rule-das-young]` | child | Das kleine Kind spielt im Park. | The little child is playing in the park. |
| L | die Lampe, -n `[rule-die-e-ending]` | lamp | Die Lampe auf dem Schreibtisch leuchtet hell. | The lamp on the desk shines brightly. |
| M | der Mond, -e | moon | In der Nacht scheint der Mond am Himmel. | At night the moon shines in the sky. |
| N | das Nest, -er | nest | Im Baum gibt es ein kleines Vogelnest. | There is a little bird's nest in the tree. |
| O | das Obst, sg. | fruit (collective) | Frisches Obst ist sehr gesund für den Körper. | Fresh fruit is very healthy for the body. |
| P | das Pferd, -e | horse | Das braune Pferd läuft schnell über das Feld. | The brown horse runs fast across the field. |
| Q | das Quadrat, -e **(exception: -at is usually der)** | square | Zeichne bitte ein großes Quadrat ins Heft! | Please draw a big square in your notebook! |
| R | der Rucksack, Rucksäcke | backpack | Ich packe meine Bücher in den Rucksack. | I'm packing my books into the backpack. |
| S | der Skorpion, -e | scorpion | Der Skorpion lebt in heißen Wüsten. | The scorpion lives in hot deserts. |
| T | der Tiger, – `[rule-der-male-beings]` | tiger | Der Tiger hat schwarze Streifen im Fell. | The tiger has black stripes in its fur. |
| U | die Uhr, -en | clock, watch; o'clock | Wie viel Uhr ist es? Meine Uhr zeigt drei Uhr. | What time is it? My watch says three o'clock. |
| V | der Vogel, Vögel | bird | Ein kleiner Vogel singt ein schönes Lied. | A little bird is singing a beautiful song. |
| W | der Wurm, Würmer | worm | Nach dem Regen kriecht ein Wurm aus der Erde. | After the rain a worm crawls out of the ground. |
| X | das Xylophon, -e | xylophone | Das Kind spielt Musik auf dem Xylophon. | The child plays music on the xylophone. |
| Y | der Yeti, -s | yeti | Der Yeti ist eine legendäre Gestalt im Schnee. | The yeti is a legendary figure in the snow. |
| Z | die Ziege, -n `[rule-die-e-ending]` | goat | Die weiße Ziege frisst frisches Gras. | The white goat is eating fresh grass. |
| Z | der Zoo, -s | zoo | Der Zoo in Sofia ist sehr schön. | The zoo in Sofia is very nice. |
| Ä | der Ärger, sg. | annoyance, anger; trouble | Es gab viel Ärger wegen der Verspätung. | There was a lot of trouble because of the delay. |
| Ö | das Öl, -e | oil (cooking or motor) | *(added)* Das Öl ist sehr heiß. | The oil is very hot. |
| Ü | die Übung, -en `[rule-die-suffixes]` | exercise | Diese Grammatikübung ist sehr einfach. | This grammar exercise is very easy. |
| — | der König, -e `[rule-der-ig-ich-ling]` | king | *(added)* Der König ist alt. | The king is old. |
| — | die Königin, -nen `[rule-die-female-in]` | queen | Die Königin winkt den Menschen freundlich zu. | The queen waves to the people in a friendly way. |
| — | **verb** heißen | to be called; to mean | Ich heiße Maria und komme aus Sofia. | My name is Maria and I'm from Sofia. |

Cloze safety for these sentences:
- Mark only **sentence-initial nominative noun phrases** as cloze targets: *Der Elefant, Der Fisch, Die Hexe, Das kleine Kind → "Kind", Die Lampe, Frisches Obst → "Obst", Das braune Pferd → "Pferd", Der Skorpion, Der Tiger, Der Yeti, Die weiße Ziege → "Ziege", Der Zoo, Die Königin, Das Öl*.
- Don't gap nouns after prepositions or in the accusative (*im Park, in den Rucksack, einen kleinen Igel*). Those cases haven't been taught.

### 9.3 Topic `sounds`: letters and sounds (sound rules)
Each row becomes a `soundRule` item. `Position`: any / wordFinal / wordInitial / syllableInitial / afterBackVowel / afterFrontVowel. Example words in **bold** are lesson words that also exist as noun/verb/word items.

| id | Spelling | Sound (IPA) | English-speaker hint | Examples |
|---|---|---|---|---|
| sr-a-long | a, aa, ah | aː | long "ah" (*father*) | **Name, Ehepaar, Zahl** |
| sr-a-short | a (+ double consonant) | a | short "a", clipped | **danke, alle** |
| sr-b | b, bb | b | as in English | **Buch, Hobby** |
| sr-final-b | -b (end of word/syllable) | p | a final b sounds like p | **Verb** |
| sr-ch-ich | ch after i, e, ä, ö, ü, ei, eu, or a consonant | ç | hiss "h" with the tongue high, like the *h* in *huge* said sharply | **ich, mich, Bücher, Nächte** |
| sr-ch-ach | ch after a, o, u, au | x | throaty, like Scottish *loch* | **machen, kochen, Buch, Nacht** |
| sr-chs | chs | ks | "ks" | **sechs** |
| sr-d | d | d | as in English | **du, Stunde** |
| sr-final-d | -d, -dt (end) | t | final d/dt sounds like t | **Land, Stadt** |
| sr-e-long | e, ee, eh | eː | long pure "ay" | **lesen, Tee, sehr** |
| sr-e-short | e (+ double consonant / cluster) | ɛ | "e" in *bed* | **Heft, essen** |
| sr-e-schwa | unstressed -e | ə | weak "uh" (*sofa*) | **danke, Stunde** |
| sr-er-final | unstressed -er at the end | ɐ | short "uh", no r sound | **Butter, Mutter, Vater** |
| sr-f | f, ff | f | as in English | **fahren, treffen** |
| sr-g | g | ɡ | always hard (*go*), never *gem* | **gut, sagen** |
| sr-final-g | -g (end) | k | final g sounds like k | **Tag** |
| sr-ig | -ig (end) | ɪç | "-ich" | **billig, König** |
| sr-h | h at the start of a syllable | h | as in English | **Haus, haben** |
| sr-h-silent | h after a vowel | (silent) | not pronounced: makes the vowel **long** | **Zahl, sehr, ihn, wohnen, Uhr** |
| sr-i-long | i, ie, ih, ieh | iː | long "ee" | **Kino, sieben, ihn, sieht** |
| sr-i-short | i | ɪ | "i" in *bit* | **in, bitte** |
| sr-j | j | j | English **y** (*yes*) | **ja, Jacke** |
| sr-k | k, ck | k | as in English | **Kuchen, backen** |
| sr-l | l, ll | l | a clear l, tongue forward | **leben, billig** |
| sr-o-long | o, oh, oo | oː | pure "oh", no w-glide | **oder, wohnen, Boot** |
| sr-o-short | o | ɔ | "o" in British *hot* | **kommen, Komma** |
| sr-ph | ph | f | "f" | **Alphabet** |
| sr-qu | qu | kv | "kv", not "kw" | **bequem, Quelle, Quadrat** |
| sr-r | r, rh, rr | ʁ | throaty r at the back of the mouth (gargle-light) | **richtig, Rhythmus, Herr** |
| sr-s-voiced | s before a vowel | z | English **z** | **sehr, zusammen, Suppe, Vase** |
| sr-s-voiceless | s, ss (end or after a short vowel) | s | English **s** | **Haus, Adresse** |
| sr-eszett | ß (after a long vowel/diphthong) | s | sharp s | **heiß, heißen** |
| sr-sch | sch | ʃ | English **sh** | **schön, schon** |
| sr-sp-initial | sp- at the start of a word/syllable | ʃp | "shp" | **sprechen, spielen** |
| sr-sp-medial | -sp- inside a word | sp | "sp" | **Wespe** |
| sr-st-initial | st- at the start | ʃt | "sht" | **stehen, Stunde, Stadt** |
| sr-st-medial | -st inside/end | st | "st" | **Post, Herbst** |
| sr-t | t, tt, th | t | *th* is just t, never English *th* | **Tee, bitte, Theater** |
| sr-tion | -tion | tsi̯oːn | "tsyohn" | **Information** |
| sr-u-long | u, uh | uː | long "oo" | **Juli, Uhr** |
| sr-u-short | u | ʊ | "u" in *put* | **Suppe, Mutter** |
| sr-v-f | v (native German words) | f | "f" | **vier, Vater, Vogel** |
| sr-v-v | v (foreign words) | v | "v" | **Vokal, Vase** |
| sr-w | w | v | English **v** | **Wasser, zwei, Wurm** |
| sr-x | x | ks | "ks" | **Text, Hexe** |
| sr-y-long | y (long) | yː | like long ü | **Typ** |
| sr-y-short | y (short) | ʏ | like short ü | **Rhythmus** |
| sr-z | z, tz | ts | "ts" (*cats*) | **zahlen, Zoo, zwei** |
| sr-ae-long | ä, äh | ɛː | long "e" as in *bed* | **Käse, erzählen, zählen** |
| sr-ae-short | ä | ɛ | "e" in *bed* | **Sätze** |
| sr-aeu | äu | ɔʏ | "oy" (*boy*) | **Häuser** |
| sr-eu | eu | ɔʏ | "oy" (*boy*) | **heute, Leute** |
| sr-ai | ai | aɪ | "eye" (rare spelling) | **Mai** |
| sr-ei | ei | aɪ | "eye": ei is always "eye" | **Ei, Seite, zwei** |
| sr-ie | ie | iː | "ee": ie is always "ee" (the reverse of *ei*!) | **sieben, Ziege** |
| sr-au | au | aʊ | "ow" (*house*) | **Haus, Frau** |
| sr-oe-long | ö, öh | øː | "ay" with rounded lips | **hören, Möhre, schön** |
| sr-oe-short | ö | œ | "e" in *bed* with rounded lips | **möchten, Wörter** |
| sr-ue-long | ü, üh | yː | "ee" with rounded lips | **Tür, kühl, Übung** |
| sr-ue-short | ü | ʏ | "i" in *bit* with rounded lips | **müssen** |

**Guide cards for `sounds`** (5–7 cards):
1. **Try first:** hear *zahlen* vs *zählen*, which is "to count"? The key idea: German spelling is **consistent**. Learn ~50 rules and you can pronounce almost any word you read, and spell almost any word you hear.
2. Final devoicing: -b → p, -d → t, -g → k, -s → s at the end of words: *Verb, Land, Tag*.
3. The two *ch* sounds, and *-ig* → "ich".
4. Vowel length: an h after a vowel, a doubled vowel or *ie* → long; a double consonant → short.
5. The pairs that trick English speakers: **ei = "eye", ie = "ee"**; **w = v, v = f**; **z = ts**; **s + vowel = z**; **sp-/st- = shp-/sht-** at the start.
6. Umlauts ä/ö/ü, and the *eu / äu* = "oy" diphthongs.

**Sound-rule words** (topic `sound_words`), as nouns/verbs/words:
- **Nouns:**
  - der Name, -n — name
  - das Ehepaar, -e — married couple
  - die Zahl, -en — number
  - das Buch, Bücher — book
  - das Hobby, -s — hobby
  - das Verb, -en — verb
  - die Stunde, -n — hour; lesson (60 min)
  - das Land, Länder — country
  - die Stadt, Städte — city, town
  - der Tee, -s — tea
  - das Heft, -e — notebook, exercise book
  - der Tag, -e — day
  - das Haus, Häuser — house
  - das Kino, -s — cinema
  - der Kuchen, – — cake
  - der Montag, -e — Monday
  - das Boot, -e — boat
  - die Pause, -n — break
  - die Puppe, -n — doll
  - das Alphabet, -e — alphabet
  - die Quelle, -n — spring (water source); source
  - der Rhythmus, Rhythmen — rhythm
  - der Herr, -en — gentleman; Mr
  - die Adresse, -n — address
  - der Typ, -en — type; guy (colloquial)
  - die Suppe, -n — soup
  - das Theater, – — theatre
  - die Information, -en — information
  - der Juli (P) — July
  - der Vokal, -e — vowel
  - die Vase, -n — vase
  - der Vater, Väter — father
  - das Wasser, – — water
  - der Text, -e — text
  - der Käse, – — cheese
  - der Satz, Sätze — sentence
  - der Mai (P) — May
  - das Ei, -er — egg
  - die Seite, -n — page; side
  - die Butter, sg. — butter
  - die Mutter, Mütter — mother
  - die Leute, pl. — people
  - die Möhre, -n — carrot
  - die Tür, -en — door
  - die Wespe, -n — wasp
  - die Post, sg. — post office; mail
- **Verbs** (all tables in §9.7): machen (to do, to make), kochen (to cook), lesen (to read), essen (to eat), fahren (to drive; to travel, go by vehicle), treffen (to meet), sagen (to say), haben (to have), wohnen (to live, reside), sehen (to see), backen (to bake), leben (to live, be alive), kennen (to know, be familiar with), kommen (to come), zahlen (to pay), zählen (to count), erzählen (to tell, narrate), hören (to hear; to listen), möchten (would like; **meaning only**, conjugation comes in a later unit), müssen (must, have to; **meaning only**), sprechen (to speak), stehen (to stand), spielen (to play), singen (to sing), zeichnen (to draw), schwimmen (to swim).
- **Words** (`kind: word`):
  - danke — thank you
  - alle — all, everyone
  - alles — everything
  - ich — I
  - mich — me
  - du — you (informal)
  - sechs — six
  - sehr — very
  - gut — good; well
  - ihn — him
  - sieben — seven
  - in — in
  - bitte — please; you're welcome
  - billig — cheap
  - ja — yes
  - nein — no
  - oder — or
  - bequem — comfortable
  - richtig — correct, right
  - zusammen — together
  - heiß — hot
  - vier — four
  - zwei — two
  - heute — today
  - kühl — cool
  - schön — beautiful, nice
  - schon — already
  - eben — just (now); flat, even

### 9.4 Minimal pairs (topic `sounds`, E11)
`L` = both words are lesson words. `S` = sound training only: at least one word isn't in the lesson, so it's **never** scheduled as vocabulary, and its meaning is shown in small print only.

| id | Pair | Contrast | Linked rule | Note |
|---|---|---|---|---|
| mp-zahlen-zaehlen | zahlen / zählen | a vs ä | sr-ae-long | L: to pay / to count |
| mp-schon-schoen | schon / schön | o vs ö | sr-oe-long | L: already / beautiful |
| mp-koma-komma | Koma / Komma | long vs short o | sr-o-short | S: coma / comma (from the handout) |
| mp-mutter-muetter | Mutter / Mütter | u vs ü (short) | sr-ue-short | L: mother / mothers |
| mp-vater-vaeter | Vater / Väter | a vs ä | sr-ae-long | L: father / fathers |
| mp-bruder-brueder | Bruder / Brüder | u vs ü (long) | sr-ue-long | L: brother / brothers |
| mp-buch-buecher | Buch / Bücher | ach-sound vs ich-sound | sr-ch-ich | L (the u→ü also changes the ch) |
| mp-nacht-naechte | Nacht / Nächte | ach vs ich | sr-ch-ach | L |
| mp-vier-wir | vier / wir | v=[f] vs w=[v] | sr-v-f | L-ish: four / we (the pronoun from lesson 4) |
| mp-zoo-so | Zoo / so | z=[ts] vs s=[z] | sr-z | S: zoo / so |
| mp-lied-leid | Lied / Leid | ie vs ei | sr-ie | S: song / sorrow |
| mp-biene-beine | Biene / Beine | ie vs ei | sr-ei | S: bee / legs |
| mp-stadt-staat | Stadt / Staat | short vs long a | sr-a-long | S: city / state |
| mp-mitte-miete | Mitte / Miete | short vs long i | sr-i-long | S: middle / rent |
| mp-offen-ofen | offen / Ofen | short vs long o | sr-o-long | S: open / oven |
| mp-huette-huete | Hütte / Hüte | short vs long ü | sr-ue-long | S: hut / hats |
| mp-bitte-bitter | bitte / bitter | -e [ə] vs -er [ɐ] | sr-er-final | S: please / bitter |
| mp-reisen-reissen | reisen / reißen | s=[z] vs ß=[s] | sr-eszett | S: to travel / to tear |
| mp-kuchen-kuechen | Kuchen / Küchen | u vs ü + ach vs ich | sr-ch-ich | S: cake / kitchens |
| mp-leute-laute | Leute / Laute | eu=[ɔʏ] vs au=[aʊ] | sr-eu | S: people / sounds |
| mp-den-denn | den / denn | long vs short e | sr-e-short | S: the (acc.) / because |
| mp-tier-teer | Tier / Teer | ie vs ee | sr-e-long | S: animal / tar |
| mp-kann-kahn | kann / Kahn | short a vs long a (h) | sr-h-silent | S: can / barge |

### 9.5 Nouns and the definite article (Doc 3 + deck §3)

**One item per lemma.** Nouns that appear in several topics (e.g. *der Vater* in `sound_words` and `gender_der`) are a **single item with several `topicIds`**. The integrity test should fail on duplicate lemmas that share a gender.

#### 9.5.1 Topic `nouns_basics`: guide content (translate into 6 guide cards)
1. **Try first:** "Which of these words are nouns? *haus, spielt, kind, schön, Tag*." Then: **German capitalises every noun**, not just names: *das Haus, der Tag*. (Rule card `rule-capitalisation`; practised in E22.)
2. Every noun has a **grammatical gender**, shown by its definite article: **der** (masculine), **die** (feminine), **das** (neuter). Examples: *der Mann* (man), *die Frau* (woman), *das Kind* (child). Grammatical gender is often not "real" gender: a table is *der Tisch*. **Always learn the article with the noun.** The article is part of the word.
3. **In the plural, every noun takes *die*.** The plural form itself varies (an ending, an umlaut, both or neither) and **must be memorised with the noun**:
   - der Mann → die Männer
   - die Frau → die Frauen
   - das Kind → die Kinder
   - der Baum → die Bäume
   - der Lehrer → die Lehrer
4. Some nouns have **only a singular**: *das Obst* ("fruit", a collective noun). *Das Obst ist sehr lecker.* = "(The) fruit is very tasty." Note that English uses a plural idea here, but German uses a singular noun + *ist*.
5. Some nouns have **only a plural**: *die Eltern* (parents), *die Ferien* (holidays), *die Leute* (people).
   - *Die Ferien in Bulgarien sind kurz.* = "The holidays in Bulgaria are short."
   - *Meine Eltern sind sehr nett.* = "My parents are very nice."
   
   Note the verb *sind* **in second position**. That's always true in a German statement (more in `verbs_regular`).
6. **When is *der/die/das* used?** The definite article is used for things already known or mentioned, as in English *the*. *Der Elefant ist groß.* = "The elephant is big."
7. **Letters:** the word *Buchstabe* (letter) is masculine (*der Buchstabe, -n*), but each letter is neuter: *das A, das B*. Digits and numbers as nouns are feminine: *die Eins, die Zwei*.

Items in this topic:
- der Mann, Männer — man
- die Frau, -en — woman; Mrs
- das Kind (shared)
- der Baum, Bäume — tree
- der Lehrer, – — teacher (shared)
- das Obst (shared)
- die Eltern, pl. — parents
- die Ferien, pl. — holidays, vacation
- der Buchstabe, -n — letter (of the alphabet)
- Words: lecker (tasty), nett (nice, kind), kurz (short)

#### 9.5.2 Gender rules: master list (`genderRule` items; E06)
Each rule has an English description, a gender, suffixes/patterns where applicable, lesson examples, **exceptions** and a **reliability** label shown in the guide: *always*, *almost always*, *usually*, *tendency*. Honesty matters: don't present tendencies as laws.

| Rule id | Gender | Rule (English) | Reliability | Lesson exceptions / traps |
|---|---|---|---|---|
| rule-der-male-beings | der | Male people, male animals, male jobs | almost always | *das Mädchen*-type traps come from -chen (a transfer item, see §9.5.9) |
| rule-der-time | der | Days, months, seasons, times of day | almost always | **die Nacht**, **die Woche** |
| rule-der-compass | der | Compass directions | always | — |
| rule-der-weather | der | Winds and precipitation | usually | **die Brise** |
| rule-der-brands-mountains | der | Car brands; most mountain names | usually | (transfer trap: *die Zugspitze*) |
| rule-der-alcohol-minerals | der | Alcoholic drinks; minerals and gemstones | usually | **das Bier** |
| rule-der-monosyllabic | der | Many one-syllable nouns with no ending | *tendency*: many exceptions (*das Kind, die Frau, das Haus*) | show exceptions from the lesson |
| rule-der-ig-ich-ling | der | Endings -ig, -ich, -ling | almost always | — |
| rule-der-foreign-suffix | der | Foreign endings -ant, -ent, -at, -ist, -eur, -loge (mostly people) | usually | **das Quadrat** (-at, but a thing; transfer: *das Resultat*) |
| rule-die-female-beings | die | Female people, female animals, female jobs | almost always | — |
| rule-die-female-in | die | -in (female form; plural -innen) | always | — |
| rule-die-plants-fruit | die | Most trees, flowers and fruits | usually | **der Apfel**, **der Pfirsich** (-ich rule wins) |
| rule-die-numbers | die | Numbers used as nouns | always | — |
| rule-die-e-ending | die | Most two-syllable nouns ending in -e | usually (~90%) | **der Junge, der Löwe** (male beings win), **der Name, der Käse**, **der Buchstabe** |
| rule-die-suffixes | die | Endings -ie, -heit, -keit, -ung, -schaft, -ei | always | — |
| rule-das-young | das | Young/baby beings | almost always | — |
| rule-das-metals | das | Metals and chemical elements | usually | — |
| rule-das-places | das | Continents, cities, most countries (usually used **without** the article) | usually | **die Antarktis; die Schweiz, die Türkei, die USA (pl), die Niederlande (pl); der Iran, der Irak** |
| rule-das-nominalised | das | Verbs and adjectives used as nouns | always | — |
| rule-das-diminutive | das | -chen, -lein (diminutives; umlaut the vowel if possible) | always | — |
| rule-das-nis-sal-tum | das | -nis, -sal, -tum | usually | **der Reichtum** |
| rule-das-foreign-suffix | das | Foreign endings -ett, -ment, -um, -ma, -o; many foreign words | usually | — |
| rule-das-letters | das | Names of letters (das A) | always | the word *der Buchstabe* itself |
| rule-capitalisation | — | All nouns are capitalised | always | (not a gender rule; used by E22) |

#### 9.5.3 Topic `gender_der`: items (plus shared ones such as der Vater, der Tiger, der Elefant, der König, der Tag, der Montag)
- **rule-der-male-beings:**
  - der Mann (shared)
  - der Junge, -n — boy *(also an exception to -e → die)*
  - der Vater, Väter — father
  - der Bruder, Brüder — brother
  - der Nachbar, -n — (male) neighbour
  - der Schüler, – — (male) pupil
  - der Tiger, –
  - der Löwe, -n — lion *(an exception to -e → die)*
  - der Elefant, -en
  - der Hahn, Hähne — rooster
  - der Kater, – — tomcat
  - der Arzt, Ärzte — (male) doctor
  - der Politiker, – — (male) politician
  - der Verkäufer, – — (male) shop assistant, salesman
  - der Techniker, – — (male) technician
  - der Lehrer, – — (male) teacher
- **rule-der-monosyllabic:**
  - der Tag, -e — day
  - der Bau, Bauten — building; construction
  - der Kopf, Köpfe — head
- **rule-der-ig-ich-ling:**
  - der König, -e — king
  - der Pfirsich, -e — peach
  - der Zwilling, -e — twin
  - der Frühling (see calendar)
- **rule-der-foreign-suffix:**
  - der Demonstrant, -en — demonstrator, protester
  - der Student, -en — (male) student
  - der Kandidat, -en — candidate
  - der Optimist, -en — optimist
  - der Friseur, -e — hairdresser
  - der Biologe, -n — biologist
  - der Pianist, -en — pianist
  - der Ingenieur, **-e** — engineer *(the deck said "-en"; the correct plural is Ingenieure)*
- **rule-der-weather:**
  - der Wind, -e — wind
  - der Passat, -e — trade wind
  - **die Brise, -n — breeze (exception)**
  - der Regen, sg. — rain
  - der Schnee, sg. — snow
  - der Hagel, sg. — hail
- **rule-der-brands-mountains** (proper nouns; **gender facet only**, flag `properNoun: true`, no plural):
  - der Musala (Bulgaria's highest peak)
  - der Mont Blanc
  - der Opel, der Fiat, der Mercedes, der BMW
- **rule-der-alcohol-minerals:**
  - der Wein, -e — wine
  - der Schnaps, Schnäpse — schnapps; spirits (e.g. rakia)
  - der Whisky, -s — whisky
  - der Wodka, -s — vodka
  - **das Bier, -e — beer (exception)**
  - der Diamant, -en — diamond
  - der Topas, -e — topaz

#### 9.5.4 Topic `gender_die`: items
- **rule-die-female-beings / -in:**
  - die Frau (shared)
  - die Mutter, Mütter — mother
  - die Schwester, -n — sister
  - die Freundin, -nen — (female) friend; girlfriend
  - die Nachbarin, -nen — (female) neighbour
  - die Schülerin, -nen — (female) pupil
  - die Ärztin, -nen — (female) doctor
  - die Verkäuferin, -nen — (female) shop assistant
  - die Lehrerin, -nen — (female) teacher
  - die Politikerin, -nen — (female) politician
  - die Technikerin, -nen — (female) technician
  - die Königin (shared)
- **Animals:**
  - die Kuh, Kühe — cow
  - die Löwin, -nen — lioness
  - die Ente, -n — duck
  - die Henne, -n — hen
  - die Katze, -n — cat
- **rule-die-plants-fruit:**
  - die Eiche, -n — oak
  - die Tanne, -n — fir tree
  - die Weide, -n — willow; pasture
  - die Tulpe, -n — tulip
  - die Nelke, -n — carnation
  - die Rose, -n — rose
  - die Kirsche, -n — cherry
  - die Aprikose, -n — apricot
  - die Erdbeere, -n — strawberry
  - die Banane, -n — banana
  - die Birne, -n — pear
  - die Pflaume, -n — plum
  - die Traube, -n — grape
  - **der Apfel, Äpfel — apple (exception)**
  - **der Pfirsich (exception)**
- **rule-die-numbers:** die Eins, die Zwei, die Drei, die Vier, die Fünf, die Sechs, die Sieben, die Acht, die Neun, die Zehn, die Elf, die Zwölf. All have plural *-en* (die Einsen), which isn't practised (P). They mean "the (digit/number/grade) one, two, …". Also add the **number words** as `word` items: *eins, zwei, drei, vier, fünf, sechs, sieben, acht, neun, zehn, elf, zwölf* (1–12; meaning + production).
- **rule-die-e-ending:**
  - die Reise, -n — trip, journey
  - die Treppe, -n — stairs, staircase
  - die Stufe, -n — step; level
  - die Kette, -n — necklace; chain
  - die Seite (shared)
  - die Silbe, -n — syllable
  - (plus shared: die Ameise, die Hexe, die Jacke, die Lampe, die Ziege, die Pause, die Puppe, die Suppe, die Vase, die Möhre, die Wespe, die Stunde, die Quelle, die Adresse, die Katze, die Ente, die Henne, die Stute, …)
- **rule-die-suffixes:**
  - die Freiheit, -en — freedom
  - die Gesundheit, sg. — health
  - die Dankbarkeit, sg. — gratitude
  - die Ewigkeit, -en — eternity
  - die Freundschaft, -en — friendship
  - die Wissenschaft, -en — science
  - die Bücherei, -en — (small public) library
  - die Bäckerei, -en — bakery
  - die Übung (shared)

#### 9.5.5 Topic `calendar`: items + sequences (E20)
- **Weekdays** (`rule-der-time`), all plural *-e*:
  - der Montag — Monday
  - der Dienstag — Tuesday
  - der Mittwoch — Wednesday
  - der Donnerstag — Thursday
  - der Freitag — Friday
  - der Samstag — Saturday
  - der Sonntag — Sunday
  - **die Woche, -n — week (exception)**
- **Months (P):** der Januar, der Februar, der März, der April, der Mai, der Juni, der Juli, der August, der September, der Oktober, der November, der Dezember.
- **Seasons** — die Jahreszeiten:
  - der Frühling, -e — spring
  - der Sommer, – — summer
  - der Herbst, -e — autumn, fall
  - der Winter, – — winter
- **Times of day** — die Tageszeiten, with the course's time bands (E20c):

  | Time band | German | English |
  |---|---|---|
  | 06:00–10:00 | der Morgen, – | morning |
  | 10:00–12:00 | der Vormittag, -e | late morning |
  | 12:00–14:00 | der Mittag, -e | midday, noon |
  | 14:00–18:00 | der Nachmittag, -e | afternoon |
  | 18:00–22:00 | der Abend, -e | evening |
  | 22:00–06:00 | **die Nacht, Nächte** (exception) | night |

  Plus der Tag, -e — day.
- **SequenceSets:** `seq-weekdays`, `seq-months`, `seq-seasons` (Frühling → Sommer → Herbst → Winter), `seq-times-of-day` (Morgen → Vormittag → Mittag → Nachmittag → Abend → Nacht), `seq-numbers-1-12`, and `how_are_you_scale` (§9.6).
- **Guide notes:**
  - *Am Montag* = "on Monday" and *im Januar* = "in January" appear as fixed chunks (the dative hasn't been taught).
  - Examples: *Heute ist Montag.* = "Today is Monday." *Im Winter ist es kalt.* = "In winter it's cold."

#### 9.5.6 Topic `compass_weather`: items
- **Compass** (`rule-der-compass`; all sg.; E21):
  - der Norden — north
  - der Nordosten — northeast
  - der Osten — east
  - der Südosten — southeast
  - der Süden — south
  - der Südwesten — southwest
  - der Westen — west
  - der Nordwesten — northwest
- **Weather:** see `rule-der-weather` in §9.5.3. Share the items; this topic just groups them.

#### 9.5.7 Topic `countries`: items and chunks (E25, E06)
- **Place names** (`rule-das-places`; gender facet only; `usuallyNoArticle: true`): (das) Deutschland — Germany; (das) Österreich — Austria; (das) Bulgarien — Bulgaria; (das) Afrika; (das) Amerika; (das) Australien; (das) Europa; (das) Berlin; (das) Sofia.
- **Exceptions:**
  - die Antarktis — Antarctica
  - die Schweiz — Switzerland
  - die Türkei — Turkey
  - die USA (pl.) — the USA
  - die Niederlande (pl.) — the Netherlands
  - der Iran — Iran
  - der Irak — Iraq
- **Guide:** "The **DACH** countries = **D**eutschland, **A**ustria (Österreich), **C**onfoederatio Helvetica (die Schweiz)."
- **Chunks** (`chunk` items, E25; question: *Woher kommst du? / Woher kommen Sie?* — "Where are you from?"):

  | English | German |
  |---|---|
  | I'm from Germany. | Ich komme aus Deutschland. |
  | I'm from Bulgaria. | Ich komme aus Bulgarien. |
  | I'm from Austria. | Ich komme aus Österreich. |
  | I'm from Switzerland. | Ich komme aus der Schweiz. |
  | I'm from Turkey. | Ich komme aus der Türkei. |
  | I'm from the USA. | Ich komme aus den USA. |
  | I'm from the Netherlands. | Ich komme aus den Niederlanden. |
  | I'm from Iran. | Ich komme aus dem Iran. |
  | I'm from Iraq. | Ich komme aus dem Irak. |
  | I'm from Sofia. | Ich komme aus Sofia. |

  Feedback note: "After *aus*, *die* → *der*, plural *die* → *den* (+n), *der* → *dem*. That's the dative case, coming in a later unit. For now, learn these as fixed phrases."

#### 9.5.8 Topic `gender_das`: items
- **rule-das-young:**
  - das Baby, -s — baby
  - das Kind (shared)
  - das Fohlen, – — foal
  - das Küken, – — chick
  - das Ferkel, – — piglet
- **rule-das-metals** (all sg.):
  - das Eisen — iron
  - das Blei — lead (metal)
  - das Natrium — sodium
- **rule-das-nominalised:**
  - das Lesen — reading
  - das Spielen — playing
  - das Lernen — learning
  - das Essen — eating; **also:** food, meal
  - das Gute — the good (thing)
  - das Schöne — beauty, the beautiful (thing)
  - Info card (not practised): *gut – besser – am besten* (good – better – best); *schön – schöner – am schönsten* (beautiful – more beautiful – most beautiful).
- **rule-das-diminutive:**
  - das Kaninchen, – — rabbit
  - das Kätzchen, – — kitten (← die Katze)
  - das Büchlein, – — little book (← das Buch)
  - Guide: diminutives are **always das**, whatever the original gender, and the vowel takes an umlaut where possible.
- **rule-das-nis-sal-tum:**
  - das Ereignis, -se — event
  - das Schicksal, -e — fate
  - das Eigentum, sg. — property, ownership
  - **der Reichtum, Reichtümer — wealth (exception)**
- **rule-das-foreign-suffix:**
  - das Duett, -e — duet
  - das Parlament, -e — parliament
  - das Museum, Museen — museum
  - das Praktikum, Praktika — internship
  - das Stipendium, Stipendien — scholarship
  - das Studium, sg. — university studies *(pl. Studien = studies, research)*
  - das Klima, -s / Klimate — climate
  - das Auto, -s — car
  - das Tempo, -s — speed, pace
  - das Konto, Konten — bank account
  - (shared: das Kino, das Theater, das Alphabet, das Xylophon, das Hobby)
- **Animal families** (E24):

  | Umbrella | Male | Female | Young |
  |---|---|---|---|
  | das Pferd — horse | der Hengst, -e — stallion | die Stute, -n — mare | das Fohlen, – — foal |
  | das Huhn, Hühner — chicken | der Hahn, Hähne — rooster | die Henne, -n — hen | das Küken, – — chick |
  | das Schwein, -e — pig | der Eber, – — boar | die Sau, Säue — sow | das Ferkel, – — piglet |

  Guide point: "The young are always *das*, and the male/female forms follow natural gender."

#### 9.5.9 Transfer nouns (E06 only; `isTransferOnly: true`; never introduced, never scheduled, **meaning shown in feedback**)
Each entry: rule id → nouns. **Traps** are marked ⚠ with the rule they break.
- **rule-die-suffixes:** die Zeitung (newspaper), die Wohnung (flat), die Meinung (opinion), die Schönheit (beauty), die Krankheit (illness), die Möglichkeit (possibility), die Mannschaft (team), die Landschaft (landscape), die Polizei (police), die Energie (energy), die Biologie (biology)
- **rule-die-female-in:** die Studentin (female student), die Pianistin (female pianist), die Kandidatin (female candidate)
- **rule-die-e-ending:** die Schule (school), die Straße (street), die Blume (flower), die Tasche (bag); ⚠ das Auge (eye), ⚠ das Ende (end)
- **rule-die-plants-fruit:** die Birke (birch), die Zitrone (lemon), die Orange (orange), die Lilie (lily); ⚠ der Ahorn (maple)
- **rule-der-ig-ich-ling:** der Honig (honey), der Essig (vinegar), der Teppich (carpet), der Schmetterling (butterfly), der Lehrling (apprentice)
- **rule-der-foreign-suffix:** der Praktikant (intern), der Präsident (president), der Patient (patient), der Soldat (soldier), der Tourist (tourist), der Journalist (journalist), der Psychologe (psychologist); ⚠ das Resultat (result)
- **rule-der-male-beings:** der Onkel (uncle), der Sohn (son), der Opa (grandpa); ⚠ das Mädchen (girl: *-chen* beats natural gender)
- **rule-der-weather:** der Sturm (storm), der Taifun (typhoon), der Monsun (monsoon), der Nieselregen (drizzle)
- **rule-der-alcohol-minerals:** der Rum (rum), der Sekt (sparkling wine), der Likör (liqueur), der Quarz (quartz), der Rubin (ruby)
- **rule-der-brands-mountains:** der Audi, der Porsche, der Everest, der Olymp (Olympus); ⚠ die Zugspitze (Germany's highest mountain)
- **rule-das-young:** das Kalb (calf), das Lamm (lamb)
- **rule-das-metals:** das Gold, das Silber, das Kupfer (copper), das Aluminium
- **rule-das-places:** (das) Frankreich, (das) Italien, (das) Asien, (das) Wien (Vienna), (das) Paris; ⚠ die Slowakei, ⚠ die Ukraine
- **rule-das-nominalised:** das Schwimmen, das Tanzen, das Kochen, das Singen, das Neue (the new thing)
- **rule-das-diminutive:** das Mädchen (girl), das Brötchen (bread roll), das Häuschen (little house), das Fräulein (young lady, dated)
- **rule-das-nis-sal-tum:** das Ergebnis (result), das Zeugnis (school report), das Wachstum (growth)
- **rule-das-foreign-suffix:** das Instrument, das Dokument, das Zentrum (centre), das Datum (date), das Thema (topic), das Drama, das Radio, das Büro (office), das Ballett (ballet)
- **rule-das-letters:** das A, das Ü

---

### 9.6 Topics `pronouns` and `du_sie` (Doc 4)

**Personal pronouns (nominative)**

| Person | Singular | Plural |
|---|---|---|
| 1st | **ich** — I | **wir** — we |
| 2nd | **du** — you (one person, informal) | **ihr** — you (several people, informal) |
| 3rd | **er** — he/it (der-words) · **sie** — she/it (die-words) · **es** — it (das-words) | **sie** — they |
| Formal | **Sie** — you (formal; **one or several** people; always capitalised) | |

**Guide cards:**
1. **Try first:** "*Der Computer ist neu.* → ___ ist neu." (answer: **Er**). German pronouns follow **grammatical gender**: der → er, die → sie, das → es, even for things. English says "it"; German says *he/she/it* by article.
2. The three *sie*:
   - *sie* + a 3rd-person-singular verb = **she**: *sie kommt*
   - *sie* + a plural verb = **they**: *sie kommen*
   - *Sie* (capital) + a plural verb = **you (formal)**: *Sie kommen*
   
   The verb ending and the capital letter tell you which one it is.
3. Formal *Sie* also works for **several people**:
   - *Frau Schumacher ist sehr schön.* — Mrs Schumacher is very beautiful.
   - *Herr Schumacher ist sehr talentiert.* — Mr Schumacher is very talented.
   - *Sie sind ein schönes Paar.* — They make a beautiful couple.
   - To both of them: *Können Sie bitte das Foto unterschreiben?* — Could you (formal, both) please sign the photo?
4. **du or Sie?**
   - **du** for friends, family, children, classmates, and anyone who offers it ("Wir können uns duzen").
   - **Sie** for adults you don't know, teachers, officials, shop staff, and professional settings.
   - When unsure, use **Sie**.
   - *ihr* = "you all", informal.
5. Informal vs formal phrases (the `phrase` items, paired for E19b):

   | Informal (per *du*) | Formal (per *Sie*) | English |
   |---|---|---|
   | Hallo, Max! / Hallo, Jörg! | Guten Morgen! / Guten Tag, Frau Weber! / Guten Tag, Herr Sauer! | Hi Max! / Good morning! / Good day, Mrs Weber / Mr Sauer |
   | Tschüs! | Auf Wiedersehen! | Bye! / Goodbye! |
   | Wie heißt du? | Wie heißen Sie? | What's your name? |
   | Woher kommst du? | Woher kommen Sie? | Where are you from? |
   | Wie geht es dir? (*Wie geht's?*) | Wie geht es Ihnen? | How are you? |

6. The answers to *Wie geht's?* from best to worst (`how_are_you_scale`):
   1. *Sehr gut, danke!* — Very well, thanks!
   2. *Gut, danke!* — Good, thanks!
   3. *Auch gut!* — Good too! (reply to "…und dir?")
   4. *Es geht.* — So-so.
   5. *Nicht so gut.* — Not so good.

**Pronoun-swap bank (E17)** (write at least 24; these are required):

| Sentence | Replace with |
|---|---|
| Der Computer ist neu. | Er |
| Die Uhr ist kaputt. | Sie |
| Das Kind spielt. | Es |
| Der Vogel singt. | Er |
| Die Lampe leuchtet. | Sie |
| Das Pferd läuft schnell. | Es |
| Der Mond scheint. | Er |
| Die Katze schläft. | Sie |
| Das Buch ist gut. | Es |
| Der Tee ist heiß. | Er |
| Die Suppe ist heiß. | Sie |
| Das Haus ist schön. | Es |
| Max und ich lernen Deutsch. | Wir |
| Anna und ich wohnen in Sofia. | Wir |
| Du und Anna tanzt gut. | Ihr |
| Du und Max kommt aus Berlin. | Ihr |
| Frau Weber kommt aus Österreich. | Sie (she) |
| Herr Sauer wohnt in Berlin. | Er |
| Frau und Herr Schumacher sind nett. | Sie (they) |
| Die Eltern sind sehr nett. | Sie (they) |
| Die Ferien sind kurz. | Sie (they) |
| Die Kinder spielen im Park. | Sie (they) |
| Der Elefant ist groß. | Er |
| Die Übung ist einfach. | Sie |

"kaputt" (broken) and "einfach" (easy, simple) are new `word` items.

Situation bank (E19a):
- your best friend → du
- your new teacher → Sie
- two classmates → ihr
- a police officer → Sie
- your little cousin → du
- the bakery assistant → Sie
- your friend's parents, first meeting → Sie
- your teammates → ihr
- your grandmother → du
- a customer (if you work in a shop) → Sie

---

### 9.7 Present-tense conjugation (Doc 5)

#### 9.7.1 Regular endings: guide content (topic `verbs_regular`)
1. **Try first:** "*ich lerne, du lernst, er lernt* — what do you think *wir* gets?" (answer: *lernen*).
2. Infinitive = stem + **-en**: *lern|en, wohn|en*. The present tense adds these endings to the stem:

   | Person | Ending | lernen (to learn) | wohnen (to live) |
   |---|---|---|---|
   | ich | **-e** | lerne | wohne |
   | du | **-st** | lernst | wohnst |
   | er / sie / es | **-t** | lernt | wohnt |
   | wir | **-en** | lernen | wohnen |
   | ihr | **-t** | lernt | wohnt |
   | sie / Sie | **-en** | lernen | wohnen |

3. **Memory hook:** *wir*, *sie* and *Sie* always look like the infinitive. *er* and *ihr* both end in *-t*.
4. **German has one present tense.** *Ich lerne* = "I learn" **and** "I am learning" (there is no *-ing* form).
5. **The verb comes second.** In a statement, the conjugated verb is **always element #2**: *Ich **lerne** Deutsch.* / *Heute **lerne** ich Deutsch.* / *Die Ferien in Bulgarien **sind** kurz.* In a yes/no question, the verb comes **first**: ***Sprichst** du Deutsch?* In a W-question, it comes after the W-word: *Woher **kommst** du?*
6. Regular verbs in this unit:

   | Verb | English |
   |---|---|
   | lernen | to learn |
   | wohnen | to live (reside) |
   | kommen | to come |
   | leben | to live (be alive) |
   | hören | to hear, to listen |
   | spielen | to play |
   | singen | to sing |
   | machen | to do, to make |
   | kochen | to cook |
   | sagen | to say |
   | zahlen | to pay |
   | zählen | to count |
   | kennen | to know (a person/place) |
   | erzählen | to tell |
   | stehen | to stand |
   | schwimmen | to swim |

   The present tense of these is fully predictable, so they have **no `form:*` facets**. Their `conjugation` card covers them.

**Example table** (show it in the guide exactly like this; the reference table in the Library shows all verbs):

| | kommen | wohnen | leben | hören | spielen | singen |
|---|---|---|---|---|---|---|
| ich | komme | wohne | lebe | höre | spiele | singe |
| du | kommst | wohnst | lebst | hörst | spielst | singst |
| er/sie/es | kommt | wohnt | lebt | hört | spielt | singt |
| wir | kommen | wohnen | leben | hören | spielen | singen |
| ihr | kommt | wohnt | lebt | hört | spielt | singt |
| sie/Sie | kommen | wohnen | leben | hören | spielen | singen |

#### 9.7.2 Special stems: guide content (topic `verbs_special_stems`)
These rules exist to make the verbs **easier to pronounce**, which makes them easier to remember. The handout says "learn these by doing lots of exercises, not by memorising", and that's what E15 → E14 do. The groups:

**Group S (`sibilantStem`):** the stem ends in **-s, -ß, -z, -tz**. In the du form, add only **-t** (not -st), so **du = er form**.

| | heißen (to be called) | tanzen (to dance) | reisen (to travel) |
|---|---|---|---|
| ich | heiße | tanze | reise |
| du | **heißt** | **tanzt** | **reist** |
| er/sie/es | heißt | tanzt | reist |
| wir | heißen | tanzen | reisen |
| ihr | heißt | tanzt | reist |
| sie/Sie | heißen | tanzen | reisen |

**Group D (`dentalStem`):** the stem ends in **-t, -d**, or **consonant + m/n** where that consonant isn't l, r, or a length-marking h (*zeichn-* counts, because *ch* is a consonant sound; *öffn-, rechn-* count; *lern-, wohn-* don't). Add **-e-** before the ending in **du, er/sie/es and ihr**, because *du bildst* can't be pronounced.

| | bilden (to form, to build) | zeichnen (to draw) |
|---|---|---|
| ich | bilde | zeichne |
| du | **bildest** | **zeichnest** |
| er/sie/es | **bildet** | **zeichnet** |
| wir | bilden | zeichnen |
| ihr | **bildet** | **zeichnet** |
| sie/Sie | bilden | zeichnen |

Contrast: *lernen* → du lernst (**r**n, no -e-); *wohnen* → du wohnst (**h**n, no -e-).

**Group L (`elnStem`):** the infinitive ends in **-eln**. The ich form drops the -e- of the stem (**ich bummle**); every other form is regular on the stem *-el-*. Also: **wir/sie/Sie** take just **-n** (*wir bummeln*).

| | bummeln (to stroll) | sammeln (to collect) | klingeln (to ring) | lächeln (to smile) |
|---|---|---|---|---|
| ich | **bummle** | **sammle** | **klingle** | **lächle** |
| du | bummelst | sammelst | klingelst | lächelst |
| er/sie/es | bummelt | sammelt | klingelt | lächelt |
| wir | bummeln | sammeln | klingeln | lächeln |
| ihr | bummelt | sammelt | klingelt | lächelt |
| sie/Sie | bummeln | sammeln | klingeln | lächeln |

#### 9.7.3 Vowel-change verbs: guide content (topic `verbs_vowel_change`)
**Key point:** the stem vowel changes **only in du and er/sie/es**. *ich, wir, ihr, sie/Sie* keep the infinitive vowel. The typical mistakes are *ihr fährt* and *ich fähre*.

**Try first:** "*fahren* → du ___?" (answer: *fährst*).

**a → ä** (and **au → äu**):

| | schlafen (to sleep) | fahren (to drive, to go) | waschen (to wash) | gefallen (to please; *"to be liked"*) | braten (to fry, to roast) | backen (to bake) | laufen (to run; to walk) |
|---|---|---|---|---|---|---|---|
| ich | schlafe | fahre | wasche | gefalle | brate | backe | laufe |
| du | **schläfst** | **fährst** | **wäschst** | **gefällst** | **brätst** | **bäckst** / backst | **läufst** |
| er/sie/es | **schläft** | **fährt** | **wäscht** | **gefällt** | **brät** | **bäckt** / backt | **läuft** |
| wir | schlafen | fahren | waschen | gefallen | braten | backen | laufen |
| ihr | schlaft | fahrt | wascht | gefallt | **bratet** | backt | lauft |
| sie/Sie | schlafen | fahren | waschen | gefallen | braten | backen | laufen |

Notes:
- *braten*: with the vowel change, du takes only *-st* and er takes **no ending** (*er brät*); *ihr bratet* follows the -t-stem rule.
- *backen*: both forms are accepted (*bäckst/backst*). The canonical form is *bäckst*.
- *gefallen* is used as *Das gefällt mir.* ("I like that."), learned as a chunk; *mir* comes later.

**e → i:**

| | sprechen (to speak) | helfen (to help) | nehmen (to take) | geben (to give) | essen (to eat) | vergessen (to forget) | treffen (to meet) *(bonus)* |
|---|---|---|---|---|---|---|---|
| ich | spreche | helfe | nehme | gebe | esse | vergesse | treffe |
| du | **sprichst** | **hilfst** | **nimmst** | **gibst** | **isst** | **vergisst** | **triffst** |
| er/sie/es | **spricht** | **hilft** | **nimmt** | **gibt** | **isst** | **vergisst** | **trifft** |
| wir | sprechen | helfen | nehmen | geben | essen | vergessen | treffen |
| ihr | sprecht | helft | nehmt | gebt | esst | vergesst | trefft |
| sie/Sie | sprechen | helfen | nehmen | geben | essen | vergessen | treffen |

Notes:
- *nehmen* also changes its consonants: *nimmst, nimmt*. Store these as `presentOverrides`.
- *essen/vergessen*: stems in -ss, so the sibilant rule applies too: *du isst*, not *issst*.
- ⚠ *du isst* (eat) vs *er ist* (is): they sound the same.

**e → ie:**

| | lesen (to read) | sehen (to see) |
|---|---|---|
| ich | lese | sehe |
| du | **liest** | **siehst** |
| er/sie/es | **liest** | **sieht** |
| wir | lesen | sehen |
| ihr | lest | seht |
| sie/Sie | lesen | sehen |

**Example sentences from the handout** (sprechen; use them in E07/E27):

| German | English |
|---|---|
| Wir sprechen schon gut Deutsch. | We already speak German well. |
| Wer spricht jetzt? | Who is speaking now? |
| Sprecht ihr eine Fremdsprache? | Do you (all) speak a foreign language? |
| Sprichst du Deutsch? | Do you speak German? |
| Ich spreche nicht lange. | I won't speak for long. / I'm not speaking long. |
| Ihre Tochter spricht schon gut. | Your (formal) daughter already speaks well. |
| Der Gast spricht kein Deutsch. | The guest doesn't speak German. |
| Sprechen Sie bitte lauter! | Please speak louder! |

#### 9.7.4 Irregular: sein, haben, wissen (topic `verbs_irregular`)

| | sein (to be) | haben (to have) *(added: in the vocabulary, and essential)* | wissen (to know a fact) |
|---|---|---|---|
| ich | **bin** | habe | **weiß** |
| du | **bist** | **hast** | **weißt** |
| er/sie/es | **ist** | **hat** | **weiß** |
| wir | **sind** | haben | wissen |
| ihr | **seid** | habt | wisst |
| sie/Sie | **sind** | haben | wissen |

Guide notes:
- *wissen* = to know a **fact** (*Ich weiß es.*); *kennen* = to know a **person or place** (*Ich kenne Berlin.*).
- *ich weiß* and *er weiß* have **no ending**.
- ⚠ *seid* (you all are) vs *seit* (since): same sound, different spelling.

**Meaning-only verbs** (no conjugation practice in Unit 1; show the table in word detail under "Preview"):
- *möchten*: möchte, möchtest, möchte, möchten, möchtet, möchten — would like
- *müssen*: muss, musst, muss, müssen, müsst, müssen — must, have to

**Principal parts** (stored, not practised; from the handouts): kommen – kam – ist gekommen · heißen – hieß – hat geheißen · lesen – las – hat gelesen · essen – aß – hat gegessen · fahren – fuhr – ist gefahren · treffen – traf – hat getroffen · haben – hatte – hat gehabt · kennen – kannte – hat gekannt · singen – sang – hat gesungen · vergessen – vergaß – hat vergessen · helfen – half – hat geholfen · nehmen – nahm – hat genommen · geben – gab – hat gegeben · regular (-te, -t): wohnen, leben, hören, spielen, sagen, zahlen, zählen, backen, machen, kochen, erzählen.

#### 9.7.5 Rule engine spec (domain; used by the integrity test and by E15 feedback)
`predictPresent(String infinitive, VerbGroup group, {Map<Person,String>? overrides}) → Map<Person,String>`:
1. **stem** = the infinitive minus -en; for -eln/-ern verbs, the infinitive minus -n.
2. **Base endings** e/st/t/en/t/en. For elnStem: ich = stem without its final "el" + "le" (*bummel* → *bumml* + *e*); wir/sie = stem + n.
3. **sibilantStem:** du = stem + t.
4. **Stem-shape rules are detected automatically for every verb,** whatever its `group` (the group records the *teaching* category). Sibilant: the stem ends in s, ß, z, tz, x → du = stem + t. Dental: the stem ends in t or d, or in m/n preceded by a consonant other than l, r or a length-marking h ("chn" qualifies, "hn" after a vowel doesn't) → du/er/ihr insert "e" (est, et, et). Dental insertion is **skipped in vowel-changed cells** (see 6).
5. **aToAe:** in du/er only, replace the **first** a/au of the stem with ä/äu. **eToI:** in du/er, replace the **last** e of the stem with i. **eToIe:** in du/er, replace the last e with ie.
6. **Vowel change + stem in t** (braten): du = changed stem + st; er = changed stem (no ending). **Vowel change + sibilant stem** (essen, vergessen, lesen): du = changed stem + t.
7. Apply `overrides` last (nehmen du/er; backen alternates; irregulars supply full tables).

**Unit-test every lesson verb + every transfer verb against the tables above.**

**Transfer verbs** (E15/E14 only, `isTransferOnly: true`, used in topic-practice sessions to check the rule has generalised):

| Verb | English | Group |
|---|---|---|
| arbeiten | to work | dentalStem |
| finden | to find | dentalStem |
| öffnen | to open | dentalStem |
| rechnen | to calculate | dentalStem |
| sitzen | to sit | sibilantStem |
| küssen | to kiss | sibilantStem |
| tragen | to carry; to wear | aToAe |
| werfen | to throw | eToI |
| sterben | to die | eToI |
| empfehlen | to recommend | eToIe |
| stehlen | to steal | eToIe |

#### 9.7.6 Sentence bank (E07 cloze, E26 builder, E27 translate). **All required.**
Constraints for **every** sentence Fable adds beyond these:
- no masculine accusative objects (*einen/den*)
- no dative, except the chunks *im Park, in Sofia, aus + country, am Computer, nach Berlin*
- vocabulary only from this unit

| # | German (canonical) | English | Also accept | Practises |
|---|---|---|---|---|
| 1 | Ich lerne Deutsch. | I am learning German. | — | lernen/ich |
| 2 | Du wohnst in Sofia. | You live in Sofia. | — | wohnen/du |
| 3 | Er kommt aus der Schweiz. | He comes from Switzerland. | Er ist aus der Schweiz. | kommen/er |
| 4 | Wir spielen im Park. | We are playing in the park. | Im Park spielen wir. | spielen/wir, V2 |
| 5 | Ihr hört Musik. | You (all) are listening to music. | — | hören/ihr |
| 6 | Sie singen ein Lied. | They are singing a song. | — | singen/sie |
| 7 | Das Kind schläft. | The child is sleeping. | — | schlafen/es |
| 8 | Der Vogel singt ein Lied. | The bird is singing a song. | — | singen/er |
| 9 | Ich heiße Maria. | My name is Maria. | — | heißen/ich |
| 10 | Wie heißt du? | What's your name? (informal) | — | heißen/du |
| 11 | Wie heißen Sie? | What's your name? (formal) | — | heißen/Sie |
| 12 | Du tanzt sehr gut. | You dance very well. | — | tanzen/du |
| 13 | Er reist nach Berlin. | He is travelling to Berlin. | Er fährt nach Berlin. ✗ (different verb) | reisen/er |
| 14 | Ihr bildet Sätze. | You (all) are forming sentences. | — | bilden/ihr |
| 15 | Sie zeichnet ein Quadrat. | She is drawing a square. | — | zeichnen/sie |
| 16 | Ich sammle Bilder. | I collect pictures. | Ich sammele Bilder. (almost: "Standard: sammle") | sammeln/ich |
| 17 | Es klingelt. | Someone is ringing (the doorbell). | — | klingeln/es |
| 18 | Die Königin lächelt. | The queen is smiling. | — | lächeln/sie |
| 19 | Wir bummeln durch die Stadt. | We are strolling through the city. | Durch die Stadt bummeln wir. | bummeln/wir, V2 |
| 20 | Du fährst sehr schnell. | You drive very fast. | — | fahren/du |
| 21 | Er schläft lange. | He sleeps for a long time. | — | schlafen/er |
| 22 | Sie wäscht die Jacke. | She is washing the jacket. | — | waschen/sie |
| 23 | Das gefällt mir. | I like that. | — | gefallen (chunk) |
| 24 | Er läuft schnell. | He runs fast. | — | laufen/er |
| 25 | Du bäckst Kuchen. | You bake cake. | Du backst Kuchen. | backen/du |
| 26 | Die Mutter brät Fisch. | Mother is frying fish. | — | braten/sie |
| 27 | Sprichst du Deutsch? | Do you speak German? | — | sprechen/du |
| 28 | Das Kind hilft. | The child is helping. | — | helfen/es |
| 29 | Du nimmst das Buch. | You take the book. | — | nehmen/du |
| 30 | Es gibt Suppe. | There is soup. | — | geben (es gibt) |
| 31 | Du isst Obst. | You eat fruit. | — | essen/du |
| 32 | Ihr esst Suppe. | You (all) are eating soup. | — | essen/ihr |
| 33 | Du vergisst die Adresse. | You forget the address. | — | vergessen/du |
| 34 | Er liest ein Buch. | He is reading a book. | — | lesen/er |
| 35 | Siehst du das Haus? | Do you see the house? | — | sehen/du |
| 36 | Ich bin Student. | I am a student. | Ich bin Studentin. | sein/ich |
| 37 | Du bist sehr nett. | You are very nice. | — | sein/du |
| 38 | Ihr seid sehr nett. | You (all) are very nice. | — | sein/ihr |
| 39 | Die Ferien sind kurz. | The holidays are short. | — | sein/sie(pl) |
| 40 | Weißt du das? | Do you know that? | — | wissen/du |
| 41 | Ich weiß es nicht. | I don't know. | Ich weiß das nicht. | wissen/ich |
| 42 | Hast du ein Heft? | Do you have a notebook? | — | haben/du |
| 43 | Wir haben Ferien. | We have holidays. | — | haben/wir |
| 44 | Meine Eltern sind sehr nett. | My parents are very nice. | — | sein/sie(pl) |
| 45 | Heute ist Montag. | Today is Monday. | Montag ist heute. ✗ | V2 |
| 46 | Im Winter ist es kalt. | In winter it's cold. | Es ist im Winter kalt. | V2 |
| 47 | Am Abend liest er ein Buch. | In the evening he reads a book. | Er liest am Abend ein Buch. | V2, lesen/er |
| 48 | Der Elefant ist sehr groß. | The elephant is very big. | — | sein/er |
| 49 | Woher kommen Sie? | Where are you from? (formal) | — | kommen/Sie |
| 50 | Wie geht es dir? | How are you? (informal) | Wie geht's dir? · Wie geht's? | chunk |
| 51 | Wir sprechen schon gut Deutsch. | We already speak German well. | *Wir sprechen schon gut deutsch.* → almost (the language is a noun: *Deutsch*) | sprechen/wir |
| 52 | Sprechen Sie bitte lauter! | Please speak louder! (formal) | Sprechen Sie lauter, bitte! | sprechen/Sie |

"✗" marks a common wrong alternative. Add those to the evaluator's **known-mistake map**, so the feedback can say *why* (e.g. "*Montag ist heute* is grammatical, but it means something else here. Put the time word first: *Heute ist Montag*").

**E26 tile sets:** use #4, #19, #45, #46 and #47, where word order is the point. Tiles = the words of the canonical sentence, with no distractor tiles, and the capitalised first word lowercased unless it's a noun or *Sie*.

#### 9.7.7 Error bank (E16). **All required.** Format: sentence → correct? → fix → reason

| # | Sentence | Verdict | Fix | Reason |
|---|---|---|---|---|
| 1 | Du heißst Anna. | ✗ | heißt | stem in -ß: du adds only -t |
| 2 | Er fahrt nach Berlin. | ✗ | fährt | a→ä in du/er |
| 3 | Ihr fährt schnell. | ✗ | fahrt | no vowel change for ihr |
| 4 | Ihr bildt Sätze. | ✗ | bildet | stem in -d: add -e- |
| 5 | Du zeichnst ein Quadrat. | ✗ | zeichnest | consonant + n: add -e- |
| 6 | Ich lächel. | ✗ | lächle | -eln verbs: ich …le |
| 7 | Du lest ein Buch. | ✗ | liest | e→ie in du/er |
| 8 | Er sprecht Deutsch. | ✗ | spricht | e→i in du/er |
| 9 | Du ist Obst. | ✗ | isst | *essen* → du isst (*ist* = is) |
| 10 | Er nehmt das Buch. | ✗ | nimmt | nehmen: du nimmst, er nimmt |
| 11 | Ihr sind sehr nett. | ✗ | seid | sein: ihr seid |
| 12 | Er weißt es. | ✗ | weiß | wissen: er weiß (no ending) |
| 13 | Du laufst schnell. | ✗ | läufst | au→äu in du/er |
| 14 | Ihr schlaft lange. | ✓ | — | no vowel change for ihr: correct |
| 15 | Du reist nach Berlin. | ✓ | — | stem in -s: du reist: correct |
| 16 | Er tanzt gut. | ✓ | — | correct |
| 17 | Wir wissen das. | ✓ | — | correct |
| 18 | Das Mond scheint. | ✗ | Der | der Mond |
| 19 | Der Kind spielt. | ✗ | Das | das Kind (young beings → das) |
| 20 | Die Obst ist frisch. | ✗ | Das | das Obst |
| 21 | Das Freiheit ist schön. | ✗ | Die | -heit → die |
| 22 | Die Übung ist einfach. | ✓ | — | -ung → die: correct |
| 23 | Wie heißen du? | ✗ | heißt | du → -t here (stem in -ß) |
| 24 | Wie geht es Ihnen, Herr Weber? | ✓ | — | formal: correct |
| 25 | Hallo, Herr Weber! Wie geht es dir? | ✗ | Ihnen | *Herr Weber* → formal: Ihnen (register mismatch) |
| 26 | Der Woche hat sieben Tage. | ✗ | Die | die Woche (exception to the time rule) |
| 27 | Das Mädchen ist nett. | ✓ | — | -chen → das (even for a girl) |
| 28 | Die Bier ist kalt. | ✗ | Das | das Bier (exception to the alcohol rule) |

Items 27 and 28 use words from the transfer list or the exceptions. That's fine for E16, where the feedback shows the meaning.

---

### 9.8 Guide checklist
Each topic's guide MUST have:
- 1–2 "try first" items
- 3–8 cards, each **≤ 90 words** of English
- German examples with ▶ audio
- a final "What you'll practise" card listing the exercise types

Write the guides from the explanations above. Don't invent grammar beyond the unit. Where a later topic is needed to explain something (the dative in *aus der Schweiz*), say "coming in a later unit" in one line and move on.

---

## 10. Visual design

Load and follow `~/.claude/skills/flutter-distinctive-design/SKILL.md`. On top of it, this app has these requirements:

*(Design direction 2026-12-07, VISION §7.)* **Paper:** the app should feel like paper, with cut-paper shapes and a paper climber on the ladder, which is also the brand and the logo idea. Fraunces and the current palette are not final: a proposal (index cards, 5 mm squared paper, school-blue ink, the Jost font, which covers German and Cyrillic) is in `docs/marketing/BRAND_PLAN.md` and reaches the app only after Yavor approves it, as a bundled font. A new, higher-quality logo follows. No page titles in the top bar. Viktor Devanathan leads the interface and visual design. The rules below (gender colours with badges, tokens, motion limits, accessibility) stay.

- **Mood:** calm, clear, study-desk. Think "good paper notebook", not "casino". **Clarity over decoration.** Every visual element must help reading, deciding or remembering.
- **Typography:** bundle 2 families as assets (no runtime fetching).
  - **(a)** A highly legible text face with full **Latin Extended + IPA Extensions** coverage. IPA symbols like ʃ ç ʁ ɐ ø œ ʏ ɛ ː must render with no tofu boxes. *Noto Sans* is the safe choice for IPA. If you pick something else for body text, render IPA in Noto Sans.
  - **(b)** A distinctive display face for German prompt words (the big word on a card).
  - *(Amended 2026-12-09, #69: the text face is now Stufe Sans (Source Sans 3) and German is set in Stufe Serif (Source Serif 4); Noto Sans and Fraunces are gone. See `docs/DECISIONS.md`, "Typography v2".)*
  - Verify on-device that ä ö ü ß Ä Ö Ü ẞ and all the IPA in §9.3 render. Keep a debug-only "Glyph test" screen.
- **Gender system (used everywhere a noun appears):**
  - der = blue family, die = red family, das = green family. Use the conventional German classroom colours, tuned for WCAG AA contrast on both light and dark surfaces.
  - **Always paired with a shape/text badge:** `der` in a rounded square, `die` in a circle, `das` in a triangle-ish chip. The article text is always visible, so colour is never the only cue (colour-blind safe; R6).
  - Settings can turn the colours off, but the badges always stay.
  - Plural nouns show a neutral "die (pl.)" badge. Don't reuse the feminine colour, which would suggest femininity.
- **Verb ending highlight:** the stem is in the normal text colour; the ending gets an accent underline plus a tint; a changed stem vowel gets a second accent. Use the same colours in the tables and the feedback.
- **Themes:** light and dark via `ColorScheme.fromSeed` + a `ThemeExtension<StufeTokens>` holding the gender colours, the ending/vowel-change accents, the correct/almost/wrong colours, spacing, radii and durations. **No hex literals outside `core/theme/`.**
- **Motion:** 150–250 ms ease-out for the feedback panel and card flip. No confetti, no particles, no bouncing. Respect `MediaQuery.disableAnimations`. *(Amended 2026-12-02 by Yavor, DECISIONS → "Motion, vibration and sound": allowed within 250 ms are one small shake of the wrong answer only (never the whole screen), a swell-and-settle without overshoot for a right choice and for a number that grows, a slide between exercises, a tab cross-fade and a once-only fade-in of the session summary. Still no confetti, particles or per-answer celebration.)*
- **Layout:**
  - Phone portrait is primary (360–430 dp).
  - Use the responsive rules from the flutter-bloc skill: on wide screens (tablet, foldable) the session content centres at max 560 dp; Library/Progress use two panes above 840 dp.
  - Tap targets ≥ 48 dp.
  - The answer field and Check button must stay above the keyboard (`Scaffold(resizeToAvoidBottomInset: true)` + a scrollable prompt area).
- **Accessibility:**
  - TalkBack labels on everything.
  - Dynamic text scale up to 1.6× without clipping; test it.
  - The German text widgets set `locale: Locale('de')` (via `Text`'s `locale` or a `Localizations.override`), so TalkBack reads German words with a German voice.
- **App icon:** a simple geometric stair-step mark (three ascending blocks in the three gender colours), generated with `flutter_launcher_icons` from an SVG/PNG you create. Nothing trademarked.

---

## 11. Testing and quality gates

Use `bloc_test` + `mocktail`. Adapt the `flutter-tester` skill's Riverpod examples accordingly. Use Given-When-Then naming.

**Unit tests (domain; aim for ≥ 90% line coverage of `features/*/domain` and `core/`):**
- All evaluators:
  - umlaut transliteration → almost
  - noun capitalisation → almost
  - typo distance rules
  - **article errors never "almost"**
  - verb-ending edits never "almost"
  - accepted alternatives (*backst/bäckst*)
  - `Sie` vs `sie` handling
  - the known-mistake map
- All generators: a deterministic output with a seeded `Rng`; no unfair cloze; distractors valid (never the correct answer, same kind, no duplicates).
- `SessionBuilder`: interleaving limits, sibling burying, caps, new-item pacing, and the retry queue not re-rating.
- `FacetUnlocker`: every rule in §4.2.
- `predictPresent`: every verb in the unit + the transfer verbs.
- The FSRS adapter: rating mapping, UTC handling, preview intervals, round-trip persistence (card → row → card equality).
- Backup: export → import round-trip equality; rejecting the wrong format or version.

**Content integrity test:** §8.4, run on every `flutter test`.

**Bloc tests:**
- `SessionBloc`: start → submit (correct/wrong/almost) → continue → retry → finish; double-submit guarded; override flow.
- Also `TodayCubit`, `TopicCubit`, `SettingsCubit`, `SpeechAvailabilityCubit` (with fake TTS/STT: German missing / present).

**Widget tests:** every exercise widget renders from a fixture `Exercise` and submits the expected answer. Also: `FeedbackPanel` diff rendering, `GenderBadge` semantics, `UmlautKeyRow` insertion at the cursor.

**Integration test** (`integration_test/app_smoke_test.dart`): a fresh install → Today → start a session → answer 5 items (using the test-only `debugAutoAnswer` hook, or by typing the known answers from fixtures) → the summary shows 5 → Progress shows reviews > 0 → export a backup succeeds (a fake share channel).

**Gates at every milestone:** `dart format --set-exit-if-changed .` · `flutter analyze` → 0 issues · `flutter test` → all green · the app launches on the emulator with no red screens.

---

## 12. Build plan: milestones with acceptance criteria

> *(Note 2026-12-07.)* M0–M7 below are history: they were built by
> 2026-09-30, and their working rules (project path, "only Android",
> "no remote") are out of date. The plan to 01.03.2027 is
> `docs/WORKPLAN.md` → "Build plan to 01.03.2027": seven workstreams
> that run in parallel (foundations, onboarding, interface, content
> system, platforms, Stufe Plus, НОИТ deliverables).

**Working rules for the whole build:**
- The project lives at **`~/StudioProjects/stufe`**. Create it with `flutter create --org dev.yyn192 --project-name stufe --platforms android,ios,macos stufe`. Only Android is exercised now; iOS/macOS are kept compiling if cheap.
- `git init` on day 0. **Commit after every coherent unit of work**, with a message explaining *why*, and at least once per milestone step. Never one giant commit at the end. Don't push anywhere unless asked (no remote exists yet).
- Keep **`docs/HANDOFF.md`** current: done, in progress, next step, known issues, gotchas. A future session must be able to continue cold from it. Update it at the end of every milestone.
- Delete files that are no longer useful (generated leftovers, the counter-app boilerplate, dead code). Read a file before deleting it.
- **Tool paths on this Mac:** `flutter` = `/opt/homebrew/bin/flutter`; `adb` and `emulator` are **not on PATH**, so use `~/Library/Android/sdk/platform-tools/adb` and `~/Library/Android/sdk/emulator/emulator`. Maestro is at `~/.maestro/bin/maestro` if you want UI flows.
- **The physical Xiaomi 17 (HyperOS)** blocks `adb install` without "Install via USB" + a Mi account, and blocks `pm grant` and `input keyevent`. Prefer the **emulator** for automated checks; ask the user to test on the phone at the end.
- On the emulator, a German TTS voice may need installing via the Play Store image's *Speech Services by Google*. If it can't be installed, test the "no German TTS" path and note it in HANDOFF.

### M0: Skeleton (½ day)
- The project created; packages added (§6.1); lints on; the folder structure (§6.2); `Result`/`Failure`, `Clock`, `Rng`; the theme tokens stub; `go_router` with 4 empty tabs; `get_it` bootstrap; the drift DB with all tables and migration v1; release manifest without INTERNET, debug manifest with it.
- `<queries>` for TTS + RecognitionService; RECORD_AUDIO; `applicationId dev.yyn192.stufe`.
- **Accept when:** it builds and runs on the emulator; `flutter analyze` is clean; `docs/DECISIONS.md` and `docs/HANDOFF.md` exist; first commits are made.

### M1: Content (1 day)
- Every JSON file in §6.2 is written from §9, in full. **Don't truncate lists. Every item in §9 must exist.**
- DTOs, entities, `ContentRepository`; `predictPresent`; the §8.4 integrity test.
- **Accept when:** the integrity test passes, and a debug screen lists counts per topic and item kind that match this brief exactly: 30 letters, 60 sound rules, 23 minimal pairs, 24 rule items (23 gender + capitalisation), 52 sentences, 28 error-bank items, and every noun, verb, word, phrase, chunk and transfer item listed in §9. Write a short script or test that counts the §9 lists, rather than eyeballing them.

### M2: SRS core (1 day)
- Facets, `StudyCard`, the FSRS adapter, `StudyRepository` (drift), `FacetUnlocker`, `GetDueCards`, `RecordReview`, `PreviewIntervals`, leeches.
- **Accept when:** all SRS unit tests pass. A debug action "simulate 30 days" (fake `Clock`) shows sensible due counts.

### M3: Session engine + the first 6 exercises (2 days)
- `SessionBuilder`, `ExercisePicker` (the §4.4 ladder), `DistractorService`, evaluators, `SessionBloc`.
- Exercises **E01, E02, E03, E04, E05, E07**, with the full feedback panel, umlaut row, diff and retry queue.
- Today → Start session works end to end, and the summary screen exists.
- **Accept when:** you can learn and review nouns end to end on the emulator; the bloc tests pass; progress persists across restarts.

### M4: Audio (1 day)
- TTS service and availability banner; auto-play; slow button; letter-name speaking; voice rotation.
- STT service with permission-on-first-use, `onDevice` fallback, and E12 "Say it".
- Exercises **E08, E09, E10, E11, E12**; the Sound lab in the Library.
- **Accept when:** on the emulator with a German voice, minimal pairs play in varied voices/rates; with German TTS removed, the app still works and shows the banner.

### M5: Grammar exercises (2 days)
- **E06, E13, E14, E15, E16, E17, E18, E19, E20, E21, E22, E23, E24, E25, E26, E27**; topic guides with "try first" items; blocked Practice-topic sessions; interleaved general sessions.
- **Accept when:** every topic in §3.2 can be studied from Learn → Topic → Guide → Practice, and every exercise type has passing widget tests.

### M6: Library, Progress, Settings, Backup (1 day)
- Word search/filter and detail (with the mnemonic editor, FSRS stats and a suspend toggle), tables, stats charts, all settings, export/import with round-trip tests, and the optional reminder.
- **Accept when:** a backup exported on one install and imported on a fresh install restores identical due dates.

### M7: My cards + polish (1 day)
- User-made cards (§6.6); the leech flow; accessibility pass (TalkBack, text scale 1.6×, dark mode); the app icon; the About/Privacy page; performance (a 60 fps session screen; startup < 1.5 s on the emulator).
- `docs/CONTENT_GUIDE.md`: how to add Lesson 2 as JSON, with a worked example.
- **Accept when:** §13 is fully satisfied.

---

## 13. Definition of done
- [ ] Every item in §9 exists in content, and the integrity test passes.
- [ ] All 27 exercise types are implemented, reachable, tested, and match the §5.1 matrix.
- [ ] FSRS scheduling persists across restarts; preview intervals show; leeches are handled.
- [ ] The Today → session → summary loop works with no dead ends; the retry queue works; the "I knew it" override works.
- [ ] TTS works with voice rotation; the app degrades gracefully with no German TTS/STT; speaking never affects the schedule.
- [ ] Offline: every screen works with no network and no account. Until phase C2 of `docs/CLOUD_DECISION.md`, the release APK has no INTERNET permission; from C2 on, it has only the network permissions §1.2 allows. Check with `~/Library/Android/sdk/build-tools/<ver>/aapt2 dump permissions build/app/outputs/flutter-apk/app-release.apk`.
- [ ] Backup export/import round-trips.
- [ ] `dart format`, `flutter analyze` (0 issues) and `flutter test` (all green) pass, and the integration test passes on the emulator.
- [ ] Light and dark themes; TalkBack labels; 1.6× text scale.
- [ ] `docs/DECISIONS.md` (incl. the §9.0 corrections and any deviations), `docs/RESEARCH.md` (the §2 table with links), `docs/CONTENT_GUIDE.md` and `docs/HANDOFF.md` are all current.
- [ ] A release APK is built: `flutter build apk --release`. Tell the user the path and how to sideload it on the Xiaomi (enable "Install via USB", or copy the APK and open it).
- [ ] *(Added 2026-12-07, for 01.03.2027.)* Onboarding sets the track and pace; the ladder home replaces Today and Learn; accounts and sync work across two devices; a content pack published from Stufe Studio reaches the app without an update; the iOS build runs on TestFlight and the web build in a phone browser; Stufe Plus works in text mode at least, with every safeguard in `docs/TUTOR_PRIVACY.md`; test accounts exist for every role; the server is reachable from 30.01.2027.

---

## 14. Final notes to Fable
- **Priorities if time runs short:**
  1. The correctness of content and grading.
  2. The FSRS loop (M2–M3).
  3. Audio (M4).
  4. The grammar exercises (M5).
  5. Everything else.
  
  A small app that teaches correctly beats a big one that teaches wrong German.
- **Never invent German.** If you need a word or sentence that isn't in §9, use one from §9 instead. If you truly must add one, mark it `"added": true` in the JSON and list it in `docs/DECISIONS.md` for the learner to verify. Keep German simple and standard (Duden spelling, *ß* per the 1996 reform).
- **No half-translated Bulgarian in the UI:** it is offered only when complete and signed off (§1.4 as amended 2026-12-12). Don't show Anki/Duolingo brand names or logos in the app either.
- When a decision isn't covered here, choose the option that better serves **retrieval, feedback, spacing, and clarity**, in that order.
- At the end, give the user:
  1. the APK path
  2. what to test by hand on the phone (TTS voice install, microphone permission, one full session)
  3. the three most valuable next steps: e.g. Lesson 2 content, the accusative case, Perfekt
