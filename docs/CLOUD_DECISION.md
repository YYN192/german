# Accounts, sync and Stufe Studio: decision

Status: **approved by Yavor on 2026-10-23**. Written 2026-10-23 against
commit `bac81d9`. The phased plan is in `docs/WORKPLAN.md` → Accounts, sync
and Stufe Studio; the deviation from the brief is in `docs/DECISIONS.md`.

> **Read with `docs/VISION.md` (2026-12-07).** Accounts, sync and
> Studio stay as decided here. Two points are overtaken: VISION §4 asks
> for a native iOS app by 1 March 2027, where this file plans only a
> web version beside the Android app; and it puts Claude drafting new lessons in Studio
> before the upload, where this file puts AI drafts after it and first in
> line to be cut. The vision also adds Stufe Plus, an AI tutor whose key
> lives in a Supabase Edge Function. Since 2026-12-07 the dates follow
> the "Build plan to 01.03.2027" in `docs/WORKPLAN.md`, and the age and
> consent rules follow `docs/TUTOR_PRIVACY.md` (BRIEF §1.10); the
> budget for Plus is still open (`docs/research/VISION_AUDIT.md`).

## Summary

Stufe gets optional accounts that sync a learner's progress across their
phone, tablet and laptop, and a content management system, **Stufe
Studio**, where lessons are written, reviewed and published without a new
app release. The phone stays the main copy of a learner's data: the app
works fully offline and without an account, and signing in turns on
sync. The server is **Supabase Cloud** (free plan, EU region). Yavor's
**ZimaBlade** NAS takes nightly backups and runs a test copy; it is never
the server the jury or the testers depend on.

## Why

- **Real users.** At least 100 testers: classes at school, the German
  teachers, Yavor's own German teacher and friends. They use more than
  one device and must not lose progress.
- **НОИТ.** A login, user roles and a content pipeline are what the
  commission expects from a project of this size, and an app that can
  become a product scores better on *приложимост*. Yavor's experience of
  the competition is the reason; it overrides the brief's
  "no accounts" rule.
- **Content at scale.** Lessons, review by a teacher and pronunciation
  audio are easier to run from one tool than by hand-editing JSON.

## What stays

- **Offline-first.** Every screen works with no network and no account.
  Bundled lessons stay in the APK, so a fresh install works offline.
- **Drift is the source of truth on the device.** The server is a copy
  to sync with, never something a screen waits for.
- **The backup file.** JSON export and import keep working without an
  account.
- **Private by default.** No analytics, no ads, no tracking. The server
  holds only what sync needs.

## Hosting

| Part | Where | Cost |
|---|---|---|
| Database, sign-in, file storage, server functions | Supabase Cloud, free plan, EU (Frankfurt) | €0; Pro ($25/month) only if a limit is hit |
| Stufe Studio and the web version of the app | Static hosting (GitHub Pages or Cloudflare Pages) | €0 |
| Nightly backups, restore tests, a test copy of the schema | ZimaBlade NAS at home | €0 (owned) |
| Audio rendering | Yavor's Mac (Qwen3-TTS + Whisper, as now) | €0 |

**Free-plan limits** (supabase.com/pricing, read 2026-10-23): 500 MB
database, 1 GB file storage, 5 GB egress, 50,000 monthly active users, 2
active projects. Free projects **pause after one week without activity**:
a daily GitHub Actions job pings the project, and an uptime check watches
it through the НОИТ window. Bundled audio is 7.1 MB per lesson today.

**Why not the ZimaBlade as the server.** A quad-core Celeron (N3450 class)
with 16 GB RAM can run PocketBase for 100 users, but a power cut, router
reboot or ISP outage at home during the НОИТ window would make the
project unreachable, which can disqualify it. It also cannot run the
audio pipeline (Qwen3-TTS 1.7B with MLX Whisper needs the Mac).

**Why not Firebase.** Firestore stores documents, not the nine relational
tables Stufe has; Cloud Storage needs the paid Blaze plan since
2026-02-03; and the SDK weighs on the 28.5 MB APK budget.

## Roles

| Role | Who | Can |
|---|---|---|
| Learner | Anyone who signs up | Sync their own progress; nothing else |
| Reviewer | German teachers | Read drafts in Studio, comment, approve or reject |
| Admin | Yavor | Everything in Studio: write, publish, retire, manage roles |

Every role has a test account in the НОИТ documentation.

## Accounts and privacy

- **Sign-in:** email and password, and Google. No account is needed to
  use the app.
- **Delete account** in Settings removes every server row of that user;
  the data on the phone stays unless the learner also resets the app.
- **Privacy page** in the app and on the web says what is stored, where
  (EU), for how long, and how to delete it.
- **Minors.** One rule for every country (`docs/TUTOR_PRIVACY.md`,
  2026-12-07): sign-up asks for the birth year and keeps only the age
  band; no account under 13; a parent's email consent from 13 to 15;
  own consent from 16. The school is asked to approve the privacy text
  before pilot testers get accounts.
- **Keys.** The app ships only Supabase's public (anon) key; every table
  is protected by row-level security. The service key, the database
  password and any AI key live only in Supabase secrets, GitHub secrets
  or on the ZimaBlade, never in the repo.

## Sync

The device keeps working offline; changes are queued and pushed when a
network is there, then the device pulls what other devices changed.

