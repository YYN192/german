# How work happens in this repository

Questions, bug reports and German mistakes are welcome from anyone: open
an issue ([`SUPPORT.md`](SUPPORT.md) says which). Everyone taking part follows the
[code of conduct](CODE_OF_CONDUCT.md). Report security problems as
[`SECURITY.md`](SECURITY.md) says, not in an issue.

## Before you write code

Stufe is an entry in НОИТ 2026/27, where the authors declare that the
code is their own work. So open an issue and ask first. Code from outside
the team is normally not merged during the competition; if any is, it is
credited and declared.

## Licence of contributions

Stufe is under the GNU General Public License, version 3
([`LICENSE`](LICENSE)). By sending a contribution you agree that it is
distributed under that licence, and you confirm that you have the right
to send it.

- Anything you did not create (code, text, images, audio, fonts) needs a
  licence that allows GPL-3.0 distribution, and a row in
  [`docs/third-party-resources.md`](docs/third-party-resources.md) in the
  same pull request.
- Do not copy sentences or word lists from textbooks or courses without
  written permission.

## AI assistance

AI tools are allowed and must be disclosed (НОИТ Приложение 5). Say in
the pull request which tool you used. Claude Code sessions in this
repository are exported to `docs/noit/ai/`, **including your prompts, and
that folder is public**, so keep personal data and secrets out of them.
Record work done with other tools there and in
[`docs/noit/ai-declaration.md`](docs/noit/ai-declaration.md).

## Team process

One maintainer (Yavor); other contributors, now Viktor Devanathan
(co-author for НОИТ), work through pull requests that Yavor reviews, and
everyone is helped by Claude sessions. This page is the contract for
all of them: where work is written down, how it reaches `main`, and
what the automation checks. Project rules (architecture, offline, content
as data) are in [`docs/HANDOFF.md`](docs/HANDOFF.md) and
[`docs/DECISIONS.md`](docs/DECISIONS.md).

## Setup (once per clone)

```bash
flutter pub get
bash tool/githooks/install.sh
```

This points Git at `tool/githooks/` and fetches a pinned `gitleaks` into
`.git/tools/` of the main checkout, also when run from a worktree (nothing is
installed globally):

| Hook | Runs | Time |
|---|---|---|
| `pre-commit` | secret scan of the staged changes; `dart format` check of staged Dart files | < 1 s |
| `commit-msg` | subject ≤ 80 chars; warns without an `Area:` prefix or past 72 chars | instant |
| `pre-push` | `flutter analyze --fatal-infos` and `flutter test`, unless only docs changed | ~20 s |

`--no-verify` skips a hook once; CI runs the same checks anyway.

Before a pull request, these must pass:

```bash
dart format --set-exit-if-changed lib test integration_test test_driver tool
flutter analyze --fatal-infos
flutter test
```

Never run `flutter drive` or the integration tests on a phone with real
progress: they uninstall the app. Use an emulator.

## Issues

Every piece of work that takes more than a few minutes, and every bug or
content mistake found, is an issue. Markdown plans (WORKPLAN, HANDOFF)
describe phases and context; issues are the units of work, and commits
and PRs close them.

Since 2026-12-02 every issue lives in two places: the GitHub issue (the
record; PRs say `Closes #N`) and a matching issue in Linear (team
Shavi-n) for planning. The Linear issue links the GitHub issue, its
title starts with `#N`, and its status follows the GitHub one.

A PR body names both: `Closes #N` and `Linear: SHA-N`. A PR that does
not finish its issue (for example one of several stacked PRs) may say
`Refs #N` instead; the check also accepts `Fixes` and `Resolves`. The CI job
"PR links" fails a PR with no issue reference, and fails Yavor's PRs
without a Linear key (for everyone else, until they join the Linear team,
it is a warning and Yavor adds the twin). After fixing the body, re-run
CI. How AI agents must work here is in `docs/AI_SYSTEM.md` and
`AGENTS.md`.

### Pick the form

