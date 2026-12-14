# Security

How Stufe protects its users' data and the project, as of 2026-12-14.
The repository's own policy (reporting a problem, what to do if a
secret leaks, the guards on the repository) is in
[`../SECURITY.md`](../SECURITY.md); this file adds the app's side.

## The app today: offline, no server

| Threat | Protection | Evidence |
|---|---|---|
| Data sent off the phone | The release APK does not request `INTERNET`. A plugin cannot add it back: `android/app/src/release/AndroidManifest.xml` removes it with `tools:node="remove"`. One exception outside Stufe: "Say it" uses the phone's speech recogniser, so it may use the network. Stufe asks it to work offline first and retries without that when an attempt fails (`lib/features/speech/data/speech_to_text_service.dart`). Before Android 12, or on a phone with no on-device recogniser, "offline" is only a preference passed to the default recogniser (`speech_to_text` 7.5.0, Android plugin). | `tool/ci/check_release_apk.sh` fails the CI build if the permission is present; `aapt2 dump permissions` (`docs/HANDOFF.md`) |
| Tracking | No analytics, no ads, no crash reporting, no account | `pubspec.yaml` has no such package |
| Network attacks (injection, XSS, CSRF, session theft) | Not applicable today: no server, no web view, no network code in the release build | As above |
| Malformed backup files | Import reads a JSON document through a typed codec, shows a confirmation ("Import backup?", "Replace progress") and replaces progress only after it parsed | `lib/features/backup/domain/services/backup_codec.dart`, `test/features/backup/backup_test.dart` |
| Malformed content | The content parser rejects invalid items, and the integrity test checks every id and reference before a release | `lib/features/content/data/models/content_parser.dart`, `test/content/content_integrity_test.dart` |
| Unexpected errors | Repositories return `Result` values and never throw; screen states have a "Failed" case shown as a message instead of a crash (Today offers "Try again") | `lib/core/result/result.dart`; `S.loadFailed`, `S.sessionFailed` in `lib/core/l10n/strings.dart`; `today_page.dart` |
| Permissions | Only what features need, asked when first used: microphone for "Say it", notifications for the optional reminder | README → "Privacy and permissions" |
| Tampered or swapped APK | Releases are signed with the maintainer's release key; its certificate SHA-256 is published in `docs/HANDOFF.md` → Signing, and each GitHub release has a `.sha256` file | `apksigner verify --print-certs` |
| Reverse engineering | Release builds are obfuscated (`--obfuscate`); debug symbols stay outside the APK | `docs/HANDOFF.md` → Build, run and release |

Data on the phone sits in the app's private storage, which other apps
cannot read on a non-rooted Android. It is not encrypted by Stufe itself.
A backup file is plain JSON that the learner exports and stores
themselves; it holds study progress and the learner's own cards, no
personal data beyond what they typed into those cards.

## The repository and the supply chain

From [`../SECURITY.md`](../SECURITY.md):

- **Secrets:** gitleaks before every commit (local hook) and on every
  push and pull request (workflow **Security**). Signing files are
  gitignored and never committed.
- **Vulnerable dependencies:** Dependabot alerts and security updates;
  OSV-Scanner on `pubspec.lock` weekly and on every push.
- **Workflows:** every GitHub Action pinned to a full commit SHA; only
  allow-listed actions run; read-only token by default; `actionlint`
  and `zizmor` audit workflow changes.
- **Public repository** (since 2026-12-07): problems are reported
  privately, and pull requests from forks get no repository secrets.
  Since 2026-12-14 GitHub's secret scanning with push protection and
  CodeQL (workflows, Python, JavaScript; not Dart or Kotlin) are on, and
  a ruleset protects `main` (admins can bypass it).

## Planned with accounts (phase C2 onward, not built)

From `docs/CLOUD_DECISION.md` → "Accounts and privacy" and "НОИТ
requirements this adds":

- The app ships only Supabase's public (anon) key. The service key,
  database password and any AI key live only in Supabase secrets, GitHub
  secrets or on the backup NAS.
- Row-level security on every table, with negative tests: a learner
  cannot read or write another learner's rows, and cannot publish
  content.
- Rate limits on sign-in.
- Delete account removes every server row of that user.
- No account under 13; sign-up from 13 to 15 needs a parent's consent (`docs/TUTOR_PRIVACY.md`).

None of this exists yet. When it lands, the threat table above must
gain rows for authentication, row-level security and the Studio web app,
each with a passing test as evidence.
