# Backend plan: accounts, sync, Stufe Studio, the AI tutor, and where Rust fits

Drafted 2026-12-10 with Claude Code, at Yavor's request. **Status: draft,
not approved.** It changes no rule. It turns `docs/CLOUD_DECISION.md`
(accounts, sync, Studio), `docs/VISION.md` §3–4 (Stufe Plus) and
`docs/TUTOR_PRIVACY.md` (minors) into a design and into work packages
that several agents can build at the same time. Where this page and
those three disagree, they win. Choices only Yavor can make are in §14;
six of them block the start.

Hours are estimates (the WORKPLAN figure where one exists, otherwise
marked "new"). Nothing on this page is measured.

## Contents

1. Where we are on 2026-12-10
2. What we take from the best products
3. Rust: where it goes and where it does not
4. Architecture and the main design choices
5. Accounts and sign-in
6. Data model on the server
7. Sync
8. Content packs and Stufe Studio
9. The AI tutor (Stufe Plus)
10. DevOps
11. Security and privacy checklist
12. Work packages
13. Schedule, capacity and review
14. Decisions for Yavor
15. Risks
16. Sources

## 1. Where we are on 2026-12-10

| Fact | Consequence |
|---|---|
| C1, C2 and C3 are `todo`; the Accounts milestone (06.12) has passed | The plan is late before it starts. §13 re-dates it and says what moves. |
| Drift schema v1, nine tables; `ReviewLogs.id` and `SpeechAttempts.id` are auto-numbered integers; `Sessions.id` and `UserItems.id` are already UUID v4 (`Uuid` in `lib/app/di.dart`); `StudyCards.id` is `"$itemId|$facetKey"`, the same on every device | Only two tables need a new UUID column; card ids already match across devices. |
| `lib/features/backup/` already turns every table into JSON and back (`BackupCodec`, tested for identical due dates after import) | Sync reuses its row mapping instead of writing a second one. |
| `package:fsrs` 2.0.1, 21 parameters (FSRS-6), imported only by `fsrs_scheduler_adapter.dart` | Any optimizer must also produce 21 FSRS-6 parameters. |
| Supabase account: two projects, both paused, neither for Stufe | Paused projects do not count towards the free limit of two active projects, so staging and production can be created. |
| Supabase's built-in email sends **2 messages an hour** and "is not meant for production" (Supabase docs, read 2026-12-10) | Sign-up confirmation and the parent-consent link need a custom SMTP sender, and a sender usually needs a domain. New decision (§14). |
| No Rust toolchain on the Mac (`cargo` and `rustc` not found) | Installing it is Yavor's decision (CLAUDE.md, user rules). |
| This checkout has uncommitted UI changes | Agents branch from `main` in their own worktrees, never from this tree. |

## 2. What we take from the best products

| Source | What it does well | What Stufe takes |
|---|---|---|
| **Anki** | The device owns the data and the server is a copy. The review log is the truth; the scheduler state can be rebuilt from it. FSRS parameters are fitted to the learner's own history, on the device. | Drift stays the truth. Review logs are append-only and merge by union. A card can be rebuilt by replaying its log. Personal FSRS parameters are a later step behind a measured gate (§3). |
| **Cognito** (an FSRS app) | Fits parameters on the iPhone once there are about 200 reviews, and keeps them only if they predict the learner's reviews better than the defaults (awesome-fsrs list). | The same rule: fit, compare with the defaults on held-out reviews, keep the better. |
| **Duolingo Max** (Explain My Answer, Roleplay, Video Call) | Every AI feature has a script: persona and rules, a blueprint, a fixed opening line, an end after a set time, a transcript with feedback. Learning designers write the prompts. | Tutor prompts and scenarios are **content**, versioned and reviewed in Studio. Sessions have a turn cap and end with a summary. "Explain my answer" ships first, as the smallest AI feature. |
| **Speak, Praktika** (voice tutors) | Speech-to-text → model → text-to-speech; latency is the product. | Stufe already recognises speech on the device and has its own voices, so the server sees only text. Voice is client work on top of the text endpoint. |
| **Directus, Payload, Strapi** | Drafts, revisions, roles down to field level, approval flows, rollback. | Copy the model (status machine, revision table, role policies) into Supabase tables. Do not run one of them as a second server: Studio must use the app's own Dart parser and validator, and a second server is one more thing to keep alive for НОИТ. |
| **Decap CMS, LibreLingo** | Content is files in git; every change is a diff. | Publishing goes through a GitHub Action that runs the Dart validator, builds the pack and commits the JSON to the repository. Git stays the archive the jury reads. |
| **Linear, Notion** | A local operation queue, an idempotent push, a pull by cursor. | An outbox filled by SQLite triggers, a push RPC, a pull by a server sequence number. No CRDTs: the data is small and per user. |
| **PowerSync** | A sync engine over SQLite with a Flutter SDK. Free plan: 2 GB synced a month, 50 concurrent clients, deactivated after a week of inactivity. | Fallback only, if the sync package is more than a week late. It is a new dependency and a second service to keep awake. |
| **Supabase Agent Skills** (`supabase/agent-skills`, MIT) | Postgres and row-level security rules written for agents. | Install `supabase-postgres-best-practices` for every database package (decision §14). |
| **Expand and contract migrations** (common practice for databases behind mobile apps) | Old app versions keep working while the schema changes. | Every server change is additive first; removal waits until `min_app_version` excludes the old apps (§10). |

