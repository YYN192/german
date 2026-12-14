# Architecture

Stufe is a Flutter app for Android, written in Dart. It follows Clean
Architecture with BLoC state management, organised by feature. This file
describes the code as it is on 2026-12-13 (version 1.2.0, `main`,
`bb887d5`). Parts that are planned but not built are marked **planned**.

More detail: `docs/HANDOFF.md` → "Map of the code", the original specification
`docs/BRIEF.md` §6, and every deviation from it in `docs/DECISIONS.md`.

## The system today

```text
┌──────────────────────── Android phone ────────────────────────┐
│  Stufe app (Flutter)                                          │
│   presentation  pages, widgets, Cubits, SessionBloc           │
│        │ calls use cases and repositories                     │
│   domain        entities, use cases, services (pure Dart)     │
│        │ through domain interfaces                            │
│   data          repository implementations and adapters       │
│        ├── Drift / SQLite (background isolate) ← all progress │
│        ├── JSON content in the APK (assets/content)           │
│        ├── bundled audio clips (assets/audio, optional)       │
│        └── platform: TTS, speech recognition, notifications,  │
│            share sheet, file picker, launcher shortcut        │
└───────────────────────────────────────────────────────────────┘
```

There is no server. The release APK does not request the `INTERNET`
permission (`android/app/src/release/AndroidManifest.xml` removes it, and
`tool/ci/check_release_apk.sh` fails a build that has it).

## Layers and their rules

Each feature lives in `lib/features/<name>/` with up to three layers:

| Layer | Holds | Rule |
|---|---|---|
| `domain/` | Entities, repository interfaces, use cases, services | Pure Dart. Imports neither Flutter nor Drift. |
| `data/` | Repository implementations, Drift queries, platform plugins | Drift row types never leave `data/`. Repositories return `Result<T>` (`lib/core/result/result.dart`), so expected failures are values, not exceptions. |
| `presentation/` | Pages, widgets, Cubits and Blocs | Widgets hold no business logic; Cubits and the `SessionBloc` do. |

Checks: `grep -rln "import 'package:\(flutter\|drift\)/" lib/features/*/domain`
finds no file (run 2026-12-13), and `package:fsrs` is imported only by
`lib/features/srs/data/fsrs_scheduler_adapter.dart`. `flutter analyze
--fatal-infos` runs in CI on every change.

Shared code that no feature owns is in `lib/core/`, and the app shell in
`lib/app/`. `core/` has one import from a feature: the gender badge uses
the content `Gender` enum.

## Modules

