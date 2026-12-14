# НОИТ evidence index

The files and checks that prove the rows of `traceability-matrix.md` (R-)
and `assessment-matrix.md` (A-). Each entry says what it proves, how it
was checked and when. "Checked" means someone ran the command or read the
file on that date; an older date means the entry needs a fresh check
before a submission.

| ID | Evidence | Proves | How it was checked | Checked | Used by |
|---|---|---|---|---|---|
| E-01 | `LICENSE` | GPL-3.0, unmodified | `diff` against https://www.gnu.org/licenses/gpl-3.0.txt: identical | 2026-12-08 | R-GEN-05, R-DQ-05 |
| E-02 | https://github.com/YYN192/german | Full source is public; version control | Signed-out `curl`: HTTP 200 | 2026-12-08 | R-DEF-03, R-DQ-02, A-IV2-2 |
| E-03 | `README.md`, `CHANGELOG.md` | Archive root files of Приложение 1 | Files exist | 2026-12-14 | R-DOC-05 |
| E-04 | https://github.com/YYN192/german/releases (v1.1.0, 2026-10-04) | A released, installable build | `gh release list`; signed-out `curl`: HTTP 200 | 2026-12-08 | R-DEF-01, A-04, A-18 |
| E-05 | `integration_test/app_smoke_test.dart` | The app starts and a session runs end to end | File exists; runs only on the emulator (not run 2026-12-08) | 2026-12-08 | R-DEF-02 |
| E-06 | `docs/installation.md` (install; "Uninstall" section) | Means to install and uninstall | Read | 2026-12-08 | R-DIR-02, A-18 |
| E-07 | `docs/security.md` | Protection of data, offline design, supply chain | Read the headings | 2026-12-14 | R-DEF-06, A-10, A-15, A-19 |
| E-08 | `docs/third-party-resources.md` | Licence inventory of dependencies and assets | Exists; rechecked in #55 (merged 2026-12-08), completeness not re-verified here | 2026-12-08 | R-GEN-03, R-GEN-04, R-DQ-01, R-DQ-05, R-REG-08 |
| E-09 | `docs/noit/ai-declaration.md` | Приложение 5 draft | Sections А, Б, В present (#57, merged 2026-12-08); unsigned | 2026-12-08 | R-DQ-07, R-AI-01 to R-AI-06 |
| E-10 | `docs/noit/documentation.md` | Приложение 1 documentation draft | Exists; rechecked in #55 (merged 2026-12-08) | 2026-12-08 | R-DEF-04, R-DOC-01, R-DOC-02, A-27 |
| E-11 | `docs/user-guide.md` | User manual (Markdown) | Exists (183 non-empty lines) | 2026-12-08 | R-DEF-05, A-26 |
| E-12 | `README.md` ("What it does", "The 29 exercise types"); `lib/features/practice/domain/entities/exercise_type.dart` | What the product does; the exercise codes | Read the headings; counted the codes in `ExerciseType`: 32 (29 numbered plus E05b, E08b, E10b) | 2026-12-14 | R-DIR-01, A-01, A-03, A-06 |
| E-13 | `flutter test` on this branch | Automatic tests pass | See "Gate results" below | 2026-12-08 | A-03, A-04, A-25, A-IV2-1 |
| E-14 | `tool/ci/check_release_apk.sh` | Release APK has no `INTERNET` permission | Read the check (line 14) | 2026-12-08 | R-DEF-06, R-DIR-03, A-10 |
| E-15 | `docs/online-addresses.md` | Every online address and its test accounts | Read; each listed address answered signed out | 2026-12-14 | R-DIR-03, R-DQ-03, R-DQ-04 |
| E-16 | `docs/noit/ai/` and `tool/ai_log/` | Exported, redacted records of every Claude Code session | Folder exists; secret scan not re-run | 2026-12-08 | R-DQ-07, R-AI-04, R-AI-05, R-AI-07 |
| E-17 | `docs/architecture.md`, `lib/features/` | Layers, modules, interactions | Read the headings; ten feature folders | 2026-12-08 | A-07, A-08, A-09 |
| E-18 | `docs/testing.md` | Test strategy and results | Read the headings | 2026-12-08 | A-25, A-IV2-1 |
| E-19 | `docs/PERF_LOG.md`, `docs/perf_report.html` | Measured performance on a device | Files exist; numbers not re-measured | 2026-12-08 | A-05, A-06, A-11, A-16, A-17 |
| E-20 | `docs/noit/registration.md` | Registration no. 221, authors, annotation | Read | 2026-12-08 | R-GEN-01, R-DQ-06, R-DIR-01, R-REG-01, R-REG-02, A-02 |
| E-21 | `.github/workflows/ci.yml`, `security.yml` | Format, analyze and test on every PR; gitleaks and OSV-Scanner | Read `security.yml` | 2026-12-08 | A-14, A-19, A-IV2-1 |
| E-22 | `analysis_options.yaml`; `flutter analyze --fatal-infos` | Code standards | See "Gate results" below | 2026-12-08 | A-13, A-14, A-15 |
| E-23 | `docs/screenshots/`; `lib/core/theme/` | UI layout, own components, light and dark themes | Files exist | 2026-12-08 | A-12, A-21, A-24 |
| E-24 | `lib/core/l10n/strings.dart`; `.claude/agents/german-checker.md` | One place for UI text; German review | Files exist | 2026-12-08 | A-23 |
| E-25 | `test/app/accessibility_test.dart` | Tap-target, label and contrast guidelines in both themes | Read | 2026-12-08 | A-22 |
| E-25b | `test/app/talkback_flow_test.dart`, `test/features/practice/exercise_semantics_test.dart` | TalkBack: every exercise type, its feedback, the summary, Today and Progress meet the guidelines and every announced button can be pressed; German parts carry the German locale | `flutter test`: pass | 2026-12-13 | A-22 |
| E-26 | `docs/research/` | Design sources and the screen audit | Files exist | 2026-12-08 | A-12, A-21 |
| E-27 | `docs/marketing/poster/stufe-poster-a3.pdf` | Promotional material | File exists | 2026-12-08 | A-28 |
| E-28 | Git history; issues and PRs on GitHub | Use of version control | `git log` | 2026-12-08 | A-IV2-2 |
| E-29 | `docs/VISION.md`, `docs/RESEARCH.md` | Goals and the reasoning behind the teaching method | Files exist | 2026-12-08 | A-01, A-02 |
| E-30 | `pubspec.yaml`; `docs/DECISIONS.md` | Chosen technologies and why | Read the dependency list | 2026-12-08 | A-07 |
| E-31 | `lib/core/result/` | Errors returned as `Result`, never thrown across a repository | Read | 2026-12-08 | A-09, A-10, A-20 |
| E-32 | `tool/noit_archive.sh` and its run `bash tool/noit_archive.sh 221 HEAD` | The Приложение 1 archive can be built; lists what is missing | Ran: built `build/noit/221.zip` (git bundle, `src/`, `tests/`, docs); reported 6 missing items | 2026-12-08 | R-DQ-02, R-DOC-04, R-DOC-05 |
| E-33 | `docs/noit/declaration-appendix-4.md` | Приложение 4 draft | Exists (merged in #55) | 2026-12-08 | R-GEN-03, R-REG-08 |
| E-34 | `docs/noit/jury-guide.md`, `docs/README.md` | A Bulgarian entry point for the jury, and a map of `docs/`; they add no new claim, only links to the evidence above | `python3 tool/ci/check_docs.py` (every link resolves). Not proofread by a fluent Bulgarian reader | 2026-12-10 | R-DEF-04, R-DOC-05 |
| E-35 | `SECURITY.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md` | How to report a problem, the GPL-3.0 licence of contributions, AI disclosure for contributors | Read; `python3 tool/ci/check_docs.py` | 2026-12-14 | R-GEN-05, R-DQ-05, R-DEF-06 |
| E-36 | `lib/features/settings/presentation/pages/settings_pages.dart` (`AboutPage`); `test/features/settings/about_page_test.dart` | The app shows the GPL notice (copyright, version 3, no warranty, right to share and change), the source address, and the licence text on its Licences page (#113) | `flutter test test/features/settings/about_page_test.dart`: pass; release APK (arm64, debug key): `NOTICES.Z` holds the whole GPL under `stufe`, `check_release_apk.sh` passes, and the text was opened from About on the emulator | 2026-12-14 | R-GEN-05, R-DQ-05 |

## Gate results

Fresh results for E-13 and E-22 are written here by the
`project-quality-audit` skill, with the commit they were run on.

| Date | Commit | Format | Analyze | Test |
|---|---|---|---|---|
| 2026-12-14 | `337c397` (main; Mac, Flutter 3.50.3) | 268 files, 0 changed | 0 issues (`--fatal-infos`) | 1,086 passed, 4 skipped (benchmarks), 0 failed |
| 2026-12-08 | `d5e86db` (main; Mac, Flutter stable) | 252 files, 0 changed | 0 issues (`--fatal-infos`) | 1,031 passed, 4 skipped (benchmarks), 0 failed |
