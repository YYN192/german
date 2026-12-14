---
name: documentation-engineering
description: Decides which of Stufe's documents a code or setup change makes wrong, and updates them so they match the implementation exactly. Use after creating or changing a feature, screen, exercise, the architecture, the database schema, security or permissions, a dependency or asset, tests or CI, install or release steps, or content rules — and when asked "which docs need updating", "update the docs for this change", "document this feature", "is the README still right", or to fix or extend an existing Stufe document, user guide or diagram so it matches the code. This skill checks docs against the code; the noit-docs agent checks them against the regulation. Not for the end-of-session status files (stufe-handoff), release notes or CHANGELOG (generated from git log), or the НОИТ archive layout and Приложение 1 PDF (noit-docs agent).
---

# Documentation that matches the code

The НОИТ jury reads the docs and checks them against the app, and a
claim the code does not back costs points. So every document states only
what the code, a test or a measurement shows, and changes in the same
branch as the code it describes.

## 1. Map the change to documents

Look at the diff (`git diff main...HEAD --stat`, then the files). For
each kind of change, update the listed files if they describe it:

| The change… | Update |
|---|---|
| adds or changes something a learner sees or does | `docs/user-guide.md` (and its screenshot in `docs/screenshots/`), README "What it does" or "The 29 exercise types", НОИТ documentation 4.6 (`docs/noit/documentation.md`) |
| changes layers, modules, data flow or algorithms | `docs/architecture.md`, README "Architecture", HANDOFF code map |
| changes the database schema | `docs/architecture.md`; follow the `stufe-db-change` skill |
| changes security, permissions, backup or data kept | `docs/security.md`, README "Privacy and permissions", `docs/online-addresses.md` if an address or account changes |
| adds or changes a dependency, font, image, sound or copied text | `docs/third-party-resources.md`; a DECISIONS entry for a new dependency |
| changes tests or CI | `docs/testing.md`, `CONTRIBUTING.md` if a workflow changes |
| changes install, build, signing or release | `docs/installation.md`, README "Download" / "Getting started", HANDOFF "Build, run and release", `docs/VERSIONS.md` |
| changes how content is written | `docs/CONTENT_GUIDE.md` |
| measures something | `docs/PERF_LOG.md` (date, commit, device, mode) |
| uses a new AI tool | `docs/noit/ai-declaration.md` and `docs/AI_SYSTEM.md` |

`CHANGELOG.md` follows Keep a Changelog: a change a learner can notice
adds a line under "Unreleased", and only released tags get a version
heading. A change that touches a НОИТ rule also goes through the `noit-compliance`
skill.

## 2. Write it

Follow `.claude/rules/docs.md`: plain English, short sentences, active
voice, absolute dates, numbers only if measured (with commit, device,
mode). Bulgarian documents (the НОИТ PDF, declarations) follow Bulgarian
literary norms. In addition:

- **Check every claim against the source.** Open the file, run the
  command, read the test. A path you name must exist; a command you
  give must run.
- **Write for two readers.** The user guide speaks to a learner (what to
  tap, what happens); technical docs speak to a developer or juror
  (where it lives, why it works that way).
- **Diagrams only from the code.** Draw a Mermaid diagram only when it
  explains something prose cannot, and build it from the real modules
  and imports (for example `grep -rh "^import 'package:stufe" lib/features/<f>`),
  never from memory.
- **No filler.** No badges for checks that do not exist, no invented
  users or figures, no marketing adjectives, no empty sections.
- Screenshots come from the current build on the emulator
  (`-d emulator-5554`), never from a phone with real progress.

## 3. Verify and report

Run `python3 tool/ci/check_docs.py` and fix any broken link. Report the
files you changed, and any document that is now out of date but outside
this change (say which line and why) instead of silently leaving it.