## 3. Rust: where it goes and where it does not

Yavor prefers Rust wherever it makes Stufe faster. The project rule is to
measure first (`flutter-android-perf`, `docs/PERF_LOG.md`). So Rust goes
where a measured hotspot exists or where the best existing engine is
written in Rust, and nowhere else.

| Part | Rust? | Why |
|---|---|---|
| **FSRS parameter optimizer** (fit the 21 parameters to a learner's review log) | **Candidate, behind gate R0** | This is real number-crunching over the whole log. `fsrs-rs` is the engine Anki ships. A pure-Dart optimizer also exists (`fsrs_dart` on pub.dev, FSRS-6, 21 parameters), so Rust is used only if Dart is too slow on the phone. |
| **Rebuilding a card from its merged log** (sync conflict on `study_cards`) | Same engine as above, if adopted | Replaying a few hundred reviews per card is cheap; it rides on the optimizer's choice and is not a reason on its own. |
| Content parser, validator, pack builder | No | CLOUD_DECISION requires Studio and the app to share one Dart implementation, so a Rust copy could disagree with it. 388 KB of content shows no speed problem. |
| Sync merge | No | It runs as SQL on the server and as a few Dart comparisons on the device, over small data. |
| Tutor Edge Function | No | The time goes into the model's reply, not into CPU. Supabase hosts Deno (TypeScript). |
| Studio, account flows, ops scripts, backups | No | No CPU-bound work; `pg_dump` does the heavy part of a backup. |

**Gate R0 (a measurement spike, 6–10 h, wave 0–1).** Nothing in Rust is
installed or added before R0 has answers to all of these:

1. **Speed.** Run the Dart optimizer on a realistic log (the size of a
   real backup from Yavor's phone, then ten times it) on the Xiaomi in
   profile mode. Rust is worth it only if Dart takes longer than a
   learner would wait in the background (target: under 10 s for the
   10× log, off the UI isolate). Record every number in PERF_LOG.
2. **Format.** Both optimizer candidates must produce the 21 FSRS-6
   parameters that `fsrs` 2.0.1 expects, with the same meaning.
3. **Size.** Training in `fsrs-rs` uses an ML framework. Build a
   release APK with the native library and check it against the
   28.5 MB budget CI enforces (`APK_BUDGET_MB`).
4. **Licence.** Every crate must be compatible with GPL-3.0 and listed
   in `docs/third-party-resources.md`.
5. **Web.** Find out whether `flutter_rust_bridge` on the web needs
   cross-origin isolation headers (COOP/COEP). GitHub Pages cannot set
   them, so the answer decides the web host. Drift's fastest web mode
   asks the same question.
6. **Team cost.** Viktor's setup (`docs/ONBOARDING.md`), CI (a cargo
   cache, Android NDK targets, an iOS framework) and the iOS build.

If R0 says Rust, package **R1** adds a small crate `rust/stufe_fsrs/`
behind the domain interface `ParameterOptimizer`, with the Dart
implementation kept as the fallback, so a missing native library never
breaks the app. If R0 says Dart is fast enough, R1 uses the Dart
optimizer and the toolchain is never installed. Either way the feature
ships the same: personal parameters after about 200 reviews, kept only
when they beat the defaults.

## 4. Architecture and the main design choices

```
 Android / iOS / Web app  (Drift = the truth; works offline; no account needed)
   ├─ AuthRepository ─────────► Supabase Auth: email, Google, Apple (iOS)
   ├─ SyncRepository ─ outbox ► RPC sync_push / sync_pull (row-level security: own rows)
   ├─ PackRepository ─────────► Storage: pack files; manifest with SHA-256 in a table
   ├─ TutorRepository ─ text ─► Edge Function tutor-chat (holds the AI key)
   └─ ParameterOptimizer ─────► on the device (Dart, or Rust after gate R0)

 Stufe Studio  (Flutter web; author, reviewer, admin)
   └─ edit → review → approve → "Publish"
          └─► GitHub Action: Dart validator → build pack → upload to Storage
                                            → commit JSON to assets/content/

 Ops: GitHub Actions (migrate, test, deploy, keep-alive) · staging + production
      ZimaBlade (nightly pg_dump, monthly restore test) · uptime check · kill switches
```

| # | Choice | Why |
|---|---|---|
| D1 | Custom sync, not PowerSync | Nine small per-user tables; no new service to keep awake. |
| D2 | SQLite triggers fill the outbox | Every write is captured without touching each repository method (`study_repository_impl.dart` alone has 764 lines). |
| D3 | Pull by a server sequence number, not by a time stamp | Phone clocks drift; a sequence cannot skip or repeat rows. |
| D4 | One RPC per direction, versioned (`sync_push_v1`) | Old apps keep working while the server moves on. |
| D5 | Packs are built by a GitHub Action, not an Edge Function | Edge Functions run TypeScript and cannot run the Dart validator; the Action can, and it commits to git in the same run. |
| D6 | One tutor turn per request | Edge Functions stop after 150 s idle on the free plan and have 2 s of CPU; a turn is short, a whole session is not. |
| D7 | Studio is a second Flutter app in the same repository that depends on the app package | Its preview uses the real exercise widgets, so authors see exactly what learners see. |
| D8 | Kill switches in a public `app_config` table | The tutor, sync and packs can be turned off without an app release. |

## 5. Accounts and sign-in

**Providers.** Email and password; Google; **Sign in with Apple on iOS**,
because App Store guideline 4.8 asks for an equivalent private login
when an app offers Google. Apple sign-in needs the Apple Developer
account, which the iOS build needs anyway.

**Email.** A custom SMTP sender is required before any tester signs up
(built-in: 2 messages an hour). A sender needs a verified domain; the
domain is still open in VISION §10, so it becomes a decision now (§14).

**Flows.**

1. *Signed out* is the default and loses nothing. Onboarding offers an
   account at the start and after lesson 1 (VISION §6).
2. *Sign-up* asks for the birth year first and computes the age band
   on the device (TUTOR_PRIVACY rule 1). Under 13: the screen explains
   that the app works without an account, and stops. 13–15: the learner
   enters a parent's email; the Edge Function `consent-request` sends one
   link and forgets the address; the account stays in "waiting for
   consent" (sync off, tutor off) until `consent-confirm` runs. 16+:
   the learner agrees to the privacy text.
3. *First sign-in on a device that already has progress* merges the
   local rows into the account (§7). Nothing is overwritten. If both
   sides have progress, a one-screen summary shows what was combined.
4. *Sign-out* asks whether to keep this device's progress (default:
   keep).
