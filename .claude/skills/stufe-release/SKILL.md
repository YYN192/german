---
name: stufe-release
description: Prepare a Stufe release for Yavor to cut. Previews the notes, suggests the version, writes the learner highlights, walks the checklist and hands over the one command. Use for "prepare a release", "what is in the next release", "is it ready to ship". Never runs tool/release.sh.
argument-hint: "[X.Y.Z]"
disable-model-invocation: true
---

# Prepare a release $ARGUMENTS

You prepare; Yavor cuts. `tool/release.sh` signs with his key on his Mac
and pushes to `main`, so you never run it, tag or push (`guard.py` blocks
it too). If a check below fails, stop and say which; do not hand over.

How a release flows (docs: CONTRIBUTING → Releases):
`tool/release.sh X.Y.Z` → tag → **Release workflow**: preflight (tag =
`pubspec.yaml`, on `main`) and notes → **draft** on GitHub → the script
attaches the signed APK and its SHA-256, checks GitHub's digest, then
**publishes**. A failure at any step leaves a draft, never a half release.

1. **State.** `git fetch --tags`. Last tag: `git describe --tags --abbrev=0
   --match 'v*'`. `gh run list --branch main --limit 3` must be green.
   `gh pr list` shows work that should land first.
2. **Preview.** `bash tool/ci/release_notes.sh origin/main` lists what a
   release would contain, grouped as the notes will be.
3. **Version** (use `$ARGUMENTS` if given; say why in one sentence). Minor:
   a learner can do something new (facet, unit, screen, setting). Patch:
   fixes, content corrections, speed, audio swaps. Major: stored data or
   backups stop being compatible; that is Yavor's call (`needs-yavor`).
   The build number is automatic.
4. **Highlights.** Write `docs/releases/vX.Y.Z.md`: two to five short
   lines for a learner, verb first, what they can now do. No internals, no
   Bulgarian, no German you did not take from the course (mark new words
   `"added": true`). Numbers only from `docs/VERSIONS.md` or
   `docs/PERF_LOG.md`. It goes into the notes above the commit list, so it
   must be on `main` before the tag: open a PR (ask first) and let Yavor
   merge it. In the same PR, move `CHANGELOG.md`'s "Unreleased" lines
   under `## [X.Y.Z] - date` and update the links at the bottom.
5. **Checklist.** Copy it into your reply and mark each line done or N/A
   with a reason:
   - [ ] CI green on the head of `main`; `stufe-gates` pass locally
   - [ ] content changed since the last tag: `flutter test test/content`,
         ids and `rev` follow CONTENT_GUIDE §7, clips cover new German
   - [ ] schema changed: migration test passes, backup restore noted
   - [ ] APK size within `APK_BUDGET_MB`; no `INTERNET` until phase C2
   - [ ] WORKPLAN row, HANDOFF and DECISIONS current (`stufe-handoff`)
   - [ ] Yavor takes a fresh phone backup before installing the APK
6. **Hand over.** Version, highlights, checklist, then one block for his
   own terminal, from a clean `main`:

   ```bash
   tool/release.sh X.Y.Z
   ```

7. **After.** When Yavor says it ran: `gh release view vX.Y.Z --json
   isDraft,assets,url` must show `isDraft: false`, the APK and its
   `.sha256`, and an APK digest equal to the number in the `.sha256` file.
   Then `stufe-handoff`, and comment on the issue. A release stuck as a
   draft: the cause is in the script's message. Yavor re-runs
   `bash tool/ci/release_publish.sh vX.Y.Z` (no rebuild). If the draft is
   missing, ask him before `gh workflow run release.yml -f tag=vX.Y.Z`
   (it creates or refreshes a draft; published releases are untouched).
