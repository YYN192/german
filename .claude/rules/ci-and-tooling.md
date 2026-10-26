---
paths:
  - ".github/**"
  - "tool/**"
  - "android/**"
---

# CI, GitHub and tooling

- Workflows pin actions by full commit SHA with a version comment. A new
  third-party action must also be allowed in the repo's Actions settings
  (only Yavor can), or it fails.
- `CI result` is the single required gate; jobs run only when their files
  changed (`dorny/paths-filter`).
- `tool/ci/check_release_apk.sh` checks no `INTERNET`, 16 KB alignment,
  stripped debug info and the size budget `APK_BUDGET_MB` in `ci.yml`.
  Raise the budget only in the commit that adds weight on purpose.
- The no-`INTERNET` rule is repeated in the manifest comment, the PR and
  feature-issue templates, `claude-review.yml`, `commit-rating.yml` and
  About → Privacy. Phase C2 changes them all together, never one alone.
- The Claude workflows use Yavor's `CLAUDE_CODE_OAUTH_TOKEN`; do not add
  secrets or change who can trigger them without Yavor.
- `tool/release.sh` signs with Yavor's release key on his Mac; never run
  it in another session. Signing files never leave his machine.
- Shell scripts: `set -euo pipefail`, quote variables. Python tools run
  with the system `python3`, no extra installs.