5. *Delete account* (also required by the App Store) calls
   `account-delete`, which removes every server row of the user in one
   transaction. The phone's data stays unless the learner also resets
   the app.

**Tokens.** `supabase_flutter` keeps the session; the refresh token
never appears in logs or backups. Deep links (email confirmation,
consent, Apple and Google) use `dev.yyn192.stufe://` on mobile and the
web origin on the web.

## 6. Data model on the server

Every table has row-level security on, one policy per action, policies
written as `user_id = (select auth.uid())`, and an index on `user_id`.

| Group | Tables | Notes |
|---|---|---|
| Account | `profiles` (user id, age band, track, consent state, created), `consents` (user id, random consent id, kind, given, withdrawn), `devices` (user id, device id, platform, app version, last sync) | No name, birth year or parent email. |
| Sync | `study_cards`, `review_logs`, `item_notes`, `sessions`, `speech_attempts`, `settings`, `topic_progress`, `item_intros`, `user_items` | Each row: `user_id`, the Drift columns, `device_id`, `updated_at` (from the device), `deleted_at` where rows can go, and `seq bigint` set by the server from one sequence on every write. Primary key `(user_id, id)`. |
| Content | `content_items` (stable id, kind, json, `rev`, `retired`, status), `content_revisions` (item id, json, author, created, note), `content_reviews` (revision id, reviewer, decision, comment), `content_packs` (version, manifest, sha256, size, `min_app_version`, published), `pack_redirects` | Status `draft → in_review → approved → published`. A reviewer cannot approve a revision they wrote. |
| Tutor | `tutor_prompts` and `tutor_scenarios` (versioned, status as content), `tutor_usage` (user id, day, turns, input and output tokens), `tutor_reports` (random session id, text the learner chose to send, created; deleted after review or 90 days), `entitlements` (user id, plan, source, valid until) | No conversation text except in a report. |
| Ops | `roles` (user id, role), `app_config` (key, value), `audit_log` (who did what in Studio and to roles) | `app_config` is readable by anyone and writable by admin only. Roles are read through a `security definer` function so policies do not recurse. |

## 7. Sync

**On the device (Drift schema v2, package B1).**

- New columns: `uuid` on `review_logs` and `speech_attempts` (filled for
  old rows in the migration; the integer key stays for local joins);
  `updated_at` and `deleted_at` where missing; nothing else changes
  shape.
- New tables: `sync_outbox` (table, row key, operation, queued at) and
  `sync_state` (cursor per table, `applying` flag, last result).
- SQLite triggers on the nine tables add a row to `sync_outbox` on
  every insert, update and delete, **unless** `sync_state.applying` is
  set (so rows that arrive from the server are not sent back).
- Signed-out learners have the triggers too, so the first sign-in sends
  everything that was ever written.

**Rules** (as CLOUD_DECISION, made exact):

