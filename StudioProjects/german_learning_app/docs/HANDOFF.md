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
- **Done:** M3 session engine: the §4.6 evaluator, ladder picker, generators,
  session builder, `SessionBloc` (sequential answers, commit on Continue,
  retry queue, override, leech sheet), session UI with feedback panel and
  umlaut row, Today, Learn (course, topic, guide), Settings (without backup
  and reminder yet). E01–E05, E05b, E07 done.
- **Done:** M4 audio. TTS/STT services, speech cubit, E08, E08b, E09,
  E10, E10b, E11, E12 generators + widgets, and the Sound lab (Library →
  Sound lab: 20 minimal-pair trials, per-contrast results, alphabet
  speller).
- **Done:** M5 grammar exercises. E06, E13–E27 entities
  (`exercises_grammar.dart`), generators (`grammar_generators.dart`),
  grading (`grammar_evaluator.dart`), widgets (`grammar_exercises.dart`,
  `sentence_exercises.dart`), topic extras (transfer nouns/verbs,
  builder → translate pairs), article-sprint chains. Tests: every card ×
  stage × ladder plan round-trips (right answer Correct, wrong answer not);
  every M5 type has a UI widget test; every topic runs as a topic session
  from a fresh install (`topic_sessions_test.dart`).
- **Done:** M6. Library (search/filters, word detail with memory hook,
  FSRS stats and pause switch, Tables, Sound lab), Progress (charts and
  lists), Settings → Your data (export via share sheet or save dialog,
  validated import with a summary, double-confirmed reset) and the daily
  reminder. Backup round-trip tests prove identical due dates after import
  (M6 acceptance). A `ProgressChanges` signal refreshes the tabs after a
  session, import or reset.
- **Next:** M7: user-made cards (＋ My card, `user_items`), leech flow
  polish, accessibility pass, app icon, RESEARCH.md, integration test,
  release instructions. The M1 "debug screen with counts per topic and
  kind" is at Settings → Debug → Content counts (debug builds only).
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
