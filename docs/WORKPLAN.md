# Workplan: optimise and finish (docs/OPUS_PROMPT.md)

Status: `todo` · `doing` · `done` · `skipped – reason` · `needs Mac – reason`.

Phases 0–2 started in the **cloud container** (no Android SDK or device)
and continued on the Mac on 2026-09-30, with the `Pixel_9_API_36`
emulator and Yavor's Xiaomi (wireless adb). Host numbers in
`docs/PERF_LOG.md` are for before/after comparison on the same machine
only.

A fresh session resumes by reading this file, `docs/PERF_LOG.md`,
`docs/HANDOFF.md` and `git log --oneline -20`, then running the gates.

## Phase 0: Orient and baseline

| Task | Status |
|---|---|
| Load skills, read HANDOFF / DECISIONS / CONTENT_GUIDE, create WORKPLAN | done |
| Gates confirm the starting state | done – 0 issues, 367 pass, 40 drift warnings |
| Find device (`adb devices -l`) | done – emulator-5554; Xiaomi 25113PN0EG over wireless adb (see HANDOFF) |
| Startup baseline (`--trace-startup`, 5× `am start -S -W`) | done – release TTID 1.26–1.29 s at `7adb8dd` (emulator); `tool/perf_startup.py` |
| Frame benchmark written (`integration_test/perf_session_test.dart`, `test_driver/perf_driver.dart`) | done – path proven headless by `test/benchmark/perf_scenario_test.dart` |
| Frame baseline run | done – emulator, after fixing the harness (it captured only the last second); `tool/perf_frames.py` |
| 1-year data-path benchmark (`test/benchmark/one_year_test.dart`) | done – baseline in PERF_LOG |
| Size baseline | done for fonts/content; APK size quoted from the Mac build |

## Phase 1: Correctness

| Task | Status |
|---|---|
| W1 cross-event race in SessionBloc (test first) | done – real bug: Continue + Finish saved the answer twice; one sequential handler |
| W5 Stopwatch for response time; Clock in word detail | done – no `DateTime.now()` left in `lib/` outside `core/time` |
| Test DB leak in `test/helpers/fakes.dart` | done – drift warnings 40 → 0 |
| Smoke integration test on the emulator | done – passes |

## Phase 2: Startup (W4)

| Task | Status |
|---|---|
| Parallel independent startup reads | done – settings and content load together (`bootstrap.dart`) |
| Content parse in `Isolate.run` | skipped – reverted: startup awaits the parse before the first frame, so an isolate cannot make it earlier; no gain on host or emulator TTID |
| Orphan scan as one SQL statement | done – distinct item ids only, second query only when something is orphaned: 30.2 → 4.4 ms; new test in `srs_usecases_test.dart` |
| Launch/splash colours, light + dark, pre-12 + 12+ | done – `app_background` colour + `values-v31` / `values-night-v31` |
| TTID before/after on device, no white flash | done – emulator 1.3 s release (no change vs `7adb8dd` on an empty DB), Xiaomi 0.32–0.48 s; frame-by-frame flash check on the phone still to do |

## Phase 3: Data path at scale (W2, W3)

| Task | Status |
|---|---|
| Fix load paths over budget (benchmark-driven) | done – SQL aggregates: Progress UI stall 17.7 → 6.5 ms, Today 7.9 → 6.2 ms (Mac, background SQL) |
| `idx_logs_item` + schema v2 migration + migration test + v1 backup import test | skipped – false alarm: `attemptsForItem` has no production caller; no schema change |
| W3 ProgressChanges fan-out | done – hidden tabs reload when shown (`ReloadWhenShown`); 4 reloads → 1 |

## Phase 4: Frames

| Task | Status |
|---|---|
| Re-run frame benchmark, fix misses | done – Xiaomi at 120 Hz: build 90th/99th 5.0/9.1 ms, raster 1.5/3.1 ms, 1.6% over 8.3 ms, none over 16.7 ms; no code change. `tool/perf_frames.py` made safe (it never lets `flutter drive` install or uninstall) |

## Phase 5: Release engineering and size (W6, W7)