| Data | Merge | Test that proves it |
|---|---|---|
| `review_logs`, `sessions`, `speech_attempts` | Union by UUID | Two devices review offline, both sync: every log once |
| `study_cards` | The later `last_review` wins; logs of both are kept. After R1, the card can be rebuilt by replaying its merged log | The same card reviewed on two offline devices: no log lost, card equals the later one |
| `item_intros` | The **earliest** `introduced_at` wins | The new-item cap counts an item once |
| `topic_progress` | Each time stamp: the earliest non-empty value wins | Guide opened on A, intro done on B: both kept |
| `item_notes`, `user_items` | The later `updated_at` wins, ties by device id; delete = `deleted_at` | Edit on A, delete on B: the later action wins on both |
| `settings` | The later write wins, except keys on the per-device list (reminder time, voice, haptics) | The reminder time stays per device |

The same rules run twice: in SQL on the server when a push arrives, and
in Dart on the device when a pull arrives. One file of JSON test cases
in `test/sync/fixtures/` is run by both pgTAP and the Dart tests, so the
two cannot disagree.

**Protocol.**

- `sync_push_v1(device_id, rows[])`: up to 500 rows per call;
  idempotent (the same row twice changes nothing); returns the new
  `seq` values. The outbox row is removed only after the server
  confirms it.
- `sync_pull_v1(after_seq, limit)`: rows with a higher `seq`, in order,
  with `has_more`. The device stores the last `seq` it applied.
- When: on start, after a session ends, when the app comes back to the
  front, and from "Sync now" in Settings. Exponential backoff on
  failure. No realtime connection: it would cost battery and buy
  nothing for one learner.
- A session never waits for sync (offline-first); sync runs between
  sessions, in the background isolate the database already uses.

## 8. Content packs and Stufe Studio

**Shared package (E2).** The parser, the validator and the
version-to-version checks (ids kept, retired or redirected; `rev` never
goes down; the version number moves the right way) move to
`packages/stufe_content/`. The app, Studio, the tests and the pack
builder all import it.

**Authoring in Studio (E5, E6).** Studio is a Flutter web app in
`studio/` that depends on the app package, signed in with the author,
reviewer or admin role. v1 edits nouns, verbs, words, phrases and
sentences; other kinds are imported from JSON as today. Every save is a
revision; validation runs in the browser on every change; the preview
shows each exercise with the app's own widgets. An author submits;
a reviewer approves or rejects with a comment; an admin publishes. The
reviewer gate is not optional for German content and tutor prompts
(BRIEF: never invent German).

**Publishing (E3).** "Publish" sends a `repository_dispatch` to GitHub
through the Edge Function `studio-publish` (which holds a GitHub token
that can only trigger that one workflow). The workflow exports the
approved items, runs the Dart validator against the last published
version, writes the pack (manifest, content, SHA-256), uploads it to
Storage, records it in `content_packs`, and commits the JSON to
`assets/content/` on a branch with a pull request. If any step fails,
nothing is published and Studio shows the error.

**In the app (E4).** On start and once a day: read the newest
`content_packs` row allowed for this app version; if it is newer,
download, check the SHA-256, apply it and the card rules of CONTENT_GUIDE
§7 (`rev` up → due in relearning; retired → suspended; redirects →
history moved) in one Drift transaction between sessions, and keep the
previous version for a rollback. Bundled content stays the floor.

**AI lesson drafts (E8, first to be cut).** The Edge Function
`draft-lesson` asks Claude for a draft on a topic, restricted to the
course word list; new words are marked `"added": true`. The draft
enters Studio as a `draft` and goes through the same review as any
other change.

**Audio for new strings** stays the existing Mac pipeline
(`tool/tts/render.sh`); the published pack lists strings without a
clip, and the app uses the phone voice for them until clips ship.

## 9. The AI tutor (Stufe Plus)

> **Version 1 is narrower (2026-12-10):** a text chat in its own tab with
> the onboarding and recent-lessons context, nothing more. It is planned
> in `docs/TUTOR_V1_PLAN.md` (packages T0–T6), which narrows F1, F2 and
> F4 below. The rest of this section is the later full version.

**What ships, in this order** (the cut list drops from the bottom):

1. **Explain my answer**: after a wrong answer, one short model turn
   that explains the rule with the course's own words. Smallest surface,
   first real test of cost and safety.
2. **Tutor tab, text**: scenarios from content (a café, introducing
   yourself, asking the way), free practice and "explain a topic". A
   turn cap per session; the session ends with a summary of three
   mistakes and new words, which the learner may add as their own cards.
3. **Voice**: on-device recognition → the same endpoint → the Stufe or
   phone voice. Push-to-talk first; interruptions later.

**Edge Function `tutor-chat`** (one turn per request; version 1 has no streaming and keeps the chat in memory, `docs/TUTOR_V1_PLAN.md`):

1. Read `app_config` (kill switch, limits).
2. Verify the JWT; read the age band, consent state and entitlement.
3. Take the day and month counters in one SQL statement that fails if
   a limit is reached (atomic, no race).
