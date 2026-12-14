# Contract: `tutor-chat`, version 1

Written 2026-12-13 for issue #82 (package T0 of the tutor plan,
`docs/TUTOR_V1_PLAN.md`). It fixes what the app sends to the Edge
Function `tutor-chat` and what comes back. The server (T1), the prompt
(T2), the context on the device (T3) and the chat screen (T4) all build
against this file. Privacy rules: [TUTOR_PRIVACY.md](../TUTOR_PRIVACY.md).

Nothing here is live. The app has no tutor screen, no network call and
no account yet; the domain code and an in-memory fake exist so the other
packages can start.

## Shared evidence

- Fixtures: `test/fixtures/tutor/`. One JSON file per case. The Dart
  tests (`test/features/tutor/domain/`) and the Deno tests of T1 read
  the same files, so both sides reject the same requests.
  - `requests/valid/*.json`: `{ "description", "request", "expect": { "valid": true } }`
  - `requests/invalid/*.json`: `{ "description", "request", "expect": { "status": 400, "code": "invalid_request", "field": "<path>" } }`.
    Each file breaks exactly one rule; `field` is the path of the first
    field that breaks it, for example `context.missed[0].lemma`.
  - `responses/*.json`: `{ "description", "status", "body", "expect": { "reply", "remainingToday" } | { "code", "detail" } }`
- Dart: `lib/features/tutor/domain/`. `TutorRequest.parse` checks a
  request exactly as the server must; `TutorReply.parse` reads a
  response into a reply or a `TutorFailure` (its `message` is the
  `field` or `period`). `TutorRepository` and `LearnerProfileSource`
  have in-memory fakes in `domain/fakes/` for tests and a test mode
  without personal keys. `TutorLimits` holds the caps.

## Request

`POST /functions/v1/tutor-chat` with the learner's Supabase session in
the `Authorization` header and this JSON body:

```json
{
  "version": 1,
  "chatId": "6f1c2b9e-3d4a-4f5b-8c6d-7e8f9a0b1c2d",
  "context": {
    "track": "igcse",
    "level": "A1+",
    "uiLanguage": "en",
    "currentTopic": "gender_die",
    "missed": [{ "itemId": "noun-ameise", "lemma": "Ameise", "kind": "gender" }]
  },
  "messages": [
    { "role": "user", "text": "Why is it die Ameise?" }
  ]
}
```

| Field | Rule |
|---|---|
| `version` | the number `1`. `1.0` counts too: JavaScript cannot tell them apart |
| `chatId` | a random UUID v4, lower case. "New chat" makes a new one. It is the "random session id" of `TUTOR_PRIVACY.md`: it lets a report name its chat without the user id. |
| `context` | an object, required, may be empty (below) |
| `messages` | the whole chat so far, oldest first, ending with the new learner message (below) |

Any other top-level key is rejected.

### Context

Every field is optional. **Absent means unknown.** The app leaves out a
field it does not know; it never sends `null`, an empty string or a word
such as `"unknown"`, and the server rejects them. An empty list may be
sent and means the same as an absent one.

| Field | Allowed values |
|---|---|
| `track` | `igcse` or `testdaf` |
| `goal` | `exam`, `level` or `practice` (provisional, see below) |
| `reason` | `school`, `university`, `work`, `travel`, `family`, `interest` or `other` (provisional) |
| `examMonth` | `YYYY-MM`, month 01–12 |
| `level` | `A1`, `A1+` or `A2` |
| `minutesPerDay` | a whole number from 5 to 60; `15.0` counts as 15 |
| `uiLanguage` | `en` or `bg` |
| `currentTopic` | a topic id: `^[a-z0-9_]{1,40}$` |
| `recentTopics` | up to 5 topic ids, most recent first |
| `missed` | up to 20 objects `{ "itemId", "lemma", "kind" }`, most missed first |

A `missed` entry has exactly these three keys:

