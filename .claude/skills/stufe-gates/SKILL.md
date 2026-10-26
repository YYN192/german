---
name: stufe-gates
description: Run Stufe's three gates (dart format, flutter analyze, flutter test) and report the result. Use before every commit or PR, after a refactor, or when asked "run the gates", "is it green", "check everything".
allowed-tools:
  - Bash(dart format *)
  - Bash(flutter analyze *)
  - Bash(flutter test *)
  - Bash(flutter pub get)
  - Bash(dart run build_runner *)
---

# Stufe gates

Run from the repository root, in this order, and stop at the first failure
to fix it before going on:

```bash
dart format --set-exit-if-changed lib test integration_test test_driver tool
flutter analyze --fatal-infos
flutter test
```

- If `lib/db/` changed, run
  `dart run build_runner build --delete-conflicting-outputs` first and
  include the regenerated `app_database.g.dart`.
- If `assets/content/` changed, `flutter test test/content` is part of the
  run (the full suite covers it).
- A failing test is fixed at its cause. Never weaken, skip or delete a
  test to get green; if a test is wrong, say why in the commit.
- Integration tests (`integration_test/`) run only on the emulator:
  `flutter test integration_test/app_smoke_test.dart -d emulator-5554`.

Report in three lines: format (clean or files changed), analyze (issues),
test (passed / failed / skipped counts). For failures, quote the test name
and the first lines of the error.
