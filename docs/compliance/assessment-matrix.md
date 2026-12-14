# НОИТ assessment matrix (Приложение 6в)

How each scoring criterion for „Софтуерни приложения“ maps to what Stufe
has built and the evidence a jury can check. The rules that can
disqualify the project are in `traceability-matrix.md`; the proof files
are in `evidence-index.md` (E-nn).

## The source

- Приложение 6в „Протокол за оценка на проект в направление „Софтуерни
  приложения““, p. 31, and the overall split in IV.2, p. 12.
- The protocol gives points only per section: 20 + 25 + 35 + 20 = 100.
  It does **not** split them per bullet. Any per-bullet split is our
  guess and is not used here.
- IV.2 also lists „автоматични тестове, използване на система за
  контрол на версиите (предоставен акаунт за достъп)“ under the 35
  implementation points; 6в does not. Both are tracked below as A-IV2
  rows (open question Q-01 in the traceability matrix).
- Status words: **Evidence** (the jury can check it today),
  **Partial** (exists but incomplete or unproven), **Gap** (nothing to
  show yet). This is not a score. For a strict, independent score run the
  `noit-grader` skill; for a verdict on a plan, the `noit-judge` agent.

## Общи характеристики (20 т.)

| ID | Criterion (6в, verbatim) | What Stufe offers | Evidence | Status | What would strengthen it |
|---|---|---|---|---|---|
| A-01 | Оригиналност на избраната тема и/или на предложеното решение | FSRS spaced repetition joined to a catalogue of targeted exercises, chosen per word and skill; English-medium German for international students | E-12, E-29 | Evidence | Show in the defence what existing apps do not do (registration's „съществуващи решения“) |
| A-02 | Яснота, комплексност и значимост на поставените цели | Goals and users in the registration and the vision | E-20, E-29 | Evidence | Keep the documentation's 4.1 in step with the registration |
| A-03 | Пълнота на предоставената функционалност | Unit 1 complete: 32 exercise codes in `ExerciseType` (E01–E29 plus the variants E05b, E08b, E10b; README counts the 29 numbered types), Library, Progress, Settings, backup, reminders | E-12, E-13 | Partial | Accounts, sync and Studio (C2–C8) are planned, not built |
| A-04 | Степен на завършеност, достоверност, актуалност | Released v1.1.0 (2026-10-04); every screen works offline | E-04, E-13 | Partial | A new release from the submitted commit |
| A-05 | Приложимост | Used daily on a real phone with real progress | E-19, E-20 | Partial | Feedback from real learners other than the authors |
| A-06 | Използват се нови технологии или по иновативен начин | FSRS (package `fsrs`), the phone's speech recogniser (offline first), bundled neural TTS voices | E-12, E-19 | Evidence | Explain the FSRS choice against SM-2 in 4.5 of the documentation |

## Проектиране (25 т.)

| ID | Criterion (6в, verbatim) | What Stufe offers | Evidence | Status | What would strengthen it |
|---|---|---|---|---|---|
| A-07 | Подходящо избрани технологии: използват се по предназначение; покриват изискванията на задачата; използват се ефективно | Flutter + BLoC, drift (SQLite), `fsrs`, `speech_to_text`, `just_audio`; reasons in DECISIONS | E-17, E-30 | Evidence | – |
| A-08 | Подходящо избрана архитектура: добре структурирани слоеве и програмни модули | Feature-first `lib/features/<f>/{domain,data,presentation}`, ten features | E-17 | Evidence | – |
| A-09 | разделяне на визуализацията от бизнес логиката | Logic in Cubits/BLoCs; `domain/` imports neither Flutter nor drift (project rule) | E-17, E-31 | Partial | An automated import check would turn the rule into proof. Audit 2026-12-08: `lib/core/widgets/gender_badge.dart` imports a `features/content` entity, although the README then said `core/` depends on no feature |
| A-10 | осигурява стабилност и сигурност | Repositories return `Result` and never throw; offline release with no `INTERNET` | E-07, E-14, E-31 | Evidence | – |
| A-11 | използва се ефективно | SQL aggregates, isolates for backup, measured frame and start times | E-19 | Evidence | – |
| A-12 | UI/UX: ясна навигация или откриване на нужната функционалност; естетическо оформление; взаимодействие с потребителя | Four tabs (Today, Learn, Library, Progress; `lib/app/shell_page.dart`), one primary action per page; design sources and audit in `docs/research/` | E-23, E-26 | Evidence | Usability notes from someone outside the team |

## Реализация (35 т.)

| ID | Criterion (6в, verbatim) | What Stufe offers | Evidence | Status | What would strengthen it |
|---|---|---|---|---|---|
| A-13 | Именуване на програмни единици (променливи, функции и др.) | Strict lints; Dart naming rules | E-22 | Evidence | – |
| A-14 | Подреденост и четливост на кода и наличие на коментари | `dart format` gate; comments explain why | E-22, E-21 | Evidence | – |
| A-15 | Спазване на стандарти, защита на данни, валиден код | `flutter analyze --fatal-infos` with 0 issues; no tracking; local data only | E-22, E-07 | Evidence | – |
| A-16 | Ефективно използване на ресурсите | APK size, R8, font subsetting, all measured | E-19 | Evidence | – |
| A-17 | Бързо действие - оптимизация на кода на ниво изпълнение | Frame and cold-start measurements on a device, before and after | E-19 | Evidence | Re-measure on the submitted build |
| A-18 | Лесна инсталация и експлоатация | Signed APK on GitHub Releases; install and uninstall guide | E-04, E-06 | Partial | Google Play listing (REC-01) |
| A-19 | Ниво на стабилност и сигурност, защита от популярни атаки | Validated backup import, no network surface in release, dependency scanning in CI | E-07, E-14, E-21 | Partial | With accounts (C2): RLS tests and an auth threat model |
| A-20 | Адекватна обработка на грешки и непредвидени събития | `Result`/`Failure` at every repository boundary | E-31 | Evidence | – |
| A-21 | UI/UX: Разпределение на компонентите; Авторски компоненти и дизайн | Own tokens and components (`StatChip`, `ChoiceButton`), thumb-zone layout | E-23, E-26 | Evidence | – |
| A-22 | Лесно четене, въвеждане и възприемане на информацията | Accessibility tests in light and dark theme (Android tap-target, label and contrast guidelines); TalkBack audit of a whole session with fixes (2026-12-13) | E-25, E-25b | Evidence | TalkBack walk-through on the phone (issue #10) |
| A-23 | Спазени са книжовно-езиковите норми | English UI strings in one file; German checked by the `german-checker` agent | E-24 | Partial | See Q-02; a Bulgarian proofread of the НОИТ documentation |
| A-24 | съвместимост, разделителна способност на екрана, цветови режими | Responsive layouts, dark and light themes, edge to edge | E-23 | Partial | Screenshots on a tablet and in dark mode as proof |
| A-IV2-1 | „автоматични тестове“ (IV.2, p. 12) | Unit, widget and integration tests, run in CI | E-13, E-18, E-21 | Evidence | – |
| A-IV2-2 | „използване на система за контрол на версиите (предоставен акаунт за достъп)“ (IV.2, p. 12) | Git and GitHub with issues, PRs and CI; public repository | E-02, E-28 | Evidence | See Q-01 |

## Представяне и защита на проекта (20 т.)

| ID | Criterion (6в, verbatim) | What Stufe offers | Evidence | Status | What would strengthen it |
|---|---|---|---|---|---|
| A-25 | валидиране и верифициране (доказателства от тестване) | Test results in `docs/testing.md`, CI history | E-13, E-18 | Evidence | Put the latest counts and coverage in the documentation |
| A-26 | наличие на потребителска документация | `docs/user-guide.md` | E-11 | Partial | `docs/user-guide.pdf` with screenshots (R-DOC-05) |
| A-27 | добре структурирано описание на системата (документацията за НОИТ) | Draft of the Приложение 1 PDF | E-10 | Partial | Finish and format `221.pdf` (R-DOC-01 to 03) |
| A-28 | рекламни материали (рекламен сайт, социални мрежи, стикери и д.р.) | A3 poster | E-27 | Partial | A landing page or store listing |
| A-29 | представяне (поведение, спазване на време, акцент върху важните неща) | – | – | Gap | Presentation and timed rehearsals (R-REG-09) |
| A-30 | защита (отговаряне на въпроси, представяне на аргументи) | – | – | Gap | A list of likely jury questions with answers |