| Data | Rule |
|---|---|
| `ReviewLogs`, `Sessions`, `SpeechAttempts` | Append-only; rows get UUIDs (today `ReviewLogs.id` is an auto-numbered integer, which would collide across devices); sync is the union |
| `StudyCards` | The card with the later `lastReview` wins; the logs of both devices are kept. Replaying FSRS from the merged log is a later improvement |
| `ItemNotes`, `TopicProgress`, `ItemIntros`, `UserItems` | Last write wins by `updatedAt`, ties broken by device id; deletions are tombstones (`deletedAt`) |
| `SettingsEntries` | Last write wins; a list in phase C3 marks the settings that stay per device (reminder time, voice) |

Every synced table gets `userId`, `updatedAt` and, where rows can be
deleted, `deletedAt` (Drift schema v2). Row-level security lets a user
read and write only rows with their own `userId`.

## Content: packs and the rules for changing them

Published content becomes **packs**: an immutable, numbered version of
the curriculum (the existing `contentVersion`), stored in Supabase and
downloaded by the app. The bundled lessons are the floor.

### Versions

- **Patch** (1.4.0 → 1.4.1): fixes to existing items.
- **Minor** (1.4 → 1.5): new items, topics or lessons.
- **Major** (1 → 2): a format change; the pack sets `minAppVersion`, and
  an older app keeps its current content until it is updated.

### What happens to a learner's cards

Cards are keyed by the item id (`"$itemId|$facetKey"`), so the rules
are about ids.

| Change | Rule | The learner's card |
|---|---|---|
| Fix a typo, translation, example or note | Same id | Keeps its schedule and history |
| Change an **answer** field (a noun's article, gender or plural, a verb form, a word's German) | Same id; the item's `rev` goes up | Due now in relearning; stability, difficulty and history are kept; the session shows "Corrected: der → die" once |
| Remove an item | Never delete: set `"retired": true` | Suspended; history kept; excluded from counts. Un-retiring the same id brings the card back |
| Rename, split or merge | The pack's `redirects` map sends old ids to new ones | Moved to the new id on download, with history |
| Add a facet | Same id | A new card when the item is introduced |
| Remove a facet | Same id | That facet's card is suspended |

**Never reuse an id**, even after it was retired. The learner's own cards
(`UserItems`) are never touched by packs.

### Checks before publishing

The validator (today `test/content/content_integrity_test.dart` and the
parser) also compares a new version with the last published one:

- every id in the old version is still present, retired, or redirected
- redirect targets exist, are not retired, and do not chain
- an answer change raises `rev`; `rev` never goes down
- the version number goes up in the way the change requires

### Download and apply

The app checks the pack's SHA-256, applies it and every card rule in one
Drift transaction, and keeps the previous version so a broken pack can
be rolled back. A pack never blocks a session: it is applied between
sessions.

## Stufe Studio

A Flutter web app in this repository, signed in with the admin or
reviewer role. It shares the content parser and the validator with the
app (moved into a shared Dart package in phase C5), so Studio cannot
publish what the app would reject.

- **v1 (before the feature freeze):** edit the main item types (nouns,
  verbs, words, phrases, sentences); preview an item as each exercise
  shows it; draft → reviewer approval → publish a pack. Other types are
  imported from the JSON files as today.
- **Later (before the national round):**
  - **AI drafts**: Studio asks a Supabase server function, which holds
    the API key, for a draft lesson from Yavor's materials. A draft is
    never published without a reviewer's approval (BRIEF §14: never
    invent German).
  - **Audio queue**: published strings without a clip become audio jobs.
    `tool/tts/render.sh` on the Mac takes the jobs, renders and checks
    them as now, and uploads the clips to Supabase Storage.

## Backups (ZimaBlade)

- Nightly `pg_dump` of the database and a copy of Storage, kept 30 days.
- A monthly restore into a local Postgres container on the NAS, with a
  row-count check, so the backups are known to work.
- The connection details live only on the NAS.

## НОИТ requirements this adds

- **Reachable** from at least a week before the regional round until a
  month after the national round (Регламент 2026–2027, IV.1), and for
  software applications from the regional registration to the end of
  the national round (II.2). On the 2026–2027 schedule that is
  2027-01-30 (electronic submission opens) to at least 2027-06-08 (a
  month after the national round on 2027-05-08); corrected 2026-12-02
  from "about 27.02 to 10.06.2027". It needs the keep-alive job, the
  uptime check, and Pro for those months if the free plan's pausing is
  a risk.
- **Test accounts** for learner, reviewer and admin in the
  documentation, checked against the live server before upload.
- **Security** (*защита от популярни атаки*): row-level security tests,
  rate limits on sign-in, no secrets in the client.

## Risks

| Risk | Answer |
|---|---|
| The time budget (C1–C6: 150–220 h to the freeze; with C7, 165–245 h to the upload) | Cuts in a fixed order: AI drafts and the audio queue first (already after the upload), then the web version, then Studio down to nouns only |
| The free plan pauses or hits a limit | Daily ping; move to Pro for the НОИТ months |
| Sync loses or duplicates progress | UUIDs, union of logs, tests that sync two simulated devices offline and back |
| A bad pack | Validator against the last version, SHA-256, transaction, rollback |
| Minors' data | Optional accounts, EU region, no account under 13, parent consent 13–15 (`docs/TUTOR_PRIVACY.md`), delete account |

## Sources

- Supabase pricing and limits: https://supabase.com/pricing
- Supabase self-hosting requirements: https://supabase.com/docs/guides/self-hosting/docker
- Firebase Cloud Storage and Blaze (2026): https://magora-systems.com/firebase-pricing/
- ZimaBlade hardware: https://www.zimaspace.com/docs/zimaboard/Hardware-Brief
- Anki's local-first model and self-hosted sync: https://docs.ankiweb.net/sync-server.html
- LibreLingo (courses as files in git): https://github.com/kantord/LibreLingo