| Form | Use it for |
|---|---|
| **Bug** | The app behaves differently from how it should |
| **German content error** | A wrong or missing word, article, plural, form, sentence or translation in the JSON; needs a source |
| **Pronunciation / audio problem** | Wrong sound, unnatural voice, no sound, English spoken by the German voice |
| **Feature** | New capability for the learner; must fit the fixed rules (offline, no leagues or hearts, content as data, speaking never schedules) |
| **Performance** | Measured slowness or size; unmeasured hunches become a Task "measure X" |
| **Task** | Engineering, docs, research, chores |
| **Question** | How something works; answered and closed, with no Linear twin |

Blank issues are switched off so every issue has the fields above.

### Labels (defined in `.github/labels.yml`)

- **exactly one `type:`**: set by the form.
- **one or more `area:`**: content, practice, srs, speech, ui, db, build, ci, docs.
- **exactly one `priority:`** at triage:
  - `p0`: broken for the learner now. Fix before anything else.
  - `p1`: next up.
  - `p2`: planned.
  - `p3`: someday.
- **one `size:`** once understood:
  - `s`: under 2 hours.
  - `m`: up to a day.
  - `l`: several days. Split it into **sub-issues** and keep the `l` on the parent.
- **flags**:
  - `needs-yavor`: only Yavor can do it (phone, ears, keys, accounts, a decision).
  - `needs-viktor`: only Viktor can do it (his НОИТ details and signature, his devices, his review).
  - `blocked`: say what blocks it in a comment.
  - `needs-info`
  - `from:commit-review`: opened by the commit rating.
- **closing without a fix**: `resolution:duplicate` (link the other issue), `resolution:wontfix` (say why) or `resolution:invalid`.

### Milestones

One per goal, each with a due date: the cloud plan (*Accounts*, *Sync*,
*Content packs and Studio*, *Pilot*), the НОИТ stages (*NOIT: idea
project*, *NOIT: submission*, *NOIT: national version*) and the other
open goals (*Pronunciation audio*, *Phone checks*, *Lesson 2*). The full
list with dates is in `docs/WORKPLAN.md` → Milestones. An issue belongs
to at most one. Close a milestone when its last issue closes.

### Board

The project **Stufe** (GitHub Projects) shows every open issue and PR:

- **Status** columns: Backlog → Ready → In progress → In review → Done.
- **Fields**: Priority, Size and Area mirror the labels; Iteration is two-week blocks.
- **Views**:
  - Board.
  - Roadmap, by milestone.
  - Needs Yavor: everything labelled `needs-yavor`.
- **Automation**: new issues land in Backlog, and closed or merged items move to Done.

The board is created by `python3 tool/github/create_board.py` (needs
`gh auth refresh -s project` once). Views and built-in workflows are set
in the browser; the script prints the exact steps.

### Writing a good issue

- The title says the problem, not the fix: "Bug: slow replay plays at normal speed".
- One problem per issue. For German mistakes, give the source.
- "Done when" is checkable by someone else.
- Link what it touches: files, item ids, commits (`a1b2c3d`), other issues (`#12`).

## Changes

### Branches and pull requests (preferred)

```text
git switch -c area/short-description      # e.g. speech/bundled-audio, content/lesson-02
… commits …
git push -u origin HEAD && gh pr create --fill
```

- PR title = the squash-commit subject (`Area: what changed`), body uses
  the template, `Closes #N` links the issue.
- CI, **Security** and **Claude review** run on every PR (Claude review
  skips pull requests from forks, which get no secrets); merge with
  **Squash and merge** when `CI result` is green (only squash merges are
  enabled; the branch is deleted after merging).
- Only the maintainer pushes to `main` directly; contributors always go
  through a PR. The ruleset "Protect main" (on since 2026-12-14) blocks
  force-push and deletion and requires `CI result`; repository admins can
  bypass it. The rest is kept by review, and for Claude sessions by the
  guard hook in `.claude/settings.json`. Direct pushes are rated
  afterwards by **Commit rating**.

### Commit messages

```text
Area: what changed, in the present tense (≤ 72 chars, hard limit 80)

Why it changed and what it means, wrapped at 72. Numbers if it is about
performance; the issue it closes ("Closes #12").
```