4. Run the moderation check (a small Claude model, same provider, stores
   nothing). A flagged turn ends the session with a neutral message.
5. Build the prompt: the approved template from `tutor_prompts`, the
   scenario, the profile fields TUTOR_PRIVACY allows and nothing else,
   and the conversation so far sent by the app. The fixed part is marked
   for prompt caching, since it repeats every turn.
6. Stream the reply as server-sent events; add the token counts to
   `tutor_usage`; store no text.

Conversations live in Drift on the device and can be cleared. A
"Report" button sends the text the learner chooses to `tutor_reports`.
The first screen and the first message say it is an AI and ask the
learner not to share personal details.

**Prompt structure** (from Duolingo's write-up): rules and persona;
level limits (A1–A2, prefer words the learner has met); a conversation
blueprint; a fixed first line; what to do when the learner is stuck; how
to end at the turn cap.

**Evaluation gate F4.** No prompt version is published without passing
a fixture set run against staging with a spend limit: stays at level,
stays on topic, says it is an AI, does not collect personal data, ends
flagged turns, does not invent German outside the course list without
marking it. The same run measures tokens and cost per session; those
numbers, not the list-price estimate in VISION, set the limits and the
price.

**Plus and payment (F6).** Until the store accounts exist (a parent
holds them), entitlements are granted by an admin in the table; the jury
account is one of them. Store purchase uses Google Play Billing and
StoreKit with server-side receipt checks in an Edge Function. This is
the part most likely to miss the freeze; the jury account does not
depend on it.

## 10. DevOps

| Part | Plan |
|---|---|
| **Environments** | Local (`supabase start` in Docker), **staging** and **production**, both free, EU (Frankfurt). Agents use local and staging only. |
| **Migrations** | Forward-only SQL files in `supabase/migrations/`, one PR each. **Expand, then contract**: add columns and new RPC versions first; remove old ones only after `min_app_version` in `app_config` excludes every app that used them. |
| **CI** (new jobs in `ci.yml`, path-filtered like the rest) | Apply all migrations to an empty database; pgTAP (RLS and the shared sync fixtures); `supabase db lint`; Deno tests for the functions; the two-device sync simulation; Studio web build; secret scan. The tutor evaluation runs nightly against staging, not per PR, to cap spend. |
| **Deploy** | Merge to `main` → migrations and functions to staging automatically. A tag → production, after a manual approval in a GitHub environment. Nothing else writes to production. |
| **Secrets** | Supabase secrets and GitHub environment secrets only. The model key has a monthly spend limit set in the provider's console. The GitHub token for publishing can only dispatch one workflow. |
| **Keep-alive** | A daily job calls both projects (free projects pause after seven days without activity). An uptime check runs from 2027-01-30 to 2027-06-08, the НОИТ window. |
| **Backups** | Nightly `pg_dump` and a Storage copy to the ZimaBlade, kept 30 days; a monthly scripted restore into a local Postgres with a row-count check. |
| **Watching** | Supabase advisors (security and performance) in CI on every SQL change and nightly; one saved query for errors per function and tutor cost per day. No analytics SDK in the app. |
| **Runbook** | `docs/RUNBOOK.md`, with the exact commands for: project paused, key leaked, bad pack, sync bug, tutor cost spike, restore from backup, turning a feature off. |
| **Agents and production** | The Supabase MCP in Claude may read anything and write to staging. Creating projects, changing production and changing auth settings stay with Yavor. |

## 11. Security and privacy checklist (every backend PR ticks it)

- RLS on every table; no `using (true)` except `app_config` reads;
  policies use `(select auth.uid())` and an index on `user_id`.
- pgTAP per table: user A cannot read, insert, update or delete user B's
  rows; anon reads nothing private; a learner cannot write content; an
  author cannot approve their own revision.
- The service key exists only in Edge Functions and CI; the existing
  secret scan also catches Supabase key shapes.
- Functions verify the JWT, validate input against a schema, allow CORS
  only for the app and Studio origins, and cap the body size.
- Sign-in rate limits and email confirmation on.
- `account-delete` is tested to remove every row of the user, including
  reports, usage and consents.
- Logs hold no conversation text and no email addresses.
- Age rules exactly as TUTOR_PRIVACY.

## 12. Work packages

One package = one GitHub issue with its Linear twin = one or a few PRs.
"Owns" lists the only paths the package edits, so parallel agents do not
collide. "Needs" lists what must have merged first.

| WP | Package | Owns | Needs | Est. h |
|---|---|---|---|---|
| **S0** | Contracts: `supabase/` skeleton, `docs/contracts/` (pack manifest, sync payloads, tutor request and events, scenario format), domain interfaces with in-memory fakes, strings moved to gen-l10n (done as Bulgarian L0–L1, `docs/BULGARIAN_PLAN.md`), `register<Feature>()` per feature, the three project skills (`stufe-supabase`, `stufe-sync`, `stufe-tutor`), approved dependencies in one PR | those paths, `pubspec.yaml`, `lib/core/l10n/`, `lib/app/di.dart` | §14 decisions 1–4 | 10–14 (new) |
| **R0** | Rust gate: the six measurements of §3, written to PERF_LOG and DECISIONS | `tool/bench/`, docs | – | 6–10 (new) |
| **A1** | Staging and production projects, auth providers, SMTP, email templates (committed as `supabase/config.toml` and `supabase/templates/`), keep-alive | Supabase dashboard, `supabase/config.toml`, `supabase/templates/`, `.github/workflows/keepalive.yml` | **Yavor creates the projects** | 3–5 |
| **A2** | Migration `0001`: account, sync, ops tables, RLS, pgTAP | `supabase/migrations/0001*`, `supabase/tests/` | S0 | 10–15 |
| **A3** | Functions `consent-request`, `consent-confirm`, `account-delete`; the role helper | `supabase/functions/account-*`, `consent-*` | A2 | 8–12 |
| **B1** | Drift schema v2: UUID columns, `updated_at`, `deleted_at`, outbox, sync state, triggers, migration tests (`stufe-db-change`) | `lib/db/` | S0 | 10–15 (C1) |
| **B2** | Content format: `rev`, `retired`, `redirects`; the version-to-version validator | `lib/features/content/data/models/`, `test/content/` | S0 | 5–8 (C1) |
| **C1** | Auth in the app: real `AuthRepository`, email, Google, Apple; session restore; sign-out; deep links | `lib/features/auth/` | S0; A1 for live tests | 14–20 |
| **C2** | Age gate, parent consent, privacy page, Settings → Account, delete account | `lib/features/auth/`, the account section of Settings | C1, A3 | 8–12 |
| **C3** | `INTERNET` permission and every no-INTERNET gate changed together | `android/`, `ios/`, `tool/ci/check_release_apk.sh` | C1 | 2–4 |
| **D1** | Sync engine on the device: push, pull, cursor, backoff, per-device settings, "Sync now" | `lib/features/sync/` | B1, A2 | 20–30 (C3) |
| **D2** | `sync_push_v1`, `sync_pull_v1`, merge SQL, the shared fixtures | `supabase/migrations/0002*`, `test/sync/fixtures/` | A2 | 8–12 |
| **D3** | Two-device simulation, first sign-in merge, a large backlog, a flaky network | `test/sync/` | D1, D2 | 8–12 |
| **E1** | Content tables, status machine, revisions, reviews, roles, pgTAP | `supabase/migrations/0003*` | A2 | 10–14 |
| **E2** | Shared package `stufe_content` (parser, validator) | `packages/stufe_content/` | B2 | 8–12 |
| **E3** | Publishing: `studio-publish` function and the GitHub workflow that validates, builds, uploads, records and commits | `supabase/functions/studio-publish/`, `.github/workflows/publish-pack.yml`, `tool/pack/` | E1, E2 | 10–14 |
| **E4** | Packs in the app: download, SHA-256, apply with the card rules in one transaction, rollback | `lib/features/content/data/packs/` | B2, E3 | 15–20 (C4) |
| **E5** | Studio shell: sign-in, roles, item list, search, hosting | `studio/` | E2, C1 | 10–14 |
| **E6** | Studio editors, preview with the app's widgets, review view with diff, publish button | `studio/` | E5, E1 | 25–35 (C5) |
| **E8** | AI lesson drafts | `supabase/functions/draft-lesson/`, `studio/` | E6, F1 | 10–15 (cut first) |
| **F1** | `tutor-chat` function (v1: T1 in `docs/TUTOR_V1_PLAN.md`): JWT, age and entitlement, atomic limits, moderation, caching, streaming, usage, kill switch | `supabase/functions/tutor-chat/`, `supabase/migrations/0004*` | A2, A3 | 15–20 |
| **F2** | Tutor in the app: tab, text chat, AI notice, report, limits, local conversations, "Explain my answer" | `lib/features/tutor/` | S0 (fake), C1 | 20–30 |
| **F3** | Prompts and scenarios as content: tables, Studio editor, five first scenarios (German reviewed) | `supabase/migrations/0005*`, `assets/content/tutor/`, `studio/` | E1, F1 | 10–15 |
| **F4** | Evaluation harness and cost measurement | `tool/tutor_eval/` | F1 | 8–12 |
| **F5** | Voice mode | `lib/features/tutor/`, `lib/features/speech/` | F2 | 15–20 (cut second) |
| **F6** | Entitlements: admin grant and jury account now; store purchase when the store accounts exist | `supabase/functions/entitlement-*`, `lib/features/tutor/` | F1 | 10–15 |
| **R1** | Personal FSRS parameters: optimizer behind `ParameterOptimizer` (Rust or Dart per R0), kept only if better than defaults, Settings switch | `lib/features/srs/`, `rust/stufe_fsrs/` if Rust | R0, B1 | 12–20 (new) |
| **G1** | CI jobs of §10 | `.github/workflows/ci.yml`, `tool/ci/` | S0 | 8–12 |
| **G2** | Deploy workflow: staging on merge, production on tag with approval | `.github/workflows/deploy.yml` | G1, A1 | 5–8 |
| **G3** | ZimaBlade backups and the restore test | `tool/backup/` | A2; **Yavor: NAS access** | 6–10 |
| **G4** | Uptime check, advisors report, cost query, kill-switch test, runbook | `.github/workflows/`, `docs/RUNBOOK.md` | G2 | 6–10 |
| **G5** | Security pass by a separate agent; jury accounts for every role (§14a) live on production by 29.01 and re-checked after the freeze; `docs/noit/jury-guide.md` | `docs/security.md`, `supabase/tests/`, `docs/noit/jury-guide.md` | A, C, D, F1 | 10–15 (C7) |
| **H1** | НОИТ docs: architecture, security, online addresses, Приложение 5 AI fields, test evidence in `docs/testing.md`, the privacy text for the school, requirement ids; drafts from wave 3, done 25.02 | `docs/noit/`, `docs/compliance/`, `docs/architecture.md`, `docs/testing.md` | each stream as it lands | 10–15 |

Total: about 360–520 hours for everything above, or about 300–420
without E8, F5, F6's store part and R1.

## 13. Schedule, capacity and review

**Waves** (re-dated from 2026-12-10; a package starts the day its
"Needs" have merged, so waves are a guide, not walls):

| Wave | Dates | In parallel | Leaves the wave when |
|---|---|---|---|
| 0 | 10.12–14.12 | §14 decisions; S0; R0 | S0 merged; `noit-judge` run on this plan |
| 1 | 15.12–05.01 | A1–A3, B1–B2, C1, E2, F2 (on the fake), G1 | pgTAP green; schema v2 migration tests green; sign-in works on staging; CI green |
| 2 | 06.01–25.01 | C2–C3, D1–D3, E1, E3, E4, F1, F4, G2–G3 | two-device sync green; a pack built by the Action applies on a phone; the tutor answers on staging |
| 3 | 26.01–14.02 | E5–E6, F3, F5, F6 (admin grant), R1, G4, H1 drafts | **production live with every jury account by 29.01** (the НОИТ window opens 30.01); Studio publishes a pack the app downloads; tutor text complete; **freeze 14.02** |
| 4 | 15.02–01.03 | G5, H1 final, fixes only | test accounts re-checked against production; Приложение 1 documentation done **25.02**; upload 01.03 |
| Later | 01.03–08.05 | E8, store purchase, national-round items | – |

**What moves.** The Sync milestone (10.01) is not reachable from here;
the realistic date is **25.01**, which squeezes the pilot (01.02). The
pilot starts without accounts anyway until the school approves the
privacy text (WORKPLAN), so the pilot date can stay.

**Capacity.** About nine weeks to the freeze. Agents write the code;
the limit is **review and decisions**: Yavor approves every PR, and
Viktor's stream 3 needs review too. Yavor's weekly hours are not known.
Rules that keep review fast:

- A PR changes at most about 400 lines, not counting generated files
  and fixtures.
- Every PR passes `stufe-review`, the Claude review job and Greptile
  before Yavor sees it, and states which §11 items it ticks.
- No more than three backend PRs wait for Yavor at once; agents pick up
  the next package instead of stacking PRs.
- Merge order inside a wave: migrations before the code that uses them;
  contracts before implementations.

**If time runs short, cut in this order** (WORKPLAN's order, extended):
E8 → F5 → R1 → the web version → F6's store part → Studio down to nouns
only. Decide the first three cuts at the end of wave 2 (25.01), not at
the freeze: a smaller app that is fully finished scores better on
„Степен на завършеност“ than a larger unfinished one (`noit-judge`,
2026-12-10). Never cut A2, D3, the pgTAP tests, `account-delete` or G2: they
are what the jury, the stores and the school look at.

## 14. Decisions for Yavor

The first six block wave 0.

| # | Decision | Recommendation |
|---|---|---|
| 1 | New dependencies: `supabase_flutter`; `sign_in_with_apple` and `google_sign_in` for native sign-in | Approve now |
| 2 | Create Supabase staging and production (free, Frankfurt); the two paused projects stay paused | Approve; Yavor creates them |
| 3 | A sending domain and a free SMTP provider for sign-up and consent emails | Choose the domain now (VISION §10 left it open); the built-in sender cannot serve testers |
| 4 | Install the Supabase agent skill (`npx skills add supabase/agent-skills --skill supabase-postgres-best-practices`) | Approve; MIT, instruction files only |
| 5 | Custom sync, not PowerSync | Approve; PowerSync only if D1 is a week late |
| 6 | Run gate R0 before any Rust; install the Rust toolchain only if R0 says so | Approve |
| 7 | Move the Sync milestone from 10.01 to 25.01 | Approve, or cut scope elsewhere |
| 8 | Supabase Pro for the НОИТ window | Decide by 2027-01-20, before the window opens on 30.01 |
| 9 | Tutor model and per-learner limits | Decide from F4's measured cost, by 2027-02-07: Приложение 5 card А must name the model and version |
| 10 | Reviewers: which German teachers, and do they accept | Ask before E6 |
| 11 | Store accounts held by a parent (Play, App Store) | Start now; F6 and the iOS build need them |
| 12 | The model provider's current terms on data use, retention and output ownership, for the privacy page and the copyright rule | Read before F1 goes live |
| 13 | Приложение 4 grants the product free use in Bulgarian education, but Plus is paid | Plus free for Bulgarian schools and the jury, said in the documentation; the regulation does not settle it, so Yavor decides |

## 14a. НОИТ check of this plan (`noit-judge`, 2026-12-10)

Verdict: nothing disqualifies Stufe, but four sections could have. The
plan above now includes these fixes:

- **Online availability.** Production and every jury account go live by
  29.01, before the window opens on 30.01. The window lasts until at
  least 08.06.2027 (regulation II.2.1, IV.1).
- **Test accounts.** Learner 16+, learner 13–15 with consent given,
  Plus learner, Studio author, reviewer and admin, all listed in
  `docs/online-addresses.md` and walked through in
  `docs/noit/jury-guide.md`. Limits and kill switches never block an
  account marked `jury` in `entitlements`.
- **Source code.** Auth settings and email templates are committed as
  `supabase/config.toml` and `supabase/templates/`, not set only in the
  dashboard (part of A1).
- **Приложение 5.** Card А names the tutor model and version and says
  how to run it without personal keys; E8 drafts get their own Б
  records; every agent session stays logged (the Stop hook already does
  this). The declaration says the authors can explain what AI produced,
  so every SQL and sync PR carries a short explanation Yavor has read
  and can repeat at the defence.
- **Evidence.** pgTAP and two-device sync results go into
  `docs/testing.md` as „доказателства от тестване“; R1's comparison with
  the default parameters goes into PERF_LOG and the defence.
- **Rust.** Neutral at best for the score unless measured; a measured
  "Dart is enough" from R0 defends just as well. Gate R0 stays.
- **Open.** 6в mentions „книжовно-езиковите норми“ while the UI is
  still English-only (Bulgarian: `docs/BULGARIAN_PLAN.md`); and the licences of `fsrs-rs` and
  `fsrs_dart` and the App Store terms against GPL-3.0 are not checked yet
  (R0 item 4 covers the crates).

## 15. Risks

| Risk | Answer |
|---|---|
| Review is the bottleneck, not coding | PR size limit, automated review first, three PRs in flight at most |
| Sync loses or duplicates progress | UUIDs, union of logs, one set of fixtures run on both sides, D3 simulations; the JSON backup stays as a safety net |
| A bad pack | Validator against the last version, SHA-256, one transaction, rollback, git history |
| Tutor cost or abuse | Atomic limits, moderation, spend limit at the provider, kill switch |
| Email cannot be sent | Custom SMTP before any tester signs up (decision 3) |
| A free project pauses during НОИТ | Daily keep-alive, uptime check, Pro for the window if needed |
| Rust adds weight for little speed | Gate R0; Dart fallback behind an interface |
| Minors' data | TUTOR_PRIVACY rules, no account under 13, consent 13–15, delete account, no text stored |

## 16. Sources

Read on 2026-12-10 unless noted.

- Supabase Edge Function limits: https://supabase.com/docs/guides/functions/limits
- Supabase custom SMTP (built-in sender limits): https://supabase.com/docs/guides/auth/auth-smtp
- Supabase billing (paused projects and the free limit): https://supabase.com/docs/guides/platform/billing-on-supabase
- Supabase Agent Skills: https://supabase.com/docs/guides/ai-tools/ai-skills
- Supabase managing environments: https://supabase.com/docs/guides/deployment/managing-environments
- PowerSync pricing: https://powersync.com/pricing
- FSRS tutorial (optimizer, minimum reviews): https://github.com/open-spaced-repetition/fsrs4anki/blob/main/docs/tutorial.md
- Awesome FSRS (Cognito's on-device optimizer rule): https://open-spaced-repetition.github.io/awesome-fsrs/
- `fsrs_dart` (Dart optimizer): https://pub.dev/packages/fsrs_dart
- flutter_rust_bridge: https://github.com/fzyzcjy/flutter_rust_bridge
- App Store guideline 4.8, summarised: https://www.monterail.com/blog/apple-sign-in-app-development
- Duolingo Max and the Video Call prompt design: https://blog.duolingo.com/duolingo-max/, https://blog.duolingo.com/ai-and-video-call/
- Headless CMS comparison: https://focusreactive.com/blog/compare-open-source-cms-in-2026/
- Internal: `docs/CLOUD_DECISION.md`, `docs/VISION.md`, `docs/TUTOR_PRIVACY.md`, `docs/WORKPLAN.md`, `docs/BRIEF.md` §1
