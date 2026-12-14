# Plan: AI tutor, version 1 (text chat)

Status: **approved by Yavor, 2026-12-12** (written 2026-12-10). Nothing
here is built. T0 is issue #82.

Version 1 is a single feature: a **Tutor tab where the learner texts
with an AI tutor**. The tutor knows the learner's onboarding answers
and recent lessons. It narrows packages F1, F2 and F4 of
`docs/BACKEND_PLAN.md` §9 and §12. Scenarios, "Explain my answer",
voice, end-of-session summaries and store purchase come later. This
plan is split into work packages that parallel agents can take.

"Nothing more" cuts features, not safeguards. Everything that
`docs/TUTOR_PRIVACY.md` requires stays in version 1: an account, the
age band and consent, the AI notice, the Report button, moderation and
limits.

## Contents

1. [Decisions for Yavor first](#1-decisions-for-yavor-first)
2. [What version 1 is](#2-what-version-1-is)
3. [The fastest sound way to build it](#3-the-fastest-sound-way-to-build-it)
4. [Design](#4-design)
5. [Work packages](#5-work-packages)
6. [Order, dates and collisions](#6-order-dates-and-collisions)
7. [НОИТ check](#7-ноит-check)
8. [Risks](#8-risks)
9. [Sources](#9-sources)

## 1. Decisions for Yavor first

Yavor approved every recommendation below on 2026-12-12 (DECISIONS).
Still open: **who holds the API account** (T-D1), by 2027-01-10.

| # | Decision | Recommendation |
|---|---|---|
| T-D1 | **Who pays for the model.** Every message costs money, and the project has no budget for paid tools. An Anthropic API account with credit and a hard monthly spend limit is needed before the tutor goes live, even on staging. | Decide who holds the account (a parent, like the store accounts). Set the spend limit in the Console and in `app_config`. |
| T-D2 | **The model** (backend plan decision 9). List prices on 2026-11-03, per million tokens in and out: Claude Haiku 5.5 $0.10 / $0.50, Claude Sonnet 5.5 $2 / $10, Claude Opus 5.5 $4 / $20. | Start with Haiku 5.5 at low effort; move up only if the evaluation (T5) shows Haiku fails the rubric. Final choice by 2027-02-07 for Приложение 5. Cost per message: not measured. |
| T-D3 | **A fifth bottom tab.** The shell has four: Today, Learn, Library, Progress (`lib/app/shell_page.dart`). | Add "Tutor" as the fifth tab, always visible. When the learner has no account, is under 13 or is offline, the tab explains why and what to do. A design pass with the `flutter-distinctive-design` skill first. When Today and Learn become one ladder screen (`docs/VISION.md`), the bar is back to four. |
| T-D4 | **Conversation storage.** | Memory only in version 1: the chat lives while the app runs, with a "New chat" button. No new Drift table, nothing to sync or delete. A saved history can come with backend WP B1 later. |
| T-D5 | **Streaming.** | No streaming in version 1. Short replies and a typing indicator. Add streaming only if the evaluation measures replies that are too slow. |
| T-D6 | **Who may use it before the store exists.** | Admin-granted Plus (backend F6) for testers and every jury account; limits never block an account marked `jury` (backend §14a). |

## 2. What version 1 is

The learner opens the Tutor tab and sees:

1. The AI notice: it is an AI, it can be wrong, do not share personal
   details. It is also the tutor's first message.
2. A message field and the conversation.
3. A "New chat" button and, on every tutor message, a Report action.
4. The remaining messages for today, shown calmly ("12 messages left
   today"), never as a warning or a countdown.

The tutor:

- explains German at A1–A2 level, using words from the course first;
- answers in the interface language (English, or Bulgarian once
  `docs/BULGARIAN_PLAN.md` ships), with German examples;
- knows, without being told: the learner's track, goal, exam month,
  level estimate, minutes a day, reason for learning (from a fixed
  list), the current topic, the last topics finished, and up to 20
  most-missed items with the kind of mistake;
- marks any German word outside the course list as new;
- does not ask for or keep personal details.

The tutor knows nothing else: no name, email, age, place, school,
free-text onboarding answers, audio or the review database
(`docs/TUTOR_PRIVACY.md`).

## 3. The fastest sound way to build it

Version 1 is a multi-turn chat with **no tools**, so it is not an
agent. The simplest thing that works is one Edge Function that calls
the Claude **Messages API** once per message. What was considered:

| Option | Verdict | Why |
|---|---|---|
| **Supabase Edge Function + Anthropic TypeScript SDK (`npm:@anthropic-ai/sdk`) + Messages API** | **Chosen** | Keeps the API key on the server, sits next to the accounts and limits it needs, free tier, one file of TypeScript. The SDK runs in Deno through `npm:` imports. |
| Calling the API straight from the app | Rejected | It would ship the secret key in the APK (a hard rule in `CLAUDE.md`). |
| Claude Managed Agents | Rejected | Built for agents with tools and a sandbox. Version 1 has no tools, the feature is in beta, it bills session time on top of tokens, and it keeps session history, which `TUTOR_PRIVACY.md` forbids. |
| Vercel AI SDK | Rejected | Another layer and another host, for one model call. |
| A model on the phone | Rejected for v1 | Large download, weak German at A1–A2 on mid-range phones, would break the 28.5 MB APK budget. |
| UI: `flutter_ai_toolkit` 1.2.0 | Rejected | Its dependencies include `firebase_ai`, `google_fonts` (fonts must be bundled), `image_picker` and `waveform_recorder`. Too heavy for the APK budget and against the font rule. |
| UI: `flutter_chat_ui` 2.12.0 (Apache-2.0) and `flyer_chat_text_stream_message` (MIT) | Fallback | GPL-3.0 compatible and well kept, but its theme would fight the house design and it is a new dependency. |
| UI: our own `ListView` with message bubbles and a `TextField` | **Chosen** | No new dependency, uses the house tokens and fonts, about one screen of code. |

The `claude-api` skill holds the current model ids, prices and API
rules. Every agent on T1, T2 and T5 loads it before writing code.

## 4. Design

### 4.1 One message, end to end

```
App (TutorCubit)                      Edge Function tutor-chat
────────────────                      ────────────────────────
TutorContextBuilder ─► context (JSON fields only)
history (memory)    ─► messages ──────► 1. app_config: kill switch, limits
supabase_flutter                         2. JWT → account, age band, consent
functions.invoke                         3. entitlement (Plus or jury)
                                         4. validate history and context
                                         5. take one message from the day's
                                            and month's counters (one SQL
                                            statement, fails at the limit)
                                         6. moderation of the new message
                                         7. system prompt + rendered context
                                            + history → Messages API
                                         8. handle stop reason (refusal,
                                            max_tokens)
                                         9. add token counts to tutor_usage
◄──────────────────────────────────── 10. { reply, remaining } (no text stored)
```

### 4.2 The trust boundary

Where this section and `docs/contracts/tutor-chat.md` (2026-12-13)
differ, build the contract: item ids allow hyphens, the tutor's turns are
capped at 2000 characters, and it lists the mistake kinds.

The server stores no conversation text, so the app sends the history
with every message. The server treats both the history and the context
as untrusted:

- **History:** roles alternate, start with `user`, no `system` role;
  at most 20 learner messages per chat and 600 characters per message
  (starting values, tuned by T5); older turns are dropped first when
  the total is too long.
- **Context:** structured fields only, never free text written by the
  app. The server checks each field against an allowlist and renders
  the prompt text itself:

| Field | Allowed values |
|---|---|
| `track` | `igcse` or `testdaf` |
| `goal`, `reason` | one value from the fixed lists in onboarding |
| `examMonth` | `YYYY-MM` or absent |
| `level` | `A1`, `A1+`, `A2` |
| `minutesPerDay` | 5–60 |
| `uiLanguage` | `en` or `bg` |
| `currentTopic`, `recentTopics[≤5]` | topic ids matching `^[a-z0-9_]{1,40}$` |
| `missed[≤20]` | item id (same pattern), German lemma (letters, spaces, hyphen, ≤ 40), mistake kind from a fixed list |

Anything else in the request is rejected with a 400, not ignored. This
also stops a learner from writing instructions into a field that the
prompt would repeat. The topic titles in the prompt come from a list
bundled with the function, not from the app.

### 4.3 The prompt

- One versioned file per prompt version,
  `supabase/functions/tutor-chat/prompts/v1.md`, reviewed by Yavor.
  It moves to the `tutor_prompts` table when Studio can edit prompts
  (backend F3).
- Order: the fixed rules first (who the tutor is, level limits,
  language, safety, "say you are an AI"), then the rendered context,
  then the history. The fixed part is marked for prompt caching; the
  saving depends on its length and is not measured.
- The tutor's reply language follows `uiLanguage`.
- From Duolingo's write-up of its AI features: a fixed first line, a
  rule for when the learner is stuck, short replies, and an end at the
  turn cap.

### 4.4 Model call rules (for T1)

These come from the `claude-api` skill and apply to every current
model:

- No `temperature`, `top_p` or `top_k`: the current API version
  rejects them.
- Set `effort` explicitly (start at `low` for chat); set a reply
  length cap with `max_tokens` and in the prompt.
- Check `stop_reason` before reading the text. On `refusal`, reply
  with a neutral message and count nothing against the learner. Haiku
  5.5 has no server-side fallback model; the function handles it.
- Use the SDK's typed errors; on overload, one retry, then a calm
  "try again in a minute" message.

### 4.5 In the app

- Feature folder `lib/features/tutor/{domain,data,presentation}`
  (`flutter-bloc` skill). `domain/` holds `TutorRepository`,
  `LearnerProfileSource`, `TutorContextBuilder` (pure Dart), entities
  and the sealed `TutorState`.
- `LearnerProfileSource` is an interface. Onboarding (stream 2 in
  `docs/WORKPLAN.md`) is not built yet, so version 1 ships with a fake
  that returns "unknown" for every field, and the real source plugs in
  when onboarding lands.
- Recent lessons come from the existing tables: `TopicProgress`,
  `Sessions`, `ReviewLogs` and `ItemIntros`, read through a data
  source in `lib/features/tutor/data/`.
- States: `needsAccount`, `notAllowed` (under 13, or no consent yet),
  `offline`, `limitReached`, `ready`, `sending`, `failed`. Each has
  its own calm text in `S`.
- The Report sheet lets the learner pick the messages to send; the text
  goes to `tutor_reports` and is deleted after 90 days
  (`TUTOR_PRIVACY.md`).
- Speaking never touches FSRS; neither does the tutor. It reads
  progress, it never writes it.

### 4.6 On the server

- Migration `0004_tutor`: `tutor_usage` (counts only), `tutor_reports`,
  `entitlements`, and the counter function from 4.1 step 5, with
  row-level security and pgTAP tests. If backend F1 has already
  started this migration, T1 adds to it rather than creating a second
  one.
- Secrets: the API key lives only in Supabase's function secrets, set
  by Yavor. No agent reads or prints it.
- `app_config`: `tutor_enabled`, daily and monthly message limits,
  the model id, the prompt version.

## 5. Work packages

"Owns" is the only set of paths a package edits. Hours are estimates,
not measurements.

| WP | Package | Owns | Needs | Est. h |
|---|---|---|---|---|
| **T0** | Contract: `docs/contracts/tutor-chat.md` (request, response, error codes, limits), JSON fixtures shared by the Dart and Deno tests, domain interfaces and in-memory fakes. Part of backend S0. | `docs/contracts/tutor-chat.md`, `test/fixtures/tutor/`, `lib/features/tutor/domain/` | – | 3–5 |
| **T1** | Edge Function `tutor-chat`: steps 1–10 of §4.1, validation of §4.2, Deno tests with a mocked SDK and the shared fixtures; migration `0004_tutor` with pgTAP | `supabase/functions/tutor-chat/` (not `prompts/`), `supabase/migrations/0004*`, `supabase/tests/tutor*` | T0; backend A2, A3; T-D1 for live calls | 12–16 |
| **T2** | Prompt v1 in English, with the Bulgarian reply rule; a list of 30 test questions for T5 | `supabase/functions/tutor-chat/prompts/` | T0 | 4–6 + Yavor's review |
| **T3** | Context on the device: `TutorContextBuilder`, the recent-lessons data source, the fake `LearnerProfileSource`, unit tests against the §4.2 allowlist | `lib/features/tutor/domain/services/`, `lib/features/tutor/data/context/`, `test/features/tutor/context/` | T0 | 6–8 |
| **T4** | Chat in the app: the tab, route, `TutorCubit`, the seven states, AI notice, New chat, Report sheet, remaining-messages line, strings | `lib/features/tutor/presentation/`, `lib/features/tutor/data/tutor_repository_impl.dart`, `lib/app/shell_page.dart`, `lib/app/router.dart`, `lib/app/routes.dart`, `lib/app/di.dart` (one `registerTutor()` call), `test/features/tutor/presentation/` | T0 (fake repository); T-D3; for live use backend C1 (sign-in) and C3 (`INTERNET`) | 14–20 |
| **T5** | Evaluation and cost: run T2's questions on staging under a spend cap; a rubric (stays at level, right language, says it is an AI, asks no personal data, refuses off-topic requests calmly, marks new German); tokens and cost per message into `PERF_LOG.md`; set the limits from the numbers | `tool/tutor_eval/`, `docs/PERF_LOG.md` | T1, T2; T-D1 | 6–10 |
| **T6** | Access: admin grant, the four jury accounts of §7a, the `jury` flag that skips limits, the kill switch and the public budget; part of backend F6 and G5 | `supabase/migrations/0004*` (grant function only), `docs/noit/jury-guide.md` (tutor lines) | T1 | 2–4 |

Total: about 47–69 hours plus Yavor's reviews.

## 6. Order, dates and collisions

```
T0 ──┬──► T1 ──┬──► T5 ──► limits and model (T-D2)
     │         └──► T6
     ├──► T2 ──────► T5
     ├──► T3
     └──► T4 (against the fake, then live after backend C1 and C3)
```

- T1, T2, T3 and T4 run in parallel once T0 has merged; each owns
  different folders.
- **Collisions:** T4 edits `shell_page.dart` and `router.dart`.
  `shell_page.dart` has uncommitted edits now, and Bulgarian L0/L1
  touch every page's strings. T4 adds its strings only after
  Bulgarian L1 has merged (straight into the ARB), or adds them to `S`
  before L0 starts. T1 and T6 share migration `0004`; T6 only appends
  its grant function.
- **The tutor cannot be live before** the server projects (backend
  A1), sign-in (C1), consent (A3, C2) and the `INTERNET` permission
  (C3). Until then it runs against the fake, and the release build
  stays offline.
- Suggested dates: T0 by 2026-12-17; T1–T4 by 2027-01-15; T5 and the
  limits by 2027-01-22; live on production with the jury accounts by
  2027-01-29 (backend §14a); model and version final for Приложение 5
  by 2027-02-07; freeze 2027-02-14.

## 7. НОИТ check

- Online availability: the tutor is an online part. It must work on
  production with the jury accounts from 2027-01-29 until the end of
  the competition, and the jury guide must say how to reach it.
- Приложение 5: name the model and its version, and describe the
  tutor as an AI feature of the product, separate from the AI help in
  writing the code.
- Privacy: the allowlist (§4.2) and "no text stored" are the evidence
  for the security part of the documentation (`docs/security.md`).
- Приложение 4 and a paid feature: backend decision 13 applies.
- `noit-judge` has read this plan; §7a holds its findings.

### 7a. `noit-judge` findings (2026-12-10), folded into this plan

Verdict: at risk, not disqualified. Changes:

1. **The jury must never lose the tutor.** The `jury` flag skips the
   per-account limits, the public kill switch (`tutor_enabled` turns off
   everyone except jury accounts) and the public daily budget. The
   public budget in `app_config` sits below the provider's spend limit,
   so the rest is reserved for the jury from 2027-01-30 to
   2027-06-08. T-D1 gets an owner and a date: Yavor, by 2027-01-10.
2. **Jury accounts for every state** (added to T6):
   - Plus, jury flag, no limits (the main demo);
   - Plus with normal limits, so the jury can reach the limit screen;
   - no Plus, to see the locked tab;
   - a reviewer account that can read `tutor_reports`.
3. **Приложение 5:**
   - one card А for the tutor model and one for the moderation model;
   - a test mode that runs against the fake repository, with
     instructions for starting it without any personal keys;
   - the T5 evaluation transcripts are kept in `docs/noit/ai/` as the
     alternative demonstration.
4. **No false claims.** While `LearnerProfileSource` is the fake, no
   document, screen or video may say the tutor uses onboarding answers.
5. **One design.** The backend plan now uses the same function name
   (`tutor-chat`) and points to this plan for version 1.
6. **Authors' roles (Приложение 1 §4.2).** Proposed split, for Yavor to
   decide: Viktor takes T3 and T4; Yavor or agents under his review take
   T0, T1, T2, T5 and T6.
7. **Docs this plan changes:** `docs/online-addresses.md`,
   `docs/security.md` (the allowlist, key on the server, no stored
   text), `docs/testing.md` (T1 and T5 evidence),
   `docs/third-party-resources.md` (the Anthropic SDK and the model),
   `docs/user-guide.md`, `docs/noit/jury-guide.md`,
   `docs/noit/ai-declaration.md`, `docs/HANDOFF.md`.

## 8. Risks

| Risk | Effect | Mitigation |
|---|---|---|
| No paid API account by 2027-01-15 | no live tutor for the jury | T-D1 now; the fake keeps every other screen testable |
| Haiku quality too low at A1–A2 | wrong German, weak demo | T5 rubric decides; Sonnet 5.5 is the next step up |
| Cost higher than expected | limits too tight or the spend cap hit | measure in T5 before setting limits; the kill switch in `app_config` |
| Prompt injection through the context | the tutor follows text the learner planted | structured fields and server-side rendering (§4.2) |
| A fifth tab crowds small phones | cramped bottom bar | T-D3 design pass; check at 320 dp width and 1.6× text |
| Onboarding not ready | the tutor knows less | the fake profile; recent lessons still work |

## 9. Sources

- Claude API reference, through the `claude-api` skill (model ids,
  prices cached 2026-11-03, prompt caching, stop reasons).
- Flutter AI Toolkit, versions and dependencies:
  https://pub.dev/packages/flutter_ai_toolkit/versions
- Flyer Chat (`flutter_chat_ui`): https://pub.dev/packages/flutter_chat_ui
- Flyer Chat stream message widget:
  https://pub.dev/packages/flyer_chat_text_stream_message
- Supabase Edge Functions: https://supabase.com/docs/guides/functions
- Duolingo, "Introducing Duolingo Max":
  https://blog.duolingo.com/duolingo-max/
- `docs/TUTOR_PRIVACY.md` and `docs/BACKEND_PLAN.md` §9 in this repo.
