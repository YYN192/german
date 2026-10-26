---
paths:
  - "lib/db/**"
  - "lib/features/*/data/**"
  - "lib/features/backup/**"
  - "test/db/**"
---

# Database and stored data

- Use the `stufe-db-change` skill for any schema change.
- The schema is `lib/db/app_database.dart`; `app_database.g.dart` is
  generated (`dart run build_runner build --delete-conflicting-outputs`)
  and committed.
- Real study progress lives on Yavor's phone and in testers' phones. Every
  schema change bumps `schemaVersion`, adds an `onUpgrade` step and a test
  that upgrades a database created at the previous version without losing
  rows.
- Enum values are stored by `.name`; renaming an enum value is a data
  migration.
- The JSON backup must round-trip: export, import on a fresh install,
  identical due dates. Old backup files must still import.
- Sync groundwork (phase C1, schema v2) adds `userId`, `updatedAt`,
  `deletedAt` and UUIDs for append-only rows; phase C3 adds only the
  queue and push/pull. Follow `docs/CLOUD_DECISION.md` → Sync, not a
  different scheme.
