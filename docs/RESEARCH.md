# Research behind Stufe

Why the app works the way it does: the findings from the brief (§2), their
sources, and where each rule lives in the code. Links were checked when
this file was written; a source without a link is cited as in the brief,
but no link to it was verified.

| # | Finding | Sources | What Stufe does | Where |
|---|---|---|---|---|
| R1 | **Retrieval beats re-study**, and corrective feedback keeps most of its advantage. | Webb, Yanagisawa & Uchihara (2020), *Modern Language Journal* 104(4) — [doi:10.1111/modl.12671](https://doi.org/10.1111/modl.12671); discussed with digital flashcards in *Behavioral Sciences* (2025) — [PMC12649105](https://pmc.ncbi.nlm.nih.gov/articles/PMC12649105/); Li et al. (2024), feedback as moderator | Every exercise asks for an answer before showing anything; every answer gets the correct form, a diff, the reason and audio. | `practice/domain/evaluators`, `presentation/widgets/feedback_panel.dart` |
| R2 | **Flashcards are the most effective** of the common deliberate vocabulary activities. | Webb et al. (2020), above | Flashcards (E01) with FSRS scheduling are the backbone; the other types climb from them. | `srs/`, `ExercisePicker` |
| R3 | **Spacing + retrieval** beats study-then-cram, especially for retention. | Karataş & Özemir, "Improving second language vocabulary learning and retention by leveraging memory enhancement techniques", *Language Teaching Research* (online 2021) — [doi:10.1177/13621688211053525](https://doi.org/10.1177/13621688211053525); Cepeda, Pashler, Vul, Wixted & Rohrer (2006), *Psychological Bulletin* 132(3) — [doi:10.1037/0033-2909.132.3.354](https://doi.org/10.1037/0033-2909.132.3.354); open SRS benchmark — [expertium.github.io/Benchmark](https://expertium.github.io/Benchmark) | FSRS (`fsrs` 2.x) behind a scheduler interface; desired retention 0.90 by default (0.80–0.95 in Settings). | `srs/data/fsrs_scheduler_adapter.dart` |
| R4 | **Retrieval beats imitation for pronunciation**, with no loss of pronunciation quality. | Kang, Gollan & Pashler (2013), *Psychonomic Bulletin & Review* 20(6) — [doi:10.3758/s13423-013-0450-z](https://doi.org/10.3758/s13423-013-0450-z) | "Say it" shows the prompt, the learner speaks first, and only then the model audio plays. No "listen and repeat". | `SayItExercise`, `say_it_button.dart` |
| R5 | **Hybrid tests work best**: recognition plus recall beats either alone; recall builds productive knowledge. | Adesope, Trevisan & Sundararajan (2017), *Review of Educational Research* 87(3) — [doi:10.3102/0034654316689306](https://doi.org/10.3102/0034654316689306); Nakata (2016) | The ladder (§4.4): first exposure → multiple choice → typed production. Multiple choice is a stepping stone only. | `exercise_picker.dart` |
| R6 | **German gender sticks best with images** coding gender and meaning (n = 283); gender is partly predictable from suffixes. | Santos, V. D. O., "Can colors, voices, and images help learners acquire the grammatical gender of German nouns?", *Language Teaching Research* (online 2015) — [doi:10.1177/1362168814558838](https://doi.org/10.1177/1362168814558838); Desrochers et al. (1989/1991), keyword/imagery mnemonics | Colour **plus** shape **plus** text badges (never colour alone); a personal memory hook per item, shown in all feedback; gender rules taught and tested on unseen transfer nouns with ~25% exception traps (E06). | `gender_badge.dart`, `grammar_generators.dart` |
| R7 | **High-variability phonetic training** (many talkers) improves L2 perception (g ≈ 0.92, 79 studies); the number of talkers matters. | Uchihara, Karas & Thomson (2025), *Studies in Second Language Acquisition* 47(3) — [doi:10.1017/S0272263125100879](https://doi.org/10.1017/S0272263125100879) | Minimal pairs rotate through every installed German voice and three speech rates; a one-time notice when only one voice exists. | `speech_availability_cubit.dart`, E11, Sound lab |
| R8 | **Interleaving helps conjugation** after some blocked practice, across sessions. | Pan, Tajran, Lovelett, Osuna & Rickard (2019), "Does interleaved practice enhance foreign language learning? The effects of training schedule on Spanish verb conjugation skills", *Journal of Educational Psychology* — [APA PsycNet record](https://psycnet.apa.org/record/2019-01991-001), [ERIC EJ1230840](https://eric.ed.gov/?id=EJ1230840) | Topic sessions are blocked (plus E15 on transfer verbs); scheduled sessions interleave with ≤ 2 in a row per topic and ≤ 3 per type. | `session_builder.dart` |
| R9 | **Rules plus lots of meaningful practice** lead to automatic use (skill acquisition). | DeKeyser & Criado (2013), skill acquisition theory | A short explicit guide per topic, then many fast production items; response time is logged and shown as "slowest items". | guides, `study_stats.dart` |
| R10 | **Gamified apps mostly measure recognition**; streaks and leagues encourage shallow play, and engagement falls when a streak breaks. *Amended 2026-10-06:* monitoring progress toward a chosen goal, with slack, helps. | Shortt, Tilak, Kuznetcova, Martens & Akinkuolie (2023), *Computer Assisted Language Learning* — [doi:10.1080/09588221.2021.1933540](https://doi.org/10.1080/09588221.2021.1933540); Bjork & Bjork (2011), desirable difficulties; Silverman & Barasch (2023), *JCR* 49(6) — [doi:10.1093/jcr/ucac029](https://doi.org/10.1093/jcr/ucac029); Deci, Koestner & Ryan (1999), *Psychological Bulletin* 125(6) — [APA record](https://psycnet.apa.org/record/1999-01567-001) | *Amended 2026-12-01:* a streak with one forgiven rest day a week and XP for first attempts only (see "Engagement patterns" below). No leagues, hearts, gems, timers, flames or guilt. A weekly rhythm against days the learner chooses, restarting Monday, and a page count that only grows; honest statistics; typing and recall stay on purpose. | Today (`study_week.dart`), Progress |
| R11 | **Guessing before instruction helps**, even when wrong, if feedback follows. | Kornell, Hays & Bjork (2009), *Journal of Experimental Psychology: Learning, Memory, and Cognition* 35(4) — [doi:10.1037/a0015729](https://doi.org/10.1037/a0015729); Richland, Kornell & Kao (2009), *Journal of Experimental Psychology: Applied* 15(3) — [doi:10.1037/a0016496](https://doi.org/10.1037/a0016496) | Every guide opens with 1–2 "try first" questions before the rule. | `guide_card_view.dart` (TryFirstCard) |

## The Today screen (2026-10-06, `docs/TODAY_RESEARCH.md`)

| # | Finding | Sources | What Stufe does | Where |
|---|---|---|---|---|
| T1 | **Monitoring progress promotes goal attainment** (d+ = 0.40), more when it is recorded. | Harkin et al. (2016), *Psychological Bulletin* 142(2) — [PubMed 26479070](https://pubmed.ncbi.nlm.nih.gov/26479070/) | Today shows the week against the learner's target and the course step with its mastery. | `study_week.dart`, `CourseStepView` |
| T2 | **One missed day doesn't harm habit formation; slack keeps people going after a miss.** | Lally et al. (2010), *EJSP* 40(6) — [doi:10.1002/ejsp.674](https://doi.org/10.1002/ejsp.674); Sharif & Shu (2017), *JMR* — [doi:10.1509/jmr.15.0231](https://journals.sagepub.com/doi/10.1509/jmr.15.0231); Sharif & Shu (2021), *OBHDP* 163 — [ScienceDirect](https://www.sciencedirect.com/science/article/abs/pii/S0749597818304187) | A weekly target (3–7 of 7 days) instead of a consecutive-day count; missed days are blank, not failures. | `study_week.dart`, Settings → Days a week |
| T3 | **Fresh starts at temporal landmarks** (week, month) raise goal pursuit. | Dai, Milkman & Riis (2014), *Management Science* 60(10) — [PDF](https://faculty.wharton.upenn.edu/wp-content/uploads/2014/06/Dai_Fresh_Start_2014_Mgmt_Sci.pdf) | The week restarts every Monday; a break never follows the learner into a new week. | `studyWeek` |
| T4 | **The Zeigarnik memory effect doesn't replicate; the tendency to resume an interrupted task does** (Ovsiankina). | Ghibellini & Meier (2025), *Humanities and Social Sciences Communications* — [nature.com](https://www.nature.com/articles/s41599-025-05000-w) | "You've done 12 today. 20 to go." invites resuming; no "almost done" teasers. | `ContinueHero` |
| T5 | **A backlog is best reviewed by descending retrievability**, spread over days (simulations, not peer reviewed). | Anki 24.11 release notes — [newreleases.io](https://newreleases.io/project/github/ankitects/anki/release/24.11); Cepeda et al. (2006) for spacing | After a break, a `catchup` session: a daily budget from the learner's usual day (20–80), highest retrievability first, new material paused. | `today_planner.dart`, `BuildSession` (`catchup`) |
| T6 | **Sleep between practice sessions** halves relearning and improves recall at 1 week and 6 months. | Mazza et al. (2016), *Psychological Science* 27(10) — [APS release](https://www.psychologicalscience.org/news/releases/sleep-makes-relearning-faster-and-longer-lasting.html) | After 22:00 Today says five minutes now and the rest tomorrow works well. | `S.lateNote` |
| T7 | **Specific, varied reminders work better than one fixed message** (Duolingo's bandit: +0.5% DAU, +2% new-user retention). | Yancey & Settles (2020), KDD — [doi:10.1145/3394486.3403351](https://doi.org/10.1145/3394486.3403351) | Reminders carry the real projected count ("18 reviews ready. About 4 minutes.") and stop after a week without the app. | `reminder_plan.dart`, `RefreshReminders` |
| T8 | **Choice overload is unreliable** (mean effect ≈ 0), but a single specific next step lowers the cost of starting. | Scheibehenne, Greifeneder & Todd (2010), *JCR* 37(3) — [RePEc](https://ideas.repec.org/a/oup/jconrs/v37y2010i3p409-425.html); Gollwitzer & Sheeran (2006), d = .65 | One primary action sized in minutes; "Just 5 minutes" as the only alternative. | `TodayPage` |

## Engagement patterns (2026-12-01)

Yavor asked for research on addictive app design and chose to add a
streak and XP (DECISIONS → "Streak and XP"). This table sorts the common
patterns by what the evidence says and what Stufe does with each. The
principle-by-principle reading of *Hooked* is in `docs/HOOKED_ANALYSIS.md`;
the interface patterns of Tidwell's *Designing Interfaces* (2005) are
mapped in `docs/DESIGNING_INTERFACES_ANALYSIS.md`; Clark's *Tapworthy* (2010:
reach, slips and one-handed use) is in
`docs/research/TAPWORTHY_DESIGN_PRINCIPLES_AND_APPLICATION.md`.

| Pattern | Evidence | Stufe |
|---|---|---|
| Consecutive-day streak | Raises engagement, partly through loss aversion; engagement drops after a break (Silverman & Barasch 2023, *JCR* 49(6)); one miss doesn't harm a habit (Lally et al. 2010) | **Used**, with one rest day each week forgiven automatically, so a single miss never ends it. Never in reminders, never bought. |
| Points (XP) | Engagement-contingent rewards undermine intrinsic motivation (d = −0.40); performance feedback that informs does not (Deci, Koestner & Ryan 1999) | **Used**, earned only by first attempts and weighted by the result. Repeats, retries and opening the app earn 0. |
| Immediate feedback with haptics | Corrective feedback keeps most of retrieval's benefit (R1) | **Used**: colour, text, sound and a short vibration on every answer, ≤ 250 ms (§2). |
| Visible progress within a session | Goal-gradient effect (Kivetz, Urminsky & Zheng 2006, *JMR* 43(1)) | **Used**: a progress bar and the XP counter. |
| Leagues, leaderboards | Social comparison rewards speed over learning (Shortt et al. 2023) | Leagues not used. Leaderboards among friends added by code are allowed for learners with accounts since 2026-12-07 (Yavor, `docs/VISION.md`; R10 as amended); not built yet. Public leagues stay banned. |
| Hearts, lives, energy | Block learning after mistakes (brief §2) | Not used. |
| Variable rewards, loot | One of the attention-capture damaging patterns: they exploit psychological vulnerabilities and lead to lost time and regret (Monge Roffarello, Lukoff & De Russis 2023, CHI '23, [doi:10.1145/3544548.3580729](https://dl.acm.org/doi/abs/10.1145/3544548.3580729)) | Not used. |
| Milestones (today counts, 7/30/100/365 days, a new best streak, every 1,000 XP) | Rewards of the self keep a routine fresh (Eyal 2014, *Hooked*, ch. 4); unexpected informational feedback does not undermine motivation (Deci et al. 1999) | **Used**, only for real thresholds, at most two lines in the summary. Nothing random. |
| One tap from reminder to the first question | Fewer steps between trigger and action make the action likelier (Eyal 2014, ch. 3; Fogg's behaviour model) | **Used**: a tapped reminder opens the session. |
| Investment right after the reward | People reciprocate after a reward, and stored value brings them back (Eyal 2014, ch. 5) | **Used**: words to watch in the summary link to their memory-hook editor. |
| Infinite feeds, autoplay, pull-to-refresh "casino" | Same taxonomy: they automate use and erode the sense of control (Monge Roffarello et al. 2023) | Not used: sessions end, and the summary is a stopping point. |
| Guilt or urgency (countdowns, "at risk", sad mascot) | Nagging and false urgency (TODAY_RESEARCH §7) | Not used. |

## Anti-patterns kept out on purpose (§2)

- No word-bank tapping as a main mode: tiles (E26) are a scaffold only and
  are always followed by typed translation (E27) of the same sentence.
- No listen-and-repeat drills (R4), no multiple choice as the end point
  (R5), no leagues, hearts or variable rewards (R10 as amended 2026-12-01).
- Speaking results never touch the schedule: recognisers are too noisy to
  be trusted with it (§5 E12).
