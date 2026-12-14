# Versions

One row per release, appended by `tool/release.sh` (through
`tool/release_log.py`). Sizes are from the arm64 release APK attached to
the GitHub release; "Audio" is the uncompressed Stufe-voice clips inside
it. Kept for the final performance report; per-change measurements are in
`docs/PERF_LOG.md`.

| Version | Date | Tag commit | APK | libapp.so | Audio | Content | Tests | Commits |
|---|---|---|---|---|---|---|---|---|
| 1.0.0 | 2026-10-02 | `8abd2f6` | 22.54 MB | – | 0.00 MB | 1.0.0 | 399 pass, 2 skipped | 65 |
| 1.1.0 | 2026-10-04 | `6ef308d` | 27.59 MB | 7.73 MB | 3.79 MB | 1.0.0 | 418 pass, 2 skipped | 6 |
| 1.2.0 | 2026-12-12 | `2b1a1dc` | 27.48 MB | 8.13 MB | 3.79 MB | 1.4.0 | 1085 pass, 4 skipped | 99 |
| 1.2.1 | 2026-12-14 | `d7a8300` | 27.53 MB | 8.13 MB | 3.79 MB | 1.4.0 | 1232 pass, 4 skipped | 15 |

## 1.2.1

Docs 6, Practice 3, Release 2, Settings 2, Speech 1, CI 1

