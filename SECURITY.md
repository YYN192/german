# Security

Today Stufe is an offline app: no backend, no account, no analytics,
and the release APK does not request `INTERNET`. Its security surface is
the repository itself (signing keys, tokens) and its dependencies.

From phase C2 of the cloud plan (`docs/CLOUD_DECISION.md`), optional
accounts sync through Supabase. Then:

- The app ships only Supabase's public (anon) key. The service key, the
  database password and any AI key live only in Supabase secrets, GitHub
  secrets or on the backup NAS, never in the repository or the app.
- Every table is protected by row-level security, with tests that one
  user cannot read or write another's rows.
- Sign-in is rate limited; deleting an account deletes every server row
  of that user.

The table below is updated when C2 lands.

## Reporting

This repository is private and has one maintainer (Yavor). Report a problem to
the maintainer directly (GitHub @YYN192), not in an issue or a commit
message. Never paste a secret anywhere on GitHub, even to report it.

## If a secret was committed

1. **Revoke or rotate it first** (deleting the commit is not enough: forks,
   caches and clones keep it).
2. Then remove it from history (`git filter-repo`) and force-push, and
   tell anyone with a clone to re-clone.
3. The Android upload key cannot be rotated by Play once used there; it
   lives only in `android/key.properties` + the keystore, both gitignored.

## What guards the repository

| Risk | Guard |
|---|---|
| Secrets in commits | `gitleaks` in the pre-commit hook (`tool/githooks/`) and on every push and PR (workflow **Security**, config `.gitleaks.toml`) |
| Vulnerable dependencies | Dependabot alerts and security updates; OSV-Scanner on `pubspec.lock` (workflow **Security**, weekly and on every push) |
| Outdated dependencies | Dependabot version updates, weekly (`.github/dependabot.yml`) |
| Compromised or moved Actions | Every action pinned to a full commit SHA (repo setting enforces it); `actionlint` + `zizmor` audit workflow changes |
| Over-privileged workflows | Read-only `GITHUB_TOKEN` by default; write scopes granted per job only |
| Network access sneaking into the app (until C2) | `android/app/src/release/AndroidManifest.xml` removes `INTERNET`; CI fails the build if the APK requests it |

GitHub's own secret scanning and code scanning are not available for a
private repository on a personal Free account (they need an organization
with GitHub Secret Protection / Code Security). The workflows above cover
the same ground. CodeQL would not analyse Dart in any case.

## Supported versions

Only the latest release (newest `v*` tag) is maintained.
