# Stufe Plus: the AI tutor and learners under 18

Designed 2026-12-07 with Claude Code, at Yavor's request, for the
finding in `docs/research/VISION_AUDIT.md`: many learners are minors,
and the tutor needs a profile and their usual mistakes, which go to an
outside AI provider. Goal: a design that is legal and safe without
expensive identity checks. It is a design, not legal advice; the
school-approved privacy text (WORKPLAN, pilot) is still needed.

## The facts it rests on (checked 2026-12-07)

- **GDPR Art. 8:** an online service offered to a child needs a
  parent's consent below the national age, and the service must make
  "reasonable efforts" to verify it, "taking into consideration
  available technology". Bulgaria sets the age at 14 (ЗЗЛД, amended
  2019); other EU countries use 13 to 16. Source: law-firm guides
  (White & Case, CMS); check the current Bulgarian text before launch.
- **Anthropic:** a minor is anyone under 18. A product that lets minors
  talk to the model must add its own safeguards (age checks, content
  filtering, monitoring and reporting, guidance for minors), use
  Anthropic's child-safety system prompt where offered, follow child
  privacy law and say so publicly, and tell users they are talking to an
  AI. Source: Claude Help Center, "Responsible Use of Anthropic's
  Models: Guidelines for Organizations Serving Minors".
- **Payments:** Google Play and the App Store take the payment, hold
  the card and apply their own family controls (Family Link, Ask to
  Buy). Stufe never sees a card number, so it cannot and does not use
  the card to guess an age.

## The rules

1. **One age rule for every country.** At sign-up the learner gives a
   birth year, not a date. Where the year does not decide (the birthday
   may not have come yet), Stufe takes the younger age: age = this year
   minus the birth year minus one. The server keeps only the age band:
   under 13, 13–15, 16–17, 18+. Sixteen is the highest Art. 8 age in the EU,
   so one rule covers every country.
2. **Under 13:** no account and no Stufe Plus. The free app works fully
   without an account (offline-first), so nobody loses the course.
3. **13 to 15:** an account and Stufe Plus need a parent's consent. The
   learner enters a parent's email; the parent gets a link that says in
   plain words what is stored and sent, and confirms. The server keeps
   the time of the consent and a random consent id, never the parent's
   email or a hash of it (a plain hash of an email can be reversed by
   guessing). The email is used once to send the link, and the link in
   it lets the parent withdraw consent later. This is
   the "reasonable effort" the law asks for, at no cost (Supabase sends
   the email).
4. **16 and over:** the learner consents themselves.
5. **Plus is bought only in the app stores.** No payments on the web at
   first, so Stufe runs no payment system of its own. Store developer
   and merchant accounts need an adult: a parent holds them
   (`needs-yavor`).

## What the tutor gets, and what it never gets

| Sent to the AI provider for a session | Never sent, never stored for the tutor |
|---|---|
| Track, goal, exam month, level estimate, minutes a day, reason (chosen from a fixed list), and the interface language | Stufe never adds the name, email, birth year, age band, location or school from the account |
| Up to 20 items the learner gets wrong most often, as course words with the kind of mistake | Free-text answers from onboarding |
| The current lesson's topic and up to five recent ones | Audio: Stufe never uploads audio. Speech is turned into text by the system recognizer (`speech_to_text`); Stufe asks for it on the device first and asks again without that if an attempt fails, so the phone's recognizer service (for example Google's) may process it, as BRIEF §7.2 says and the privacy page must state. Replies are read by the phone's or Stufe's voices |
| The conversation of this session, as text. Whatever the learner says in it is sent too, so the tutor's first screen tells learners not to share their full name, address or school, and the tutor steers off such details | The learner's database or review history |

- Requests carry a random session id, not the user id.
- The server (a Supabase Edge Function) holds the AI key and counts
  requests per day and month for the limits. It stores no conversation
  text, with one exception: a turn the learner reports (below).
  Conversations stay on the device and can be cleared.
- Deleting the account deletes the profile, the consent record, the
  counters and any reports.
- To verify before launch: whether and how Anthropic's commercial
  terms allow API data to be used for training, and how long it is
  kept. Both go into the privacy page from the current terms, not from
  this document.

## Safeguards for minors

- The tutor says it is an AI, on its first screen and in its first
  message.
- Its instructions limit it to practising German and explaining the
  course, and include Anthropic's child-safety prompt where offered.
- A cheap moderation check on the server reads each turn: a small
  Claude model from the same provider (Anthropic), so no second
  provider gets the text, and the check stores nothing. A flagged turn
  ends the session with a short, neutral message.
- Every reply has a "Report" button. A report stores the session text
  the learner chooses to send in a Supabase table that only Yavor can
  read. It is deleted after review, at the latest after 90 days, or
  earlier when the learner deletes the account.
- Daily and monthly limits, the same for every learner; no free trial.
- The privacy page states the age rule, what is sent and that the
  product follows GDPR (and COPPA's under-13 rule by not serving under
  13s).

## For НОИТ

- The jury test account is an adult account with Plus unlocked.
- Приложение 5 row "ИИ като част от функционалността": yes; card A
  names the model, the Edge Function module and how to test without
  personal keys.
- The pilot with classes (February 2027) uses school accounts only
  after the school approves the privacy text.
