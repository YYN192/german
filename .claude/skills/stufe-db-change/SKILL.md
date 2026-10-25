---
name: stufe-db-change
description: Change Stufe's Drift database schema safely (new table or column, renamed field, schema v2 for sync). Use for any edit to lib/db/app_database.dart or stored data formats, including backups.
paths:
  - "lib/db/**"
---

# Changing the database schema

Real study progress lives on phones. A schema change that loses or
corrupts it is the worst bug this app can have.

## Before you start

- Read `docs/CLOUD_DECISION.md` → Sync if the change is for accounts or
  sync (phase C1): `userId`, `updatedAt`, `deletedAt`, UUIDs for
  append-only rows. Do not invent a different scheme.
- A schema change is a decision for Yavor if it was not already planned in
  WORKPLAN. Say so and stop if it was not.

## Steps

1. Edit the tables in `lib/db/app_database.dart`.
2. Bump `schemaVersion` and add the step in `onUpgrade`
   (`if (from < N) { … }`), using drift's `Migrator` (`addColumn`,
   `createTable`, `alterTable` with `TableMigration` for type changes).
   New non-null columns need a default or a backfill.
3. `dart run build_runner build --delete-conflicting-outputs`; commit the
   regenerated `app_database.g.dart`.
4. Tests in `test/db/`:
   - a database created at the previous version upgrades without losing
     rows, and the new fields hold the expected defaults;
   - repositories that read or write the changed tables;
   - the JSON backup round-trips, and a backup written by the previous
     version still imports (`lib/features/backup/`).
5. Enum values are stored by `.name`: renaming one needs a data migration.
6. Gates (`stufe-gates`), then a DECISIONS entry describing the schema
   version, what changed and why.

Before the change reaches Yavor's phone, he exports a backup in the app
(Settings → Export backup).
