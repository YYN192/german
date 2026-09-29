# Handoff

A future session should be able to continue from this file alone. The full
brief is in `docs/BRIEF.md`; deviations are in `docs/DECISIONS.md`.

## Status

- **Milestone:** M0 (skeleton) done.
- **In progress:** M1 (content).

## How to work on the project

```bash
cd StudioProjects/german_learning_app
flutter pub get
dart run build_runner build     # only after editing lib/db/app_database.dart
dart format --set-exit-if-changed lib test
flutter analyze                  # must report 0 issues
flutter test
```

## Known issues / gotchas

- The cloud build container has no Android SDK (`dl.google.com` is blocked by
  its network policy). APK builds and emulator runs must happen on the Mac.
- `lib/db/app_database.g.dart` is generated and committed; regenerate it after
  any table change.
