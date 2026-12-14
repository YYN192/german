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

## Reporting a problem

The repository is public (since 2026-12-07) and has one maintainer
(Yavor, GitHub @YYN192). Do not describe a vulnerability in a public
issue, pull request or commit message.

1. Open the repository's **Security** tab and use **Report a
   vulnerability**. Only the repository's admins see the report.
2. If that button is not there, open an issue that says only that you
   have a security problem to report, with no details. The maintainer
   will arrange a private way to send them.

Say what you did, what happened, the app or commit version, and what an
attacker could get. Never paste a real secret, even in a private report;
say where it is. Stufe is a student project: there is no bug bounty and
no guaranteed reply time. Please give us time to fix the problem before
you publish it.

In scope: the Android app and its released APKs, the promo site
(https://stufe-app.vercel.app), and this repository with its workflows.
Test only on your own device and data. Problems in third-party services
or libraries go to their own maintainers; tell us too if Stufe is
affected.

## Checking a download

Get the APK only from this repository's GitHub releases. Each release
has a `.sha256` file. The signing certificate's SHA-256 is in
[`docs/HANDOFF.md`](docs/HANDOFF.md) under Signing
(`apksigner verify --print-certs`).

## If a secret was committed

1. **Revoke or rotate it first** (deleting the commit is not enough: forks,
   caches and clones keep it).
2. Then remove it from history (`git filter-repo`) and force-push, and
   tell anyone with a clone to re-clone.
3. The Android release key is hard to replace: phones accept an update
   only when it is signed with the same key. It lives only in
   `android/key.properties` and the keystore, both gitignored.

## What guards the repository

| Risk | Guard |
|---|---|
| Secrets in commits | `gitleaks` in the pre-commit hook (`tool/githooks/`) and on every push and PR (workflow **Security**, config `.gitleaks.toml`) |
| Vulnerable dependencies | Dependabot alerts and security updates; OSV-Scanner on `pubspec.lock` (workflow **Security**, weekly and on every push) |
| Outdated dependencies | Dependabot version updates, weekly (`.github/dependabot.yml`) |
| Compromised or moved Actions | Every action pinned to a full commit SHA (repo setting enforces it); `actionlint` + `zizmor` audit workflow changes |
| Over-privileged workflows | Read-only `GITHUB_TOKEN` by default; write scopes granted per job only |
| Strangers using the maintainer's tokens | `@claude` answers only the owner; pull requests from forks get no repository secrets |
| Network access sneaking into the app (until C2) | `android/app/src/release/AndroidManifest.xml` removes `INTERNET`; CI fails the build if the APK requests it |
| Secrets pushed to GitHub | Secret scanning and push protection (repository setting, on since 2026-12-14) |
| Unsafe code in workflows and scripts | CodeQL default setup, on since 2026-12-14: workflows, Python and JavaScript. It does not cover Dart, and its Kotlin analysis did not build |
| `main` rewritten, deleted or changed untested | Ruleset "Protect main", on since 2026-12-14: no force-push or deletion, and `CI result` must pass. Repository admins can bypass it, so the release script still works; review is kept by project rule |

## Supported versions

Only the latest release (newest `v*` tag) is maintained.