| Module | Responsibility | Talks to |
|---|---|---|
| `lib/app/` | Dependency injection (GetIt, `di.dart`), startup (`bootstrap.dart`: loads settings and content in parallel, registers font and audio licences), routing (go_router, four tabs), the app widget | Every feature, through GetIt |
| `lib/core/` | `Result` and typed `Failure`s, injected `Clock` and `Rng`, text normalisation, character diff and Damerau–Levenshtein distance, theme tokens and motion, shared widgets (gender badge, umlaut key row, diff text, stat chip), the `ProgressChanges` signal, most UI strings (`l10n/strings.dart`; the rest move there in #81) | Only the content `Gender` enum (gender badge) |
| `lib/db/` | Drift schema: nine tables (`StudyCards`, `ReviewLogs`, `ItemNotes`, `Sessions`, `SpeechAttempts`, `SettingsEntries`, `TopicProgress`, `ItemIntros`, `UserItems`), schema version 1; generated code committed | Opened in `main.dart`, registered in `di.dart`, queried only by `data/` |
| `features/content` | Parses the JSON course into entities (`Curriculum`), conjugation and noun rules, the learner's own cards | Asset files; `UserItems` table |
| `features/srs` | Facets (one card per thing to recall, e.g. a noun's article), `StudyCard`, the FSRS adapter, the facet unlocker (new-item pacing), the study repository | `StudyCards`, `ReviewLogs`; used by practice, today, progress |
| `features/practice` | Exercise types (29), generators, answer evaluators, the ladder that picks an exercise per card and stage, the session builder, `SessionBloc`, exercise widgets, feedback panel | content, srs, speech |
| `features/today` | The Today page: the plan for the day, catch-up pacing after breaks, the week, the course step, reminders and the launcher shortcut. Pure logic in `domain/` | srs, settings, practice (starts sessions) |
| `features/learn` | The course as numbered steps, topic pages, guides | content, srs |
| `features/library` | Search and filters over every entry, word pages, tables, Sound lab, "My cards" | content, srs, speech |
| `features/progress` | Reviews per day, true retention, forecast, mastery, streak and XP, slow items, leeches | srs (SQL aggregates) |
| `features/settings` | Learning, speech, display and reminder settings; About and licences | `SettingsEntries`; notifications plugin |
| `features/backup` | JSON export and import of all progress, off the UI isolate | every table; share sheet and file picker |
| `features/speech` | Text-to-speech (phone voice or bundled clips), speech recognition for "Say it", availability checks | `flutter_tts`, `just_audio`, `speech_to_text` |

## How the parts interact

```mermaid
flowchart TD
    UI["Pages and widgets"] -->|events, calls| SM["Cubits · SessionBloc"]
    subgraph domain["Domain (pure Dart)"]
        UC["Use cases"]
        S["Services and entities<br/>exercises, evaluators, planner"]
        I["Interfaces<br/>repositories · scheduler · phone services"]
    end
    SM --> UC
    SM --> S
    SM --> I
    UC --> S
    UC --> I
    I -.implemented by.-> Repo["Data: repositories"]
    I -.implemented by.-> Adapt["Data: adapters<br/>FSRS · speech · audio · reminders<br/>backup files · shortcuts"]
    Repo --> DB[("drift / SQLite<br/>background isolate")]
    Repo --> Content[["JSON course<br/>assets/content"]]
    Adapt --> Phone["Plugins, package:fsrs<br/>and assets/audio"]
    SM -.notify.-> PC(["ProgressChanges"])
    PC -.reload.-> SM
```

**A study session.**

1. A screen opens the session route, and the `SessionBloc` asks the
   `BuildSession` use case for a session: due cards first, then new items
   under the daily cap. General sessions interleave topics; topic
   sessions stay on one (BRIEF §4.5).
2. For each card, the ladder picks an exercise for its stage
   (recognition, then typed recall, then use in a sentence).
3. The `SessionBloc` shows it. Every event goes through one sequential
   queue (`bloc_concurrency`), so a double tap cannot record an answer
   twice.
4. **Check** runs the evaluator for that kind of answer (pure Dart) and
   shows feedback.
5. **Continue** saves the answer: the FSRS adapter computes the next
   due date, and the study repository writes the card and a review log
   in one transaction.
6. `ProgressChanges` tells the visible tabs to reload. Hidden tabs
   reload when shown (`ReloadWhenShown`).

**Content.** At startup `bootstrap()` reads `assets/content/course.json`
and the files it lists into one immutable `Curriculum`. The learner's own
cards are added from the database.
Progress is keyed on stable item ids (`"$itemId|$facetKey"`), so content
can be corrected without losing progress (`docs/CONTENT_GUIDE.md` §7).
The only German in Dart is grammar (articles, pronouns, conjugation
endings, auxiliaries and explanations that quote them) and a few fixed
samples such as the voice test phrase (`docs/DECISIONS.md`, 2026-12-14).

**Time and randomness** are injected (`Clock`, `Rng`), so tests can run
30 simulated days in milliseconds.

## Algorithms

- **FSRS** (Free Spaced Repetition Scheduler) through `package:fsrs`
  2.0.1, behind the `SpacedRepetitionScheduler` interface; desired
  retention 0.80–0.95, default 0.90.
- **Grading:** normalisation (case, spaces, umlaut folding where
  allowed), Damerau–Levenshtein distance for "Almost", a
  character-level diff for feedback (`lib/core/text/`).
- **Today's plan and catch-up:** pure functions in
  `lib/features/today/domain/services/` (`today_planner.dart`,
  `study_week.dart`, `reminder_plan.dart`).
- **Streak and XP:** computed from review logs, no stored counters
  (`lib/features/progress/domain/services/streak.dart`,
  `StudyRepository.xpTotal`).

## Planned: accounts, sync and Stufe Studio

Approved on 2026-10-23 (`docs/CLOUD_DECISION.md`), not built yet
(`docs/WORKPLAN.md`, phases C1–C8):

- **Supabase Cloud** (EU) for optional sign-in, sync of progress across
  devices, and content packs. Drift stays the source of truth on the
  device; the server is a copy.
- **Stufe Studio**, a Flutter web app for writing, reviewing and
  publishing lessons, with three roles: learner, reviewer, admin.
- A **web version** of the app.

Also planned (`docs/VISION.md`, `docs/WORKPLAN.md`): a native iOS app
and Stufe Plus, a paid AI tutor (`docs/TUTOR_V1_PLAN.md`,
`docs/BACKEND_PLAN.md`).

When these land, this file, [`security.md`](security.md) and
[`online-addresses.md`](online-addresses.md) must be updated together.
