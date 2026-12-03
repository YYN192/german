<!-- Title: "Area: what changed" (it becomes the squash commit subject). -->

## Why

<!-- The problem, and the issue it closes: "Closes #12". -->

Linear: <!-- the issue's Linear twin, e.g. SHA-4 (CI "PR links" checks both) -->

## What changed

-

## How it was checked

- [ ] `dart format`, `flutter analyze --fatal-infos`, `flutter test` pass locally
- [ ] New or changed behaviour has a test (Given / When / Then)
- [ ] On the emulator or phone, if UI, speech or Android changed (say what you tapped)
- [ ] Numbers before and after in `docs/PERF_LOG.md`, if it is about performance

## Project rules

- [ ] Release build still has no `INTERNET` (CI "Release APK checks")
- [ ] No secrets, keys or `key.properties` content
- [ ] German content only in `assets/content/**` (none in Dart)
- [ ] `docs/DECISIONS.md` / `HANDOFF.md` / `WORKPLAN.md` updated if a decision, gotcha or task changed
