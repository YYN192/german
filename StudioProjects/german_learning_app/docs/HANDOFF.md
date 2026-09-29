# Handoff

A future session should be able to continue from this file alone. The full
brief is in `docs/BRIEF.md`; deviations are in `docs/DECISIONS.md`.

## Status

- **Done:** M0 (skeleton), M1 content layer: every §9 list is in
  `assets/content/lesson01/*.json`, parsed into domain entities
  (`lib/features/content/`), with `predictPresent`, the plural-pattern
  checker, the §8.4 integrity test and a §9 coverage test.
- **Done:** M2 SRS core (`lib/features/srs/`): facets, `StudyCard`, the
  FSRS adapter (the only `package:fsrs` import), `FacetUnlocker`, drift
  `StudyRepository`, use cases, leeches; 30-day simulation test.
- **Next:** M3 (session engine + E01–E05, E07). The M1 "debug screen with counts per topic and
  kind" is built together with the Settings screen (it reads the same
  `Curriculum`).
- **Content generator:** the JSON was generated once from the §9 tables by a
  throwaway script; the JSON files are now the source of truth. Edit them
  directly (see `docs/CONTENT_GUIDE.md`).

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
