---
paths:
  - "android/app/src/main/AndroidManifest.xml"
  - "android/app/build.gradle*"
  - "lib/features/backup/**"
  - "lib/features/settings/data/**"
  - "pubspec.yaml"
  - ".github/workflows/**"
  - "supabase/**"
---

# Security-sensitive files

- The release build must not request `INTERNET` until phase C2 lands;
  `tool/ci/check_release_apk.sh` fails it. A new permission needs a line
  in `docs/security.md` and README "Privacy and permissions".
- Backup import is untrusted input: validate before writing, never trust
  ids or counts from the file, and keep the tests in
  `test/features/backup/` passing.
- No analytics, ads, crash reporting or tracking package (BRIEF §1).
  A new dependency needs Yavor's approval, a DECISIONS line and a row in
  `docs/third-party-resources.md`.
- Workflows pin actions by commit SHA and grant the least permissions.
- With accounts (C2 onward): only Supabase's public anon key in the app;
  every table has row-level security with a test; service keys never
  leave the server (`docs/CLOUD_DECISION.md`).
- Changes here touch НОИТ rules R-DEF-06 and R-DQ-03/04: run the
  `noit-compliance` skill.