- `itemId`: a course item id, `^[a-z0-9][a-z0-9_-]{0,39}$`. Ids that
  start with `user-` (the learner's own cards) are rejected: their text
  is written by the learner, so it is neither a course word nor safe to
  repeat in the prompt.
- `lemma`: the German word or phrase as the course writes it: letters
  `A–Z a–z Ä Ö Ü ä ö ü ß`, single spaces or hyphens between them, 1–40
  characters. Before sending, the app removes every other character
  (`?`, `!`, commas, full stops). The source depends on the item type:

  | Item | `lemma` comes from |
  |---|---|
  | noun | `lemma`, without the article |
  | verb | `infinitive` |
  | word, phrase, chunk | `german` |
  | letter | `glyph` |
  | pronoun | `pronoun` |

  Sound rules, minimal pairs, gender rules, sequences and own cards have
  no single German word, so they are never sent. Every course item of
  the types above fits the pattern (checked 2026-12-14; the longest is
  30 characters).
- `kind`: the facet the learner gets wrong, as the scheduler stores it
  (`lib/features/srs/domain/entities/facet.dart`): `meaning`,
  `production`, `gender`, `plural`, `number`, `dictation`,
  `conjugation`, `name`, `produce`, `acc`, `perfekt`, or `form` for
  every `form:<person>` facet. The facets `rule`, `discriminate`,
  `apply`, `order` and `recall` belong to items without a German word
  and are not kinds here.

Duplicates in `recentTopics` or `missed` are allowed; the app does not
send them, and the server does not check for them.

Any other key in `context` or in a `missed` entry is rejected, not
ignored. So are the fields that `TUTOR_PRIVACY.md` never lets leave the
device: name, email, birth year or age band, location, school,
free-text onboarding answers, audio and the review database. The server
renders the prompt text from these values itself; topic titles come
from a list bundled with the function, never from the app.

**Provisional lists.** Onboarding (stream 2 in `docs/WORKPLAN.md`) is
not specified yet, so `goal` and `reason` hold placeholder values. The
onboarding spec sets the final lists; changing them is a contract
change (see "Changing this contract"). Until the real
`LearnerProfileSource` lands, the app ships a fake that knows nothing,
so the request carries no `track`, `goal`, `reason`, `examMonth`,
`level` or `minutesPerDay`, and no document may say the tutor uses
onboarding answers.

**Deviation from the plan.** Plan §4.2 gives item ids the pattern
`^[a-z0-9_]{1,40}$`. Every course item id has a hyphen (`noun-ameise`,
`acc-01`), so the pattern above allows hyphens. Topic ids keep the
plan's pattern.

### Messages

The server stores no conversation text, so the app sends the whole
chat with every message (`TUTOR_PRIVACY.md`). The server treats it as
untrusted.

| Rule | Value |
|---|---|
| Keys of a message | exactly `role` and `text` |
| `role` | `user` or `assistant`; there is no `system` role |
| Order | the first is `user`, roles alternate, the last is `user` (the new message) |
| Learner messages per chat | 1 to 20, counting the new one |
| `user` text | 1–600 characters, not blank |
| `assistant` text | 1–2000 characters, not blank |

"Blank" means nothing but spaces, tabs and line breaks (U+0020, U+0009,
U+000A, U+000D). Every other character counts as text, so Dart and
JavaScript agree.

"Characters" are UTF-16 code units: `String.length` in Dart and in
JavaScript, so both sides count the same.

The AI notice that opens the chat is drawn by the app and is never sent
as a message. The tutor's own replies are sent back as `assistant`
messages; the server cannot check that they are the replies it gave,
which is why they have a length cap too. The app knows the caps: after
the 20th learner message it offers "New chat" instead of sending, so a
21st message is a bug and gets `invalid_request`. When the whole chat is
too long for the model, the server drops the oldest turns; it never
rejects a request for its total length.

The numbers are starting values. T5 (evaluation) may tune them; a
change goes into this file, the fixtures and `TutorLimits` together.

## Response

`200` with these two keys. The app ignores any other key, so the server
can add one without breaking older apps:

```json
{ "reply": "Ameise ends in -e, and most nouns ending in -e are die.", "remainingToday": 12 }
```

- `reply`: the tutor's text, not blank and at most 2000 characters, so
  it can be sent back as an `assistant` message. The server never sends
  a longer one; the app treats one as `unexpected_response`.
- `remainingToday`: how many messages the learner can still send today,
  after this one: the smaller of what is left of the day's and the
  month's limit. A whole number; `12.0` counts as 12. `null` means no
  limit (accounts with the `jury` flag). The key is always present.

No streaming in version 1 (plan decision T-D5).

## Errors

Every error has a JSON body `{ "error": "<code>" }` plus the extra key
in the table, if any. It carries no text for the learner: the app shows
its own calm text in the interface language for each code. No error
carries `remainingToday`; the next reply corrects the count.

| Code | Status | Meaning | Counts a message | Extra key | What the app does |
|---|---|---|---|---|---|
| `tutor_off` | 503 | the kill switch `tutor_enabled` is off for this account | no | – | says the tutor is resting; try later |
| `no_account` | 401 | no session, or an expired one | no | – | offers sign-in |
| `not_allowed` | 403 | under 13, or no consent yet (13–15: a parent's; 16+: their own) | no | – | explains why; no retry |
| `no_access` | 403 | no Stufe Plus or admin grant | no | – | shows the locked tab |
| `invalid_request` | 400 | the request breaks a rule above | no | `field` | a bug: shows a neutral error and reports nothing else |
| `limit_reached` | 429 | the day's or the month's messages are used | no | `period`: `day` or `month` | says when messages come back |
| `flagged` | 422 | moderation flagged the new message | yes | – | ends the chat; "New chat" starts again |
| `model_refused` | 422 | the model declined to answer (stop reason `refusal`) | no | – | asks the learner to put it another way |
| `model_overloaded` | 503 | the provider is overloaded after one retry on the server | no | – | "try again in a minute" |

The server checks in the order of plan §4.1: kill switch, account and
consent, access, the request itself, the limit, moderation, the model.
The first check that fails decides the code. `flagged` counts because
moderation has already run on the message; a refusal or an overload
gives the message back.

If the status and the code do not match this table, the body is not
JSON, or a `200` body breaks the rules above, the app treats it as
`unexpected_response`. That code exists only in the app (for example a
proxy's HTML error page); the server never sends it.

## Changing this contract

`version` goes up for any change that an older app or server would
reject. A change updates, in one pull request: this file, the
fixtures, the Dart entities and their tests, and the Deno tests. A new
context field also needs a line in `TUTOR_PRIVACY.md` and Yavor's
approval, because it changes what reaches the AI provider.
