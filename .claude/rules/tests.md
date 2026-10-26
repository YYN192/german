---
paths:
  - "test/**/*.dart"
  - "integration_test/**/*.dart"
---

# Tests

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
  need real metrics load Noto Sans with a `FontLoader`, but keep
  `meetsGuideline(textContrastGuideline)` in files that do **not** load
  real fonts: with real fonts the pixel check differs between macOS and
  Linux CI (DECISIONS 2026-10-23).
- Find widgets by key (for example `TodayPage.primaryKey`), not by text
  that may change.
- Use a seeded `Rng` and a fixed `Clock` where determinism matters.
- Integration tests run on the emulator only, never on a phone.
- A bug fix comes with a test that fails without the fix.
