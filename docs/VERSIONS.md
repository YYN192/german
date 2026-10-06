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
