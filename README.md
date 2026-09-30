# Stufe

*die Stufe* — step, level. An offline German course for Android: spaced
repetition (FSRS) plus 27 short, targeted exercise types for Unit 1
(alphabet, sounds, der/die/das, personal pronouns, du/Sie, present tense).
Flutter, BLoC, Clean Architecture. No account, no ads, no analytics, and no
internet permission in the release build.

- Build, run, release and what to test on the phone: `docs/HANDOFF.md`
- Deviations and judgement calls: `docs/DECISIONS.md`
- Why it works this way (sources): `docs/RESEARCH.md`
- Adding lessons: `docs/CONTENT_GUIDE.md`
- The original build brief: `docs/BRIEF.md`
- Optimise-and-finish prompt for the next agent session: `docs/OPUS_PROMPT.md`

```bash
flutter pub get
flutter test                  # unit, widget, app-level and a11y tests
flutter run                   # on an emulator or phone
flutter build apk --release   # build/app/outputs/flutter-apk/app-release.apk
```