| Task | Status |
|---|---|
| W7 key.properties signing with debug fallback | done – keystore creation is Yavor's (HANDOFF → Signing) |
| W7 documented release command with `--obfuscate --split-debug-info` | done – 24.67 → 23.30 MB; enum names safe |
| W6 fonts: drop unused weights, subset, coverage test | done – all four weights are used; subset 2,533 → 731 KB, cmap coverage test |
| W6 timezone data file | skipped – not worth it: `latest_10y` ends ~2030, then the reminder would drift at DST |
| Final release APK + checks (permissions, 16 KB, badging, apksigner, size), App Bundle | done – 22.47 MB, no INTERNET, 16 KB aligned, min 24 / target 36, debug key until Yavor's key exists; AAB builds |

## Phase 6: Android platform checks

| Task | Status |
|---|---|
| "My card" back with unsaved input (code + test) | done – real bug: Back discarded typed input silently; now "Discard this card?" unless nothing changed |
| Edge-to-edge (3-button and gesture navigation) | done – real bug: last rows of pushed pages under the nav bar; fixed with `withBottomInset`, test + emulator screenshots |
| Backup via share sheet and file picker on the phone | done – Yavor's export → uninstall → import on 2026-10-01: same due count (40) and answers (53) after |
| Predictive back (gesture navigation, Android 16) | done – the back swipe asks "Finish this session?" and "Discard this card?" (after closing the keyboard); no change needed |
| Font scale 2.0 (emulator) | done – real bug: chart date labels clipped (2 px at 1×, half at 2×); now measured. Other screens wrap and grow without overflow |
| TTS voice, STT permission flow, reminder on HyperOS, TalkBack | todo – needs Yavor's hands |

## Phase 7: Finish and hand off

| Task | Status |
|---|---|
| §13 Definition of Done walk | done – table below; two proofs were missing and were added (restart persistence, speaking never reaches FSRS) |
| W8 stale docs; HANDOFF, DECISIONS, README, WORKPLAN | done – cloud-host statements, the wrong "UTC offset" reminder claim, test counts, status |
| W9 smaller items | done – speech `listenWhen` (3 → 0 TTS calls); Library search 3.4–4.4 ms with 300 own cards: no debounce; `Opacity` static: left |
| `code-review-graph update` | done – 2026-10-01 |
| Memory file `~/.claude/projects/-Users-yavor/memory/stufe-german-app.md` | done – 2026-10-01 |
| Next-feature recommendation (accusative) in HANDOFF | done – HANDOFF → Next steps |

## Brief §13: Definition of Done (walked 2026-10-01)

| Item | Status | Proof |
|---|---|---|
| Every §9 item in content; integrity test passes | done | `test/content/brief_coverage_test.dart`, `content_integrity_test.dart` |
| 27 exercise types implemented, reachable, tested, per the §5.1 matrix | done | `grammar_exercises_test` (every card × stage × plan), `generators_test`, `exercise_widgets_test`, `topic_sessions_test` |
| FSRS persists across restarts; previews show; leeches handled | done | `app_database_test` (file closed and reopened: card identical, added 2026-10-01), `fsrs_scheduler_adapter_test` (previews), `leech_flow_test` |
| Today → session → summary with no dead ends; retry queue; "I knew it" | done | `app_flow_test`, `smoke_test`, `session_bloc_test`, `integration_test/app_smoke_test.dart` on the emulator |
| TTS voice rotation; graceful without German TTS/STT; speaking never affects the schedule | done in code, voice by hand pending | `speech_availability_cubit_test` (rotation, no voice), `session_bloc_test` ("Say it" leaves card and log untouched, added 2026-10-01); real voices: Yavor |
| Release APK without INTERNET | done | `aapt2 dump permissions` on every release build (PERF_LOG, HANDOFF) |
| Backup export/import round-trips | done | `backup_test` (identical due dates); on the phone 2026-10-01 |
| Format, analyze, tests; integration test on the emulator | done | CI on every push; smoke test on `Pixel_9_API_36` |
| Light and dark themes; TalkBack labels; 1.6× text | done in tests, TalkBack by hand pending | `accessibility_test` (both themes, 1.6×), 2.0× on the emulator; TalkBack on the phone: Yavor |
| DECISIONS, RESEARCH, CONTENT_GUIDE, HANDOFF current | done | updated 2026-10-01 (W8) |
| Release APK built; path and sideloading explained | done | README → "Installing on a phone", HANDOFF → Signing |