Areas in use: `Content`, `Practice`, `SRS`, `Speech`, `Settings`, `Library`,
`Progress`, `Today`, `Learn`, `DB`, `Sync`, `Studio`, `Build`, `CI`,
`Docs`, `Deps`, `Release`. Older commits also use milestone tags such as
`M7 (docs)`. The area groups the release notes.

## Automation (`.github/workflows/`)

| Workflow | When | What |
|---|---|---|
| **CI** | push to main, PRs, Mondays, manual | format + analyze (`--fatal-infos`), tests with a coverage table, release APK checks (no INTERNET, 16 KB, size budget `APK_BUDGET_MB`), workflow lint (actionlint, zizmor); jobs run only when their files changed; `CI result` is the gate |
| **Security** | push to main, PRs, Mondays | gitleaks over the whole history; OSV-Scanner on `pubspec.lock` |
| **Claude review** | every non-draft PR | inline review against the project rules, one verdict comment |
| **Claude** | `@claude` in an issue or PR (owner only) | answers, or implements on a branch and opens a PR |
| **Commit rating** | after CI on every push to main | scores the pushed commits (correctness, tests, architecture, constraints, docs, message) as a commit comment; a real defect becomes an issue |
| **Dependabot auto-merge** | after CI on a Dependabot PR | squash-merges the weekly *patch* group when every check is green |
| **Labels** | `.github/labels.yml` changes | makes the repo's labels match the file |
| **Release** | a `v*` tag, or by hand for an existing tag | preflight (tag = `pubspec.yaml`, on `main`), then a **draft** GitHub release with notes grouped for learners; `tool/release.sh` attaches the APK and publishes it |

The Claude workflows need the repository secret `CLAUDE_CODE_OAUTH_TOKEN`
(Yavor: `claude setup-token`, then Settings → Secrets → Actions). Without
it they skip.

## Releases

Claude prepares a release (`/stufe-release`: preview of the notes, the
version, a short highlights file, a checklist). Yavor cuts it:

```bash
tool/release.sh 1.2.0
```

The script checks a clean `main`, bumps `pubspec.yaml`
(`1.2.0+<build+1>`), runs the gates, commits `Release: 1.2.0 (...)`, tags
`v1.2.0`, pushes and builds the signed APK on the Mac (keys never leave
it). The tag starts the **Release** workflow:

1. Preflight (`tool/ci/release_preflight.sh`) refuses a tag that does not
   match `pubspec.yaml`, is not on `main` or is not newer than the last.
2. Notes (`tool/ci/release_notes.sh`): the highlights file
   `docs/releases/v1.2.0.md` if there is one, then the commits since the
   previous tag grouped by area. Areas a learner can see come first; Docs,
   CI, Deps and subjects without an area sit in a collapsed "Under the
   hood" list; `Release:` commits are left out.
3. One **draft** release per tag. Re-running only refreshes a draft's
   notes; a published release is never touched.

The script then calls `tool/ci/release_publish.sh`, which attaches
`stufe-v1.2.0-arm64.apk` and its SHA-256 to the draft, compares GitHub's
digest of the upload with the file it built, and only then publishes. Any
failure leaves a draft, never a public release without its APK, and a
release that is already published is never touched. After a failure, fix the cause and run `bash tool/ci/release_publish.sh v1.2.0`
again; it needs no rebuild. If the draft itself is missing, redo it first
with `gh workflow run release.yml -f tag=v1.2.0`. Every APK installed on the phone should come from a tag;
keep `build/symbols/v1.2.0` to de-obfuscate its crash traces. Last, the
script appends the release to `docs/VERSIONS.md` (APK and `libapp.so`
size, audio, content version, test count, the commits since the previous
tag) and commits that as `Release: log 1.2.0`: the record the final
performance report is built from.

## Dependencies

Dependabot opens grouped PRs on Mondays (pub weekly, Actions weekly,
Gradle monthly). Patch updates of Dart packages merge themselves after CI;
minor and major updates, and every Actions or Gradle update, wait for a
look at the changelog. Upgrading Flutter itself is manual (HANDOFF →
gotchas: `flutter_tts` and the Kotlin Gradle Plugin).
