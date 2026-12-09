---
paths:
  - "test/**/*.dart"
  - "integration_test/**/*.dart"
---

# Tests

- Where a test goes (DECISIONS 2026-10-27): unit tests in
  `test/features`, `test/core`, `test/db`; tests that call `setUpApp` or
  drive a whole session in `test/integration/`; sweeps over every content
  item in `test/content/`; app flows in `test/app/`.
- Unit tests: one behaviour per test (several `expect`s on one result are
  fine; two inputs or two outcomes are two tests), Arrange-Act-Assert,
  milliseconds each. Mock I/O (repositories, platform) with mocktail or a
  fake; keep pure collaborators (FSRS adapter, unlocker, curriculum) real.
  Repository tests run their SQL on `NativeDatabase.memory()`, not
  through `setUpApp`. Don't assert what a stub returns.
- Group-level fixtures that need the curriculum must be functions, not
  `final` values: `setUpAll` has not run when the group is declared.
- Names read as behaviour: `'Given <state>, when <action>, then <result>'`
  (or `Given …, then …`), like the existing files.
- Tools: `flutter_test`, `bloc_test` and `mocktail`. Not Mockito, not
  Riverpod, whatever a general testing guide suggests.
- Helpers in `test/helpers/`: `pumpWithProviders` (theme, settings,
  speech, curriculum), `loadRealCurriculum()`, `pumpUntil`, `setUpApp`,
  fakes for TTS and the recognizer, the session driver and scenarios.
  Reuse them before writing new setup.
- Real file or DB I/O in a widget test must run in `tester.runAsync` or
  `setUpAll`, or it never completes under the fake clock.
- The test font draws every glyph as a 1 em square. Layout tests that
  need real metrics load Stufe Sans with a `FontLoader`, but keep
  `meetsGuideline(textContrastGuideline)` in files that do **not** load
  real fonts: with real fonts the pixel check differs between macOS and
  Linux CI (DECISIONS 2026-10-23).
- Find widgets by key (for example `TodayPage.primaryKey`), not by text
  that may change.
- Use a seeded `Rng` and a fixed `Clock` where determinism matters.
- Integration tests run on the emulator only, never on a phone.
- A bug fix comes with a test that fails without the fix.