- Release: 1.2.1 (1.2.0+4 → 1.2.1+5)
- Docs: add the 1.2.1 release highlights
- Settings: show the GPL notice and source address on About (#115)
- Docs: bring the policy docs in line with a public repository (#114)
- Practice: leave long pauses out of the session time (#111)
- Docs: add the tutor-chat contract, fixtures and domain fakes (#99)
- Settings: use the subtitle "One step ahead of forgetting" (#97)
- Practice: make a whole session usable with TalkBack (#98)
- Speech: remember a refused microphone, keep offline recognition (#108)
- Docs: say the promo site deploys from main (#109)
- Docs: bring the architecture and jury documentation up to date (#95)
- Practice: bundle the answer sounds so they play (#105)
- CI: fix git hook setup in worktrees (#107)
- Docs: make the promo page's phones larger on desktop (#93)
- Release: log 1.2.0 (size, tests, commits)

## 1.2.0

Docs 31, Today 16, Practice 11, CI 5, Deps 4, Release 3, Build 3, Test 3, Progress 3, Perf 3, CI deps 2, SRS 2, Settings 2, Content 1, Android deps 1, Speech 1, Learn 1, Library 1, Tool 1, Backup 1

- Release: 1.2.0 (1.1.0+3 → 1.2.0+4)
- Docs: add the promo site in site/ (#90)
- Deps: Bump build_runner from 2.16.1 to 2.17.1 in the pub-minor group across 1 directory (#72)
- Build: upgrade Flutter from 3.47.5 to 3.50.3 (#89)
- CI: drop shell redirections before reading guard arguments (#86)
- Docs: plan the backend, Bulgarian UI and AI tutor (#85)
- Docs: a Bulgarian jury guide, a docs map and a fresh changelog (#80)
- Today: test the bottom bar motion and record the decision (#78)
- Docs: refresh the user guide and screenshots for the new type system (#76)
- Docs: add the v1.2.0 release highlights (#74)
- Today: animate the bottom bar icon swap and add a tab tick
- Build: Stufe Serif and Stufe Sans type system, German in serif (#71)
- Deps: Bump drift_dev, fl_chart and go_router (#66)
- CI: never clobber the files of a published release (#70)
- CI: draft-first releases with learner notes and a verified publish (#68)
- Deps: Bump equatable from 2.1.0 to 3.0.0 (#37)
- Docs: export the Stufe cloud sessions into the AI log (#62)
- Content: return Err when a user item kind cannot be saved (#63)
- Docs: add a НОИТ compliance knowledge base and project skills (#60)
- Docs: complete the НОИТ AI declaration (#57)
- Docs: recheck the НОИТ documentation against the regulation (#55)
- CI: enforce the agent workflow with hooks and a PR links check (#47)
- Docs: make the НОИТ regulation the central guideline (#53)
- Docs: record the product vision, update the brief and plan (#51)
- Android deps: Bump the gradle group in /android with 3 updates (#33)
- CI deps: Bump the actions group across 1 directory with 3 updates (#40)
- Speech: replace 31 rejected clips and approve all 144 (#50)
- Docs: refresh the AI log for the 2026-12-02 compliance session
- Docs: refresh the AI log and keep its not-exported count
- Build: open the Stufe cmux workspace with New Workspace
- Docs: document the AI development system
- Docs: sync NOIT records, changelog and AI log after merges
- Merge branch 'test/unit-test-design' into ui/overhaul
- Merge branch 'docs/viktor-contributor' into ui/overhaul
- Merge origin/main (PR #44 already in ancestor 6717610)
- Docs: НОИТ 2026-27 compliance, GPL-3.0 licence and AI log
- Practice: motion, sound, haptics and Tapworthy layout
- Learn: UI overhaul part 2 and free agent tooling
- Today: streak, XP, new design system and interface patterns (#44)
- Practice: record and test the vibration on each verdict
- Practice: test the leech swipe-away and a session across midnight
- Today: test the reminder tap with nothing due; note unmeasured loads
- SRS: move xpFor next to Verdict to break a feature cycle
- Settings: reminder tap listener survives a failed plugin start
- Test: scenario helpers follow the dialog-free session exit; XP timed
- SRS: XP only for graded first attempts, SQL built from xpFor
- Practice: Don't know on typed answers
- Today: review fixes for the streak, XP and reminder tap
- Progress: keep chart tooltips inside the chart
- Docs: Designing Interfaces read in full and mapped, pattern by pattern
- Practice: interface patterns from Designing Interfaces
- Docs: Hooked read in full and mapped to Stufe, principle by principle
- Settings: a tapped reminder opens a session directly
- Practice: milestones, memory-hook links and a long-session note
- Today: saffron seed, ink chart bars, 'day streak' label; screenshots
- Docs: workplan and handoff for the streak, XP and UI overhaul
- Practice: no ≤ in a comment the font subset test scans
- Progress: redesigned page with streak and XP summary
- Practice: redesigned session, feedback and summary
- Today: redesigned page with streak and XP
- Today: new design system tokens and shared components
- Progress: streak and XP from existing study data
- Docs: amend R10 for a streak and XP; engagement research
- Library: remove five unused members
- Docs: Viktor Devanathan joins as contributor
- Merge main into test/unit-test-design
- Test: unit tests check one behaviour each, with I/O isolated
- CI deps: Bump the actions group across 1 directory with 4 updates (#26)
- Docs: plan, handoff and README follow the cloud plan
- Deps: Bump the pub-patch group across 1 directory with 2 updates (#29)
- CI: guard test expects a HEAD push to be blocked on main
- Docs: shared Claude Code setup for contributors (#28)
- Docs: cloud plan milestones created on GitHub
- Docs: accounts, sync and Stufe Studio plan
- Test: Today contrast checks in the test font, so they pass on Linux
- Docs: НОИТ 2026/27 timeline in the workplan
- Today: the same app bar as every tab; page number under the date
- Tool: compare the weeks before and after the new Today
- Docs: Today redesign in the brief, research, decisions and handoff
- Today: TalkBack reads the page in order
- Today: keep the load within 10% of before
- Today: tests for every state, the estimate, catch-up and the flow
- Today: launcher shortcut and reminders that say what is due
- Today: the notebook page, one action, catch-up plan and the week
- Today: SQL aggregates, catch-up and weak sessions, weekly target
- Today: plan, catch-up pacing and German header as pure domain logic
- Docs: Today research recommends a notebook page with one action
- Docs: Learn first-open regression traced: within noise, not code
- Backup: export, read and restore off the UI isolate
- Practice: accusative pronouns (mich, dich, ihn …) in E28
- Perf: E28/E29 checked on the emulator; cubits stop emitting after close
- Release: log every version in docs/VERSIONS.md
- Practice: the Perfekt (haben/sein + Partizip II) as a facet and E29
- Practice: the accusative (den, einen, keinen) as a facet and E28
- Docs: performance report with graphs, published as an artifact
- Docs: flutter_tts stays at 4.2.5; fallback if Flutter rejects its KGP
- Perf: --compare prints – for a missing timing instead of crashing
- Perf: per-screen tap-to-content benchmark, before/after on the phone
- Release: gate on debug info in libapp.so, strip flag, crash-trace recipe

## 1.1.0

Docs 2, Release 1, Audio 1, Speech 1, Content 1

- Release: 1.1.0 (1.0.0+2 → 1.1.0+3)
- Docs: README describes the optional Stufe voices
- Docs: Stufe voices, listening results, render workflow
- Audio: render pipeline and 1,640 bundled clips (3.8 MB)
- Speech: optional Stufe voices from clips bundled in the app
- Content: gender rules and sequences never speak their English titles

## 1.0.0

The first release: milestones M0–M7 and the optimisation pass. libapp.so was not measured (APK built before the release log existed).

CI 6, Release 4, Docs 4, Progress charts 2, Android deps 1, Board 1, Hooks 1, Issues 1, Security 1, Repo 1, TTS research kit 1, TTS research 1, Phase 7 1, Edge to edge 1, Settings 1, HANDOFF 1, My card 1, Phase 3 findings 1, Progress and Today 1, Library 1, Frame benchmark 1, Faster startup 1, Phase 0 1, M7 (docs) 1, M7 (icon) 1, M7 (smoke test) 1, M7 (a11y + tests) 1, M7 (my cards) 1, M6 (library) 1, M6 (progress) 1, M6 (settings) 1, M6 (backup layer) 1, M5 1, M4 1, M3 1, M3 (domain) 1, M2 1, M1 1, M0 1

- Release: 1.0.0 (1.0.0+1 → 1.0.0+2)
- Release: release commits use the Area: subject style
- Release: attach the Mac-signed APK to each GitHub release
- Android deps: Bump the gradle group across 1 directory with 4 updates (#19)
- CI: commit rating covers failed CI, root commits and logs its range
- CI: commit rating runs after CI on main
- Docs: Claude token and project board are in place
- Board: script that builds the Stufe project from the labels
- CI: own Flutter setup so every nested action is SHA-pinned
- CI: change detection works on pushes to a private repo
- Hooks: gitleaks prints only when it finds something
- Docs: how work is tracked and checked on GitHub
- Release: tagged versions with notes grouped by area
- Issues: six forms, labels as code, PR template
- CI: Claude reviews PRs, answers @claude and rates every push to main
- Security: gitleaks and OSV-Scanner, Dependabot, patch auto-merge
- CI: parallel path-filtered jobs, coverage, release APK gates, workflow lint
- Repo: line endings, editor config, gitleaks rules, local git hooks
- Docs: README, handoff, workplan and perf log current; audio research logged
- TTS research kit: scripts, test set, scores and listening page
- TTS research: bundle Qwen3-TTS audio, phone voice only for own cards
- Prompts for researching and implementing better German pronunciation
- Phase 7: docs current, Definition of Done walked, two missing proofs
- Progress charts: reserve the space the labels actually need
- Edge to edge: pushed pages end above the navigation bar
- Settings: only voice changes reach the TTS engine (W9)
- HANDOFF: the release key exists; record its public fingerprint
- My card: ask before Back throws away what was typed
- Docs: Phase 4 and 5 results, release recipe in the README
- Subset Noto Sans to what the app shows and the learner types (W6)
- Release signing from key.properties, obfuscated release recipe (W7)
- Frame benchmark that is safe on a phone; first numbers from the Xiaomi
- Phase 3 findings: no index needed, nothing on a screen grows with time
- Reload hidden tabs when they are shown, not on every change (W3)
- Progress and Today: aggregate statistics in SQL, not in Dart
- Progress charts: no duplicate label at the top of the y-axis
- README with screenshots, CI workflow, main as the branch name
- Counts read "1 entry", "1 review due", not "1 entries"
- Library: article badges on one line, same height, words aligned
- Count speech attempts in SQL instead of loading every row
- Launch screen in the app's colours; drop the background content parse
- Frame benchmark: capture the whole scenario, like the app runs it
- Commit the Flutter-generated CocoaPods files for iOS and macOS
- Add the optimise-and-finish prompt for the next Opus 5.5 session
- Move app to repo root (repo now lives at ~/StudioProjects/german_learning_app)
- Faster startup: parallel loads, background content parse, cheap orphan scan
- Fix double-saved answer on Finish; timing via Stopwatch and Clock
- Phase 0: 1-year data-path benchmark, frame benchmark, WORKPLAN, PERF_LOG
- M7 (docs): RESEARCH.md with verified links, final HANDOFF, README
- M7 (icon): three-step staircase in the gender colours
- M7 (smoke test): fresh install → session → summary → Progress → backup
- M7 (a11y + tests): accessibility checks on every screen, leech flow test
- M7 (my cards): add, edit and delete your own nouns and flashcards
- M6 (library): words with search and filters, word detail, tables, Sound lab
- M6 (progress): reviews, true retention, forecast, mastery, slow items, leeches
- M6 (settings): backup export/import UI, reset progress, daily reminder
- M6 (backup layer): export/import format, drift repository, round-trip tests
- M5: grammar exercises E06 and E13–E27, topic extras, article sprint
- M4: one-voice notice for minimal pairs, speech cubit tests
- M3: study sessions end to end, plus the listening exercises
- M3 (domain): grading, exercise ladder, generators and session builder
- M2: FSRS scheduling core with facets, unlock rules and drift storage
- M1: Unit 1 content as JSON, content entities and integrity tests
- Move the project to StudioProjects/german_learning_app
- M0: create Stufe Flutter skeleton in StudioProjects/stufe