## Done outside the plan (2026-09-30)

Library article badges on one line (`GenderBadge.slotWidth`), "1 entry"
counts, the duplicate y-axis label on Progress charts, README with
screenshots, CI (`.github/workflows/ci.yml`), `main` as the only branch.

## Next session: start here

Read this file, `docs/PERF_LOG.md`, `docs/HANDOFF.md` and
`git log --oneline -20`, then run the gates.

**Since 2026-10-23 the main line of work is the cloud plan** (Accounts,
sync and Stufe Studio, below; `docs/CLOUD_DECISION.md`): start at the
first phase that is not `done`. The list below is the earlier plan.

Left, in order:

1. **Hands-on phone checks with Yavor** (Phase 6): a German TTS voice and
   how it sounds, the microphone permission and offline recognition, the
   reminder firing on HyperOS (and after a reboot), TalkBack through a
   session. Guide him step by step; check results over wireless adb.
2. **Per-screen benchmark on the phone**: time from tap to content for
   Today, Learn, a topic, Library, a word page, Progress, Settings, the
   start of a session and its summary, with a year of data, for the
   commit before the pass (`7adb8dd`) and the current one. Use the safe
   install path of `tool/perf_frames.py`; never `flutter drive` installs.
   **Done 2026-10-04** (#11): `tool/perf_screens.py`, results in
   PERF_LOG → Per-screen, raw runs in `docs/perf_data/`.
3. **The final performance report** (Yavor wants graphs and per-screen
   before → after data): from `docs/PERF_LOG.md` plus step 2.
   **Done 2026-10-06** (#12): https://claude.ai/artifact/Vt37YvytxPh43y5ZTrbHFa, source `docs/perf_report.html`.
4. Then features: Lesson 2 (needs his PDFs) or the accusative (HANDOFF).

**Pronunciation audio:** the research is done (section below); it waits
for Yavor's listening ratings, then `docs/TTS_IMPLEMENTATION_PROMPT.md`.
The reminder check passed on the phone (permission, delivery at 20:28,
next day scheduled); the voice, microphone and TalkBack checks continue
after the audio work.

## Pronunciation audio research (2026-10-02, `docs/TTS_RESEARCH_PROMPT.md`)

Yavor judged every German voice on his phone unacceptable (2026-10-01).
Research only, no app code changed. Results: `docs/TTS_RESEARCH.md`,
contract: `docs/TTS_DECISION.md`, kit: `tool/tts_research/`.

| Task | Status |
|---|---|
| Exact list of what the app can speak (real curriculum + every generator, 64 seeds) | done – 1,658 German strings, 16,628 chars; 32 and 64 seeds identical |
| Bug: English titles spoken by the German voice | found – 30 `GenderRule` / `SequenceSet` titles (word page, SequenceSet intro); fix with the audio work |
| Prices, terms, licences (Google, Azure, Polly, ElevenLabs, OpenAI, Piper voices, M-AILABS, Qwen3, Chatterbox, Commons) | done – sources with dates in `docs/TTS_RESEARCH.md`; every cloud option fits a free tier |
| Test set (42 items with reference IPA) | done – `tool/tts_research/testset.json` |
| Local renders: 8 Piper voices, Chatterbox V3 ×2, Qwen3-TTS ×2, human letters | done |
| Proxy scores (Whisper large-v3, wav2vec2 phones, vowel length, loudness) | done – Piper wrong on isolated words; generative models hallucinate on single letters, right on words and sentences |
| Carrier-sentence fix for letters and minimal pairs (Qwen3) | done – minimal-pair words clean (WER 0.0), letters need human review |
| Full-set size per format | done – 3.94 MB per voice at Opus 24 kbps (Piper pace; Qwen3 ≈ 5.5 MB) |
| Playback package APK cost | done – just_audio +0.71 MB, flutter_soloud +4.00 MB, audioplayers +0.17 MB |
| Human-recording coverage | done – 82 % of words, 0/30 letter names via Wikidata |
| Blind listening page | done – `tool/tts_research/listen.html` (42 items × 8 options) |
| Cloud renders (Google / Azure / Polly) | needs Yavor – script ready, keys only from his environment |
| Listening ratings | needs Yavor |
| Tap-to-sound latency on a device | todo – acceptance check of the implementation |
| `docs/TTS_RESEARCH.md`, `docs/TTS_DECISION.md` | done – commit 753c4fe |

## GitHub setup (2026-10-02)

Researched GitHub's plans and features, then set the repository up for
the Free plan with a private repo (see DECISIONS → GitHub setup and
`CONTRIBUTING.md`).

| Task | Status |
|---|---|
| Research: plans, rulesets, scanning, Dependabot (pub), Actions billing and hardening, issue forms, Projects, Claude Code Action | done – sources in DECISIONS → GitHub setup |
| Repo settings: squash only, delete merged branches, update branch, topics, description, wiki and discussions off | done |
| Dependabot alerts and security updates; `dependabot.yml` (pub weekly, Actions weekly, Gradle monthly, grouped) | done |
| Actions policy: allow-list and SHA pinning required; read-only token | done |
| CI rebuilt: path-filtered parallel jobs, `--fatal-infos`, coverage table, release APK gates, actionlint + zizmor, `ci-ok` | done |
| Security workflow: gitleaks (history clean; one false positive allow-listed), OSV-Scanner (0 vulnerabilities in 162 packages) | done |
| Claude review, `@claude`, commit rating | done – `CLAUDE_CODE_OAUTH_TOKEN` set 2026-10-02 |
| Dependabot patch auto-merge | done |
| Issue forms (6), labels as code, PR template, CODEOWNERS, SECURITY.md, CONTRIBUTING.md | done |
| `.gitattributes`, `.editorconfig`, `.gitleaks.toml`, local hooks (`tool/githooks`) | done |
| Release flow: `tool/release.sh`, Release workflow, notes by area | done |
| Milestones and the first issues from WORKPLAN / HANDOFF / TTS decision | done |
| Project board "Stufe" | done – https://github.com/users/YYN192/projects/2 (`tool/github/create_board.py`); views and built-in workflows set in the browser |

## Bundled audio as an option (2026-10-03)

Yavor rated the listening page (Qwen3 won) and asked for the audio as a
switchable option, with the phone voice kept as the default.

| Task | Status |
|---|---|
| Listening ratings decoded and written into `docs/TTS_RESEARCH.md` | done (#2) |
| Open questions answered (optional source, phone default, two voices) | done (#3) |
| Design-then-clone voices verified (same speaker across clips) | done (#4); reference clips in `tool/tts/voices/` |
| Render pipeline `tool/tts/` (enumerator, render, gate, carrier cut, pair joins, fallback) | done (#5): 1,640 strings, 3.79 MB |
| Playback service (`just_audio`), Settings → Voice, routing, licence credit | done (#6) |
| English titles no longer spoken | done (#8) |
| Tests: routing, settings, manifest, coverage, current list | done: 418 pass |
| Emulator: switch, preview, word page normal + slow, player reuse | done |
| Listen to letters and the 18 held-back strings | needs Yavor (#7) |


## Today redesign (2026-10-06, `docs/TODAY_DECISION.md`)

The research and the approved decision are in `docs/TODAY_RESEARCH.md`,
`docs/TODAY_DECISION.md` (Variant W: R10 amended) and
`docs/today_concepts.html`. Before/after screenshots go to
`build/today_redesign/{before,after}/`.

| Task | Status |
|---|---|
| Phase 0: before screenshots, Today load baseline (Mac benchmark, emulator per-screen), list of tests and strings | done: 14 screenshots, PERF_LOG baseline; Today's tests find the button by the text "Start session" (app_flow, edge_to_edge, library_flow, accessibility, tab_reload, settings_flow, smoke/screen/perf/grammar scenarios), strings_test checks `todaySummary` |
| Phase 1: domain (`features/today/domain`): plan, re-entry pacing, estimate, week and page count, surface German, table-driven tests | done: 62 tests; content `todaySurface` + `newNoun` (content 1.4.0) |
| Phase 2: data: SQL aggregates, `catchup` and `weak` session kinds, settings `weeklyTarget` and `reminderOfferShown`, content `todaySurface` and `newNoun` | done: 6 aggregates (7 tests), session kinds (3 tests), backup round trip with the new kinds and settings, integrity checks, Settings → Days a week |
| Phase 3: presentation: sealed states, the page, wide layout, motion, a11y | done: new cubit (sealed states, 13 parallel reads), page + widgets, 7:5 wide layout, strike/ring/hero motion off with reduced motion; tests now find Today's button by `TodayPage.primaryKey` |
| Phase 4: `quick_actions` shortcut; one-shot reminders with projected counts | done: launcher "Just 5 minutes" (pace-based limit), 7 one-shot reminders with real counts, rescheduled at start, settings change, import and after every session; 10 tests |
| Phase 5: tests at 1.0×/2.0×, light/dark, phone/wide; app flow; integration smoke on the emulator; after screenshots; perf after; release build checks | done: 643 tests; integration smoke passes on the emulator; Today load 11.5/6.4 → 11.8/6.3 ms (interleaved); emulator first frame 62.8 → 52.5 ms; APK +80 KB, no INTERNET, 16 KB aligned, release key; TalkBack order and the shortcut checked on the emulator; `build/today_redesign/compare.html` |
| Phase 6: BRIEF §3.1 + R10, RESEARCH.md rows, DECISIONS, HANDOFF, CONTENT_GUIDE | done |
| Phone install (needs a fresh backup from Yavor first) | waiting for Yavor |
| Release (`tool/release.sh`, pushes and publishes) | waiting for Yavor |

## НОИТ 2026/27 timeline (2026-10-17)

Stufe is Yavor's НОИТ 2026/27 project: група VIII–X, направление „Софтуерни
приложения“ (up to two students per project). The NASA Space Apps Challenge
is a separate event and has nothing to do with Stufe.

The НОИТ dates come from МОН order РД09-3344/31.08.2026. The 2026/27 НОИТ
regulation is not out yet (2025/26's came on 04.11.2025); dates marked *est.*
follow last year's pattern and must be confirmed once it is published.

| Date | НОИТ stage |
|---|---|
| ~09.12.2026 *est.* | Register the idea project on edusoft.fmi.uni-sofia.bg (name, supervisor, annotation, group) |
| by 12.12.2026 | Municipal round: defend the idea before the school commission |
| ~24.02.2027 *est.* | Signed declarations (annexes 2–4) on paper to the school commission |
| ~28.02.2027 *est.* | Upload source and executable, documentation (annex 1), presentation, install/uninstall guide |
| by 06.03.2027 | Regional round: public defence and demo |
| ~mid-April 2027 *est.* | Finalists published |
| 07–10.05.2027 | National round: 1-hour individual test + 20-minute defence |

The regulation calls publishing a mobile app in its official store good
practice, so a Google Play listing is part of the submission milestone.

GitHub milestones carry the due dates. `~/school-tasks/stufe_sync.py` copies
them into Yavor's main Google Calendar as Lavender all-day events and every
open issue into the "Stufe" task list each evening, so set dates on
milestones, not in the calendar.

| Milestone | Due | Contents |
|---|---|---|
| Pronunciation audio | 30.11.2026 | #7 |
| NOIT: idea project | 06.12.2026 | annotation, registration, school defence |
| Phone checks | 20.12.2026 | #9, #10 |
| Lesson 2 | 31.01.2027 | #13 |
| Feature freeze | 14.02.2027 | only fixes after this date |
| NOIT: submission | 21.02.2027 | documentation, presentation, install guide, Play listing, declarations |
| NOIT: national version | 01.05.2027 | regional jury feedback, final upload |

## Accounts, sync and Stufe Studio (2026-10-23, `docs/CLOUD_DECISION.md`)

Yavor approved optional accounts with sync on Supabase Cloud, the
ZimaBlade for backups, and Stufe Studio as the content management system.
The design, the content-change rules and the sources are in
`docs/CLOUD_DECISION.md`; the brief change is in `docs/DECISIONS.md`.

Hours assume Claude Code writes most of the code and Yavor reviews and
tests on the phone. They are estimates, not measurements; log the real
hours per phase here as each one closes.

| Phase | Dates | Hours | Contents | Status |
|---|---|---|---|---|
| C0 Decision and docs | 23.10 | – | `CLOUD_DECISION.md`; BRIEF §1 amended; DECISIONS; CONTENT_GUIDE §7; this plan | done |
| C1 Local groundwork | 26.10–15.11 | 10–15 | Drift schema v2: UUIDs for append-only rows, `userId`, `updatedAt`, `deletedAt`, migration tests; item `rev`, `retired`, pack `redirects` in the parser; the answer fields of each kind and bank; the validator compares a version with the last one | todo |
| C2 Supabase and accounts | 16.11–06.12 | 20–30 | EU project; tables mirroring Drift; row-level security and its tests; email and Google sign-in; Settings → Account, delete account, age band and consent; privacy page; `INTERNET` and every no-INTERNET gate updated together (DECISIONS lists them); daily keep-alive; ZimaBlade nightly backup and a first restore test | todo |
| C3 Sync | 07.12–10.01 | 40–60 | Offline queue, push and pull, the per-table rules, per-device settings list; tests that sync two simulated devices offline and back; phone and emulator on one account | todo |
| C4 Content packs | 11.01–24.01 | 25–35 | Packs in Supabase, download, SHA-256, apply in one transaction, rollback; the card rules of §7; bundled content stays the floor; Lesson 2 ships as the first pack | todo |
| C5 Stufe Studio v1 | 11.01–07.02 | 35–50 | Flutter web, admin and reviewer sign-in; parser and validator in a shared package; nouns, verbs, words, phrases, sentences; exercise preview; draft → approval → publish | todo |
| C6 Web version | 25.01–07.02 | 20–30 | The app on the web for iPhones and laptops: Drift on the web, audio, speaking degrades as with no recognizer; tablet layouts | todo |
| Feature freeze | 14.02 | – | Only fixes after this date | – |
| C7 Pilot and hardening | 01.02–21.02 | 15–25 | Pilot with the classes (Android from 01.02, web from 08.02); school approves the privacy text first; security pass, sign-in rate limits; test accounts for the three roles; НОИТ documentation of the architecture; real usage numbers for the documentation | todo |
| C8 After the upload | 01.03–01.05 | 40–60 | AI lesson drafts with reviewer approval; the audio queue to the Mac; Windows, macOS and iPad builds; uptime check through the НОИТ window | todo |

**Budget.** C1–C6 is 150–220 hours in the 16 weeks to the freeze, about
**9–14 hours a week**, on top of Lesson 2, the audio checks (#7) and the
phone checks (#9, #10). Yavor's weekly hours are not known yet; if they
are below about 9, cut in this order: the web version (C6) to after the
upload, then Studio v1 down to nouns only.

**Milestones** (created on GitHub on 2026-10-23; `stufe_sync.py` copies
their dates into the calendar):

| Milestone | Due | Contents |
|---|---|---|
| Accounts (#11) | 06.12.2026 | C1, C2 |
| Sync (#12) | 10.01.2027 | C3 |
| Content packs and Studio (#13) | 07.02.2027 | C4, C5, C6 |
| Pilot (#14) | 21.02.2027 | C7 |

The НОИТ idea annotation (due 06.12) describes accounts, sync, the three
roles and Studio. The server must stay reachable from about 27.02 to
10.06.2027, with working test accounts (`docs/CLOUD_DECISION.md` → НОИТ).
