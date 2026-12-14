# Testing

How Stufe is tested, how to run the tests, and the latest recorded
results. Every number below names where and when it was measured.

## Latest results

| Date | Commit | Where | Result | Source |
|---|---|---|---|---|
| 2026-12-14 | `cbc6185` (v1.2.1 + #116 docs) | Mac | `dart format` 0 changed, `flutter analyze --fatal-infos` 0 issues, `flutter test` 1,232 passed, 4 skipped | Run for the repository tidy-up (#116) |
| 2026-12-14 | `337c397` | Mac | `dart format` 0 changed, `flutter analyze --fatal-infos` 0 issues, `flutter test` 1,086 passed, 4 skipped | Run while updating the documentation (#94) |
| 2026-12-07 | `9ea663c` | Mac | `flutter analyze --fatal-infos` 0 issues, `flutter test` 1,031 passed, 4 skipped | Run by the noit-docs check on branch `docs/noit-documentation` |
| 2026-12-02 | `58503c8` | Mac | `dart format` 0 changed, `flutter analyze --fatal-infos` 0 issues, `flutter test` 1,031 passed, 4 skipped | Merged `test/unit-test-design` and UI overhaul parts 1–4 |
| 2026-12-02 | `f414ac3` | Mac | `dart format` 0 changed, `flutter analyze --fatal-infos` 0 issues, `flutter test` 685 passed, 4 skipped | `docs/research/IMPLEMENTATION_AUDIT.md` (progress log) |
| 2026-10-26 | `7289478` | Mac | 643 passed, 4 skipped | `docs/HANDOFF.md` |
| 2026-10-04 | `6ef308d` (v1.1.0) | Mac | 418 passed, 2 skipped | `docs/VERSIONS.md` |
| 2026-10-02 | `8abd2f6` (v1.0.0) | Mac | 399 passed, 2 skipped | `docs/VERSIONS.md` |

The 4 skipped tests are the benchmarks, which run only when asked for
(`dart_test.yaml`, tag `benchmark`). The count must be measured again on
the commit that is submitted to НОИТ; the archive script
(`tool/noit_archive.sh`) does not run the tests.

## What is tested

86 test files under `test/` (2026-12-14, `find test -name '*_test.dart'`),
split into unit/widget tests (`test/features/`, `test/core/`, `test/db/`),
whole-app integration tests (`test/integration/`), content checks
(`test/content/`), and app flows (`test/app/`), plus 6 on-device tests
under `integration_test/`.

| Kind | Where | What it proves |
|---|---|---|
| Content integrity | `test/content/` (5 files) | Every id, reference, plural, verb table and cloze gap is valid; every item of the brief's curriculum (§9) is present; every character the app can show is in the bundled font; every German string has an audio clip or is listed as pending |
| Domain logic | `test/features/*/` | The FSRS adapter, the facet unlocker, a 30-day study simulation, every exercise generator × stage, the answer evaluators, the session builder, Today's planner, catch-up and week, streak and XP, conjugation rules |
| Bloc and concurrency | `test/features/practice/` (14 files), `test/integration/` | The session flow; a double tap or a Finish during a save cannot record an answer twice (`session_concurrency_test.dart`); a session across midnight; the leech flow |
| Widgets and app flows | `test/app/` (11 files) | Today → session → summary, Library, Settings, the launcher shortcut, tab reloads, edge to edge |
| Backup | `test/features/backup/backup_test.dart` | Export, import on a fresh database, identical due dates |
| Accessibility | `test/app/accessibility_test.dart`, `test/features/today/today_page_a11y_test.dart` | Every screen in light and dark theme at 1.0× and 1.6× text: 48 dp tap targets, labels, contrast |
| Layout with real fonts | `test/core/gender_badge_layout_test.dart`, `test/features/progress/day_bar_chart_test.dart` | Article badges and charts at up to 2.0× text with the real Stufe Sans |
| Database | `test/db/app_database_test.dart` | The Drift schema and its timestamp storage |
| Benchmarks (skipped by default) | `test/benchmark/` | Data paths with one year of simulated study (1,674 cards, about 36,000 review logs) |
| On device | `integration_test/` | Fresh install → session → summary → Progress → backup (`app_smoke_test.dart`); backup off the UI isolate; frame and per-screen timing benchmarks |

Tests follow Given / When / Then naming, with `bloc_test` and
`mocktail`. Shared helpers (`setUpApp`, fakes, `pumpUntil`, the session
driver, the smoke scenario) are in `test/helpers/`.

## How to run them

```bash
flutter test                                    # everything except benchmarks
flutter test test/content                       # after changing content JSON
flutter test --tags benchmark --run-skipped test/benchmark
flutter test integration_test/app_smoke_test.dart -d emulator-5554
```

Run integration tests **only on an emulator**. Flutter's tooling
uninstalls the app when the run ends, which deletes the progress on a
real phone. `tool/perf_frames.py` and `tool/perf_screens.py` benchmark
on a phone safely: they install a separate app, `dev.yyn192.stufe.perf`.

## Automatic checks

- **Locally**, `bash tool/githooks/install.sh` installs hooks: a secret
  scan and a format check before every commit, `flutter analyze` and the
  tests before every push.
- **CI** (GitHub Actions, `.github/workflows/ci.yml`) runs format,
  `flutter analyze --fatal-infos`, `flutter test --coverage` with a
  coverage table, and a release APK check (no `INTERNET`, 16 KB
  alignment, size budget, no debug symbols). The job `CI result` is the
  gate for every pull request.
- **Security** (`.github/workflows/security.yml`): gitleaks secret scan
  and OSV-Scanner on `pubspec.lock`. See [`security.md`](security.md).

## Checked by hand on a real phone

Recorded in `docs/HANDOFF.md` → "Checked on real Android": the release
APK on a Xiaomi phone (HyperOS), start-up, frame and tap-to-content
timing (`docs/PERF_LOG.md`), edge to edge with gesture and 3-button
navigation, predictive back, 2.0× text, a backup round trip through the
share sheet and file picker (2026-10-01), and the reminder.

Still open (`docs/WORKPLAN.md`): listening to the new letter and
minimal-pair clips (#7), the microphone and offline recognition (#9),
TalkBack through a full session (#10).

## Not tested yet

- Accounts, sync, row-level security and Stufe Studio: not built
  (`docs/CLOUD_DECISION.md`). Their tests are part of phases C2–C5.
- Real learners: no pilot has run yet (phase C7). No usage figures are
  claimed.
