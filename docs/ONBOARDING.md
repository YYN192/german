# Onboarding: working on Stufe with Claude Code

For a new contributor (first: Viktor Devanathan, 2026-10-25). It takes
about an hour on a machine that already has Flutter, and an afternoon on
one that does not.

## 1. Accounts

| What | Why | Who sets it up |
|---|---|---|
| A GitHub account, with two-factor sign-in | To push branches to `YYN192/german` (public since 2026-12-07; reading needs no invitation) | You; then Yavor invites you as a collaborator and you accept the email |
| Your own Claude plan with Claude Code (Pro or Max) | Your sessions run on your plan; accounts are never shared | You |
| `gh` signed in (`gh auth login`) | Issues, PRs and CI from the terminal and from Claude | You |

You get no signing keys, no `android/key.properties`, no Supabase keys and
no access to Yavor's phone. Nothing in the work needs them.

## 2. The machine

- **Flutter 3.50.3** exactly (`flutter --version`), the version CI uses.
  With fvm: `fvm install 3.50.3 && fvm use 3.50.3`.
- **Android Studio** with the Android SDK (API 36, build-tools 37.0.0) and
  an emulator. The docs assume one named `Pixel_9_API_36`
  (Device Manager → Pixel 9, API 36).
- `git`, `gh`, `python3` (the Claude hooks and the tools need it).
- macOS, Linux and Windows all work for the app and tests.
  `tool/tts/render.sh` (pronunciation audio) needs an Apple Silicon Mac
  and about 13 GB of models; if you do not have one, Yavor renders audio.

## 3. The clone

```bash
gh repo clone YYN192/german stufe && cd stufe
bash tool/githooks/install.sh        # secret scan, format check, pre-push tests
flutter pub get
dart format --set-exit-if-changed lib test integration_test test_driver tool
flutter analyze --fatal-infos         # 0 issues
flutter test                          # all green
flutter emulators --launch Pixel_9_API_36 && flutter run
```

If all three gates pass on a fresh clone, the setup is right. If one
fails, open an issue (Task) with the output before changing anything.

## 4. Claude Code

1. Install Claude Code (https://code.claude.com/docs) and sign in with
   your own account.
2. Start it **in the repository root** (`cd stufe && claude`, or open the
   folder in the desktop app). The first time, it asks whether you trust
   the folder: say yes, or the shared permissions and hooks stay off.
3. Check what loaded: `/status` (setting sources should include *Project
   settings*), `/context` (CLAUDE.md and rules), `/skills` (the `stufe-*`
   skills, `flutter-bloc`, `flutter-distinctive-design`,
   `flutter-android-perf`, `noit-grader`), `/hooks` (the guard and the
   formatter).
4. Model and effort: Opus 5.5 at its default effort (medium) for everyday
   work; `/effort xhigh` for the schema, sync, security and hard bugs.
5. Optional personal notes for your sessions only: create
   `CLAUDE.local.md` in the repository root (gitignored), for example your
   OS, your emulator's name, or how you like answers written.
6. Start your first session with `/stufe-session`, which loads the
   project's workflow.

What is shared through git, and what is yours:

| Shared (committed) | Yours (not committed) |
|---|---|
| `CLAUDE.md`, `.claude/rules/`, `.claude/skills/`, `.claude/agents/`, `.claude/settings.json`, `.claude/hooks/` | `CLAUDE.local.md`, `.claude/settings.local.json`, your auto memory in `~/.claude/projects/…`, your `~/.claude/` |

A change to the shared files changes everyone's sessions, so it goes
through a PR like code.

## 5. How work flows

1. Pick an issue (the board, or `gh issue list --label "priority:p1"`).
   Assign yourself so you and Yavor never work on the same thing.
2. In Claude: `/stufe-issue <number>`. It branches, plans when the change
   is large, implements, runs the gates, records decisions and opens a PR
   after asking you.
3. CI, Security and Claude review run on the PR. Yavor reviews and merges
   (squash). You never push to `main` yourself. GitHub refuses a
   force-push, a deletion or a commit without a passing `CI result`; the
   rest of the rule is kept by review, and the guard hook only stops your
   Claude sessions, not your own terminal.
4. Before you stop for the day: `/stufe-handoff`.

Other skills: `/stufe-gates`, `/stufe-content` (German content),
`/stufe-release` (prepare a release for Yavor to cut),
`/stufe-db-change` (schema), `/stufe-phase C1` (the cloud plan),
`/stufe-review <pr>` (review a PR against the rules), `/noit-grader`
(how the jury would score the project). The `german-checker` agent
reviews German in a content diff.

## 6. Rules that are easy to break

- Never run `flutter drive` or integration tests on a real phone: they
  uninstall the app and its progress. Emulator only.
- Never invent German. Content mistakes need a source.
- Never put German words in Dart, or a secret anywhere.
- Never reuse or delete a content id (CONTENT_GUIDE §7).
- A new dependency, a schema change that is not in WORKPLAN, or anything
  touching accounts, money or the server: ask Yavor first (`needs-yavor`).

## 7. Where to read more

`CLAUDE.md` (the short version), `docs/VISION.md` (what Stufe is for and
what gets built in which order), `CONTRIBUTING.md` (issues, labels,
branches, CI), `docs/HANDOFF.md` (status, code map, gotchas),
`docs/WORKPLAN.md` (what is next), `docs/CLOUD_DECISION.md` (accounts,
sync, Studio), `docs/BRIEF.md` (the original spec) and `docs/DECISIONS.md`
(everything that changed since).
