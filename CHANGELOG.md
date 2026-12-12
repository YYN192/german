# Changelog

Every change to Stufe, built from `git log` and the release tags. Nothing
here is added by hand: each line is a commit subject with its hash and
date. Releases are the tags `v1.0.0` and `v1.1.0`; everything after
`v1.1.0` is unreleased. Per-release sizes and test counts are in
[`docs/VERSIONS.md`](docs/VERSIONS.md).

"Unreleased" follows the history of `main` up to `9c34155`
(2026-12-10). Until `58503c8` (2026-12-02) that history came from
`ui/overhaul`, after merging `origin/main` (`ddf38e6`),
`docs/viktor-contributor` (`f5a0a9d`) and `test/unit-test-design`
(`4048517`).

To refresh it after new commits:
`git log --no-merges --reverse --format='%h %ad %s' --date=short v1.1.0..HEAD`.

## Unreleased

74 non-merge commits, 2026-10-04 to 2026-12-07, then 12 more to 2026-12-10 (up to `9c34155`).

### Docs

- flutter_tts stays at 4.2.5; fallback if Flutter rejects its KGP (`8ae6893`, 2026-10-06)
- Performance report with graphs, published as an artifact (`93a3543`, 2026-10-06)
- Learn first-open regression traced: within noise, not code (`e3cd2c2`, 2026-10-06)
- Today research recommends a notebook page with one action (`7836e45`, 2026-10-06)
- Today redesign in the brief, research, decisions and handoff (`486cb63`, 2026-10-07)
- НОИТ 2026/27 timeline in the workplan (`70b65a9`, 2026-10-17)
- Accounts, sync and Stufe Studio plan (`0420beb`, 2026-10-23)
- Cloud plan milestones created on GitHub (`87a7a96`, 2026-10-23)
- Shared Claude Code setup for contributors (#28) (`a9275ce`, 2026-10-26)
- Plan, handoff and README follow the cloud plan (`fbfaa9a`, 2026-10-26)
- Amend R10 for a streak and XP; engagement research (`fc48541`, 2026-12-01)
- Workplan and handoff for the streak, XP and UI overhaul (`ef35b15`, 2026-12-01)
- Hooked read in full and mapped to Stufe, principle by principle (`8247fa8`, 2026-12-01)
- Designing Interfaces read in full and mapped, pattern by pattern (`4199013`, 2026-12-01)
- Viktor Devanathan joins as contributor (`f5a0a9d`, 2026-10-27)
- НОИТ 2026-27 compliance, GPL-3.0 licence and AI log (`1567a69`, 2026-12-02)
- Sync NOIT records, changelog and AI log after merges (`dd10359`, 2026-12-02)
- Document the AI development system (`1bcfdb2`, 2026-12-02)
- Refresh the AI log and keep its not-exported count (`e5476e5`, 2026-12-03)
- Refresh the AI log for the 2026-12-02 compliance session (`5c57b90`, 2026-12-03)
- Record the product vision, update the brief and plan (#51) (`62afd81`, 2026-12-07)
- Make the НОИТ regulation the central guideline (`be6b3d5`, 2026-12-07)
- Add the noit-docs agent for the НОИТ structure and documentation (`9ea663c`, 2026-12-07)
- make the НОИТ regulation the central guideline (#53) (`d5e86db`, 2026-12-08)
- recheck the НОИТ documentation against the regulation (#55) (`c596eb6`, 2026-12-08)
- complete the НОИТ AI declaration (#57) (`d71ddbe`, 2026-12-08)
- add a НОИТ compliance knowledge base and project skills (#60) (`d0d16fd`, 2026-12-08)
- export the Stufe cloud sessions into the AI log (#62) (`3329b22`, 2026-12-09)

### Today

- Plan, catch-up pacing and German header as pure domain logic (`257ce11`, 2026-10-06)
- SQL aggregates, catch-up and weak sessions, weekly target (`b9d32ef`, 2026-10-06)
- The notebook page, one action, catch-up plan and the week (`332b6c1`, 2026-10-06)
- Launcher shortcut and reminders that say what is due (`f0d85d7`, 2026-10-06)
- Tests for every state, the estimate, catch-up and the flow (`9e3b0e1`, 2026-10-06)
- Keep the load within 10% of before (`dc1afb1`, 2026-10-06)
- TalkBack reads the page in order (`ecf3c3b`, 2026-10-07)
- The same app bar as every tab; page number under the date (`84f3cb2`, 2026-10-07)
- New design system tokens and shared components (`5928118`, 2026-12-01)
- Redesigned page with streak and XP (`f2d29e0`, 2026-12-01)
- Saffron seed, ink chart bars, 'day streak' label; screenshots (`a8d6f08`, 2026-12-01)
- Review fixes for the streak, XP and reminder tap (`d2fcb45`, 2026-12-01)
- Test the reminder tap with nothing due; note unmeasured loads (`945f073`, 2026-12-02)

### Practice

- The accusative (den, einen, keinen) as a facet and E28 (`5966028`, 2026-10-06)
- The Perfekt (haben/sein + Partizip II) as a facet and E29 (`cb3f92e`, 2026-10-06)
- Accusative pronouns (mich, dich, ihn …) in E28 (`421b2ed`, 2026-10-06)
- Redesigned session, feedback and summary (`7373e5c`, 2026-12-01)
- No ≤ in a comment the font subset test scans (`69e7c04`, 2026-12-01)
- Milestones, memory-hook links and a long-session note (`0262232`, 2026-12-01)
- Interface patterns from Designing Interfaces (`f39303a`, 2026-12-01)
- Don't know on typed answers (`a4502fb`, 2026-12-01)
- Test the leech swipe-away and a session across midnight (`a0a6166`, 2026-12-02)
- Record and test the vibration on each verdict (`6717610`, 2026-12-02)
- Motion, sound, haptics and Tapworthy layout (`c810dbb`, 2026-12-02)

### Perf

- Per-screen tap-to-content benchmark, before/after on the phone (`1fb0779`, 2026-10-04)
- --compare prints – for a missing timing instead of crashing (`f8f32b8`, 2026-10-06)
- E28/E29 checked on the emulator; cubits stop emitting after close (`f9ab707`, 2026-10-06)

### Progress

- Streak and XP from existing study data (`b5b0db2`, 2026-12-01)
- Redesigned page with streak and XP summary (`40f79ff`, 2026-12-01)
- Keep chart tooltips inside the chart (`3f2d60e`, 2026-12-01)

### Release

- Gate on debug info in libapp.so, strip flag, crash-trace recipe (`b98ad34`, 2026-10-04)
- Log every version in docs/VERSIONS.md (`fa46822`, 2026-10-06)

### SRS

- XP only for graded first attempts, SQL built from xpFor (`a6f6ed4`, 2026-12-01)
- Move xpFor next to Verdict to break a feature cycle (`fdf4cad`, 2026-12-02)

### Settings

- A tapped reminder opens a session directly (`71aaaed`, 2026-12-01)
- Reminder tap listener survives a failed plugin start (`36d087c`, 2026-12-02)

### Test

- Today contrast checks in the test font, so they pass on Linux (`bac81d9`, 2026-10-23)
- Scenario helpers follow the dialog-free session exit; XP timed (`e2c7851`, 2026-12-02)
- Unit tests check one behaviour each, with I/O isolated (`4048517`, 2026-10-27)

### Backup

- Export, read and restore off the UI isolate (`cbbc7ed`, 2026-10-06)

### CI

- Guard test expects a HEAD push to be blocked on main (`7289478`, 2026-10-26)
- enforce the agent workflow with hooks and a PR links check (#47) (`7aacd86`, 2026-12-08)
- draft-first releases with learner notes and a verified publish (#68) (`afedc44`, 2026-12-09)
- never clobber the files of a published release (#70) (`8c4471a`, 2026-12-09)

### CI deps

- Bump the actions group across 1 directory with 4 updates (#26) (`6c24644`, 2026-10-27)
- Bump the actions group across 1 directory with 3 updates (#40) (`acdf796`, 2026-12-07)

### Android deps

- Bump the gradle group in /android with 3 updates (#33) (`fc6ba36`, 2026-12-07)

### Build

- Open the Stufe cmux workspace with New Workspace (`be68e62`, 2026-12-03)
- Stufe Serif and Stufe Sans type system, German in serif (#71) (`9c34155`, 2026-12-10)

### Speech

- Replace 31 rejected clips and approve all 144 (#50) (`dcca17d`, 2026-12-07)

### Deps

- Bump the pub-patch group across 1 directory with 2 updates (#29) (`eeba5fe`, 2026-10-26)
- Bump equatable from 2.1.0 to 3.0.0 (#37) (`f15d6c7`, 2026-12-09)
- Bump drift_dev, fl_chart and go_router (#66) (`222b4c0`, 2026-12-09)

### Learn

- UI overhaul part 2 and free agent tooling (`f414ac3`, 2026-12-02)

### Library

- Remove five unused members (`cad006c`, 2026-12-01)

### Tool

- Compare the weeks before and after the new Today (`17f6650`, 2026-10-07)

### Content

- return Err when a user item kind cannot be saved (#63) (`d6144ae`, 2026-12-09)

## 1.1.0 (2026-10-04, tag `v1.1.0`)

6 commits, 2026-10-03 to 2026-10-04.

### Docs

- Stufe voices, listening results, render workflow (`cb6b7f6`, 2026-10-03)
- README describes the optional Stufe voices (`22edb6c`, 2026-10-03)

### Audio

- Render pipeline and 1,640 bundled clips (3.8 MB) (`419797d`, 2026-10-03)

### Content

- Gender rules and sequences never speak their English titles (`a57be4b`, 2026-10-03)

### Release

- 1.1.0 (1.0.0+2 → 1.1.0+3) (`6ef308d`, 2026-10-04)

### Speech

- Optional Stufe voices from clips bundled in the app (`b42c123`, 2026-10-03)

## 1.0.0 (2026-10-02, tag `v1.0.0`)

65 commits, 2026-09-29 to 2026-10-02.

- 2026-09-29 M0: create Stufe Flutter skeleton in StudioProjects/stufe (`330dff7`)
- 2026-09-29 Move the project to StudioProjects/german_learning_app (`e366c3c`)
- 2026-09-29 M1: Unit 1 content as JSON, content entities and integrity tests (`129858a`)
- 2026-09-29 M2: FSRS scheduling core with facets, unlock rules and drift storage (`b86433c`)
- 2026-09-29 M3 (domain): grading, exercise ladder, generators and session builder (`05f0c1f`)
- 2026-09-29 M3: study sessions end to end, plus the listening exercises (`50e6985`)
- 2026-09-29 M4: one-voice notice for minimal pairs, speech cubit tests (`2e37d12`)
- 2026-09-29 M5: grammar exercises E06 and E13–E27, topic extras, article sprint (`0cef32d`)
- 2026-09-29 M6 (backup layer): export/import format, drift repository, round-trip tests (`20701ea`)
- 2026-09-29 M6 (settings): backup export/import UI, reset progress, daily reminder (`c629e17`)
- 2026-09-29 M6 (progress): reviews, true retention, forecast, mastery, slow items, leeches (`3ffd736`)
- 2026-09-29 M6 (library): words with search and filters, word detail, tables, Sound lab (`c21b208`)
- 2026-09-29 M7 (my cards): add, edit and delete your own nouns and flashcards (`f56eccc`)
- 2026-09-29 M7 (a11y + tests): accessibility checks on every screen, leech flow test (`c222dca`)
- 2026-09-29 M7 (smoke test): fresh install → session → summary → Progress → backup (`3debb60`)
- 2026-09-29 M7 (icon): three-step staircase in the gender colours (`436bd85`)
- 2026-09-29 M7 (docs): RESEARCH.md with verified links, final HANDOFF, README (`7adb8dd`)
- 2026-09-30 Phase 0: 1-year data-path benchmark, frame benchmark, WORKPLAN, PERF_LOG (`8d711fa`)
- 2026-09-30 Fix double-saved answer on Finish; timing via Stopwatch and Clock (`3252ded`)
- 2026-09-30 Faster startup: parallel loads, background content parse, cheap orphan scan (`935c466`)
- 2026-09-30 Move app to repo root (repo now lives at ~/StudioProjects/german_learning_app) (`8189ba5`)
- 2026-09-30 Add the optimise-and-finish prompt for the next Opus 5.5 session (`c57323b`)
- 2026-09-30 Commit the Flutter-generated CocoaPods files for iOS and macOS (`e961397`)
- 2026-09-30 Frame benchmark: capture the whole scenario, like the app runs it (`1a368c5`)
- 2026-09-30 Launch screen in the app's colours; drop the background content parse (`9a0c9a6`)
- 2026-09-30 Count speech attempts in SQL instead of loading every row (`5f53a66`)
- 2026-09-30 Library: article badges on one line, same height, words aligned (`f35fe5d`)
- 2026-09-30 Counts read "1 entry", "1 review due", not "1 entries" (`f8a19e6`)
- 2026-09-30 README with screenshots, CI workflow, main as the branch name (`62f92a5`)
- 2026-09-30 Progress charts: no duplicate label at the top of the y-axis (`8c9b5f0`)
- 2026-09-30 Progress and Today: aggregate statistics in SQL, not in Dart (`7b84e63`)
- 2026-09-30 Reload hidden tabs when they are shown, not on every change (W3) (`840115b`)
- 2026-09-30 Phase 3 findings: no index needed, nothing on a screen grows with time (`7ef1da9`)
- 2026-10-01 Frame benchmark that is safe on a phone; first numbers from the Xiaomi (`872bec7`)
- 2026-10-01 Release signing from key.properties, obfuscated release recipe (W7) (`dce7b72`)
- 2026-10-01 Subset Noto Sans to what the app shows and the learner types (W6) (`c21b112`)
- 2026-10-01 Docs: Phase 4 and 5 results, release recipe in the README (`2b95547`)
- 2026-10-01 My card: ask before Back throws away what was typed (`d28d361`)
- 2026-10-01 HANDOFF: the release key exists; record its public fingerprint (`5804f64`)
- 2026-10-01 Settings: only voice changes reach the TTS engine (W9) (`4217bc0`)
- 2026-10-01 Edge to edge: pushed pages end above the navigation bar (`98e0cd3`)
- 2026-10-01 Progress charts: reserve the space the labels actually need (`8b20cca`)
- 2026-10-01 Phase 7: docs current, Definition of Done walked, two missing proofs (`58d09dc`)
- 2026-10-01 Prompts for researching and implementing better German pronunciation (`4a0f642`)
- 2026-10-02 TTS research: bundle Qwen3-TTS audio, phone voice only for own cards (`753c4fe`)
- 2026-10-02 TTS research kit: scripts, test set, scores and listening page (`0d5a3c6`)
- 2026-10-02 Docs: README, handoff, workplan and perf log current; audio research logged (`82186ec`)
- 2026-10-02 Repo: line endings, editor config, gitleaks rules, local git hooks (`a4e927b`)
- 2026-10-02 CI: parallel path-filtered jobs, coverage, release APK gates, workflow lint (`a89fd26`)
- 2026-10-02 Security: gitleaks and OSV-Scanner, Dependabot, patch auto-merge (`feff98d`)
- 2026-10-02 CI: Claude reviews PRs, answers @claude and rates every push to main (`f7c3f4c`)
- 2026-10-02 Issues: six forms, labels as code, PR template (`da447d7`)
- 2026-10-02 Release: tagged versions with notes grouped by area (`eae9644`)
- 2026-10-02 Docs: how work is tracked and checked on GitHub (`32a378c`)
- 2026-10-02 Hooks: gitleaks prints only when it finds something (`86480e0`)
- 2026-10-02 CI: change detection works on pushes to a private repo (`74220d0`)
- 2026-10-02 CI: own Flutter setup so every nested action is SHA-pinned (`bce5047`)
- 2026-10-02 Board: script that builds the Stufe project from the labels (`47f6ca1`)
- 2026-10-02 Docs: Claude token and project board are in place (`34269a8`)
- 2026-10-02 CI: commit rating runs after CI on main (`cb96641`)
- 2026-10-02 CI: commit rating covers failed CI, root commits and logs its range (`9491377`)
- 2026-10-02 Android deps: Bump the gradle group across 1 directory with 4 updates (#19) (`990938b`)
- 2026-10-02 Release: attach the Mac-signed APK to each GitHub release (`2a1a5a4`)
- 2026-10-02 Release: release commits use the Area: subject style (`61bde96`)
- 2026-10-02 Release: 1.0.0 (1.0.0+1 → 1.0.0+2) (`8abd2f6`)
