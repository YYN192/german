# Stufe UI audit against *Tapworthy*

Audit of 2026-12-02 on branch `ui/overhaul` (base commit `f414ac3` plus
uncommitted work in progress). The principles (TW-xx) and their sources
are in
[`TAPWORTHY_DESIGN_PRINCIPLES_AND_APPLICATION.md`](TAPWORTHY_DESIGN_PRINCIPLES_AND_APPLICATION.md).
What was fixed is in
[`STUFE_TAPWORTHY_IMPLEMENTATION_REPORT.md`](STUFE_TAPWORTHY_IMPLEMENTATION_REPORT.md).

This audit adds to, and does not repeat,
[`IMPLEMENTATION_AUDIT.md`](IMPLEMENTATION_AUDIT.md). That audit covered
hierarchy, colour, spacing and consistency. This one is about the hand:
reach, slips, position and feedback.

## Method

- **Code.** Every screen's widget code was read:
  - the session and all exercise views in
    `lib/features/practice/presentation/`
  - Today, Learn, Topic and the guide sheet
  - the Library, the word page and "My card"
  - Progress, Settings, Backup
  - the shell and the router
  - the theme
- **Emulator.** The emulator (Pixel 9 size, 1080×2424, debug build) was
  used to look at Today, a typed exercise with the keyboard open, the
  feedback panel and a multiple-choice exercise. Tap target bounds were
  read from the accessibility tree (`uiautomator dump`).
- **Contrast.** Muted text contrast was computed from the token colours
  with the WCAG formula.
- **Not checked on a real phone.** Only Yavor installs on the Xiaomi.

**Thumb model** (TW-04, figs. 3-3 and 3-4 of the book): on a 6-inch
phone held in one hand, the easy zone is the bottom third and the side
away from the thumb. The top corners are hard. When the keyboard is
open, the easy zone is the strip just above the keyboard.

**Severity:**
- High: every session, or a slip changes a grade or loses data.
- Medium: a frequent screen.
- Low: polish.

## Findings

Status key:
- **Fixed**: changed in this pass, see the report.
- **Kept**: checked; the current design already follows the principle.
- **Open**: not changed; the reason is given.

### Learning: the session and the exercises

**SE-1. "Don't know" sat directly under Check. High. Fixed.**
- **Where:** `TypedAnswerBar` in `exercises/common.dart`. Used by about
  15 typed exercise types (production, cloze, dictation, spelling,
  letter names, conjugation, translation and others).
- **Before:**
  - From top to bottom: field, umlaut row, Check, then "Don't know".
  - "Don't know" was a 48-dp text button touching Check, in the easiest
    zone, just above the keyboard.
- **Principles:** TW-04 (rare, consequential actions away from the
  frequent one) and TW-12 (make slips hard).
- **Why it matters:**
  - "Don't know" grades the item Wrong and cannot be undone.
  - A thumb that lands a few millimetres low after typing turns a
    correct recall into a lapse. That changes the FSRS schedule, which
    is the one thing Stufe must get right.
- **Fix:**
  - Move "Don't know" above the field, right-aligned.
  - It stays visible on every typed exercise. It is still one tap away,
    and it is now separated from Check by the field and the umlaut row.
- **Benefit:** The two buttons are now more than 48 dp apart (tested).
  Check and the keyboard's done key are the only submit actions in the
  bottom strip.

**SE-2. Multiple-choice options followed the prompt, mid-screen. High. Fixed for six views.**
- **Where:**
  - MeaningChoice (E02, E08 audio)
  - Plural pick (E05)
  - NumberCheck (E05b)
  - LetterName pick (E09)
  - SoundRule (E10)
  - WhoCouldItBe, context variant (E21)
- **Before:**
  - Options sat inside the scrolling prompt column, directly under the
    prompt.
  - On the emulator, the letter-name options were at y = 646–1309 of
    2424 px, in the middle of the screen, with empty space below.
  - Their position changed with each prompt's height.
- **Principles:** TW-03 (controls at the bottom) and TW-05 (controls in
  the same place every time).
- **Why it matters:**
  - Every choice item needed a reach into the middle of the screen.
  - Muscle memory could not form, because "option 1" moved from item to
    item.
- **Fix:** `ExerciseLayout` got a `choices` slot.
  - Options sit at the bottom of the exercise area when the screen has
    room.
  - They scroll with the prompt when it does not: small phones, large
    text.
  - After the fix, the same exercise's options were at the bottom of
    the screen (emulator screenshot; widget test).
- **Benefit:**
  - The options are in the thumb zone and in the same place on every
    item.
  - Nothing can be pushed off-screen, because the area still scrolls.

**SE-3. Continue sat bottom-right. High. Fixed.**
- **Where:** `FeedbackPanel._Actions`.
- **Before:** One row: "Rule" and "I knew it" on the left, then a
  normal-width Continue button on the right.
- **Principles:**
  - TW-06: full width is fair to both hands.
  - TW-04 and TW-07: the most frequent tap gets the biggest target.
- **Why it matters:**
  - Continue is the most frequent tap in the app: once per item.
  - Bottom-right is easy for a right thumb, but a stretch for the left.
  - It also sat next to "I knew it", which changes the grade.
- **Fix:** A full-width Continue on its own row, with the two links
  above it. The verdict colour and autofocus stay.
- **Benefit:** Either thumb reaches it without looking, and the
  grade-changing link is no longer beside it.

**SE-4. FSRS grade buttons 6 dp apart. Medium. Fixed.**
- **Where:** `_RatingButtons` (flashcards: Again, Hard, Good, Easy).
- **Before:** 3 dp of padding on each side, so 6 dp between buttons.
- **Principle:** TW-07 (Don't Crowd Me: spacing matters as much as
  size).
- **Why it matters:** A slip from Good to Hard or Again reschedules the
  card wrongly.
- **Fix:** 4 dp on each side, so 8 dp between buttons.
- **Benefit:** A wider gap between neighbours. The buttons keep their
  48-dp height and about 76 dp of width on a 360-dp phone.
- **Not changed:** The 12-pt interval preview. Its contrast passes AA
  (see GL-1), and making it larger would wrap "10 min" on small phones.

**SE-5. Article buttons (der/die/das), vowel length, minimal pairs,
register, Perfekt choice. Kept.**
- These already use the bottom bar, in a full-width row of large
  buttons (88 dp tall for articles).

**SE-6. Check is disabled until there is an answer. Kept.**
- TW-05: a fixed position with a disabled state, not a hidden button.

**SE-7. The keyboard. Kept.**
- With the keyboard open, the field, umlaut row and Check sit just
  above it (emulator screenshot).
- Autocorrect and suggestions are off (TW-15).
- The done key submits.
- The umlaut keys are 48 dp tall with 4 dp gaps. That is tight, but the
  row mirrors the keyboard's own spacing (TW-07 allows keyboard-like
  rows).

**SE-8. The session's close ✕. Kept.**
- It sits top-left, the rare and hard-to-reach corner (TW-04). It acts
  as "back" (TW-17).
- It ends the session without a dialog. That is acceptable because
  every answer is already saved, so it loses nothing (TW-12).

**SE-9. The session hides the navigation bar. Kept.**
- `/session` is a root route outside the shell, so the tab bar cannot be
  hit by a slip (TW-08).

**SE-10. Sentence builder tiles. Open, Low.**
- `SentenceBuilderView` puts the word tiles inside the prompt.
- Moving them to the bottom would separate them from the line they
  build, so the learner's eye would travel twice as far.
- The book's own exception applies: when the content is the control,
  keep it with the content (p. 123–127).
- Left as is.

**SE-11. Other choice views not moved. Open, Low.**
- VerbGroupSort (E15) and Accusative (E22) choice rows.
- VerbGroupSort turns into a typed exercise after the first pick, so
  pinning its groups to the bottom would push the field up.
- These are rare. Revisit after real use.

**SE-12. Intro card's Continue and the summary's "Back to Today". Kept.**
- Both are full-width primary buttons. The intro card's sits in the
  bottom bar.
- The summary's comes at the end of a scrolling page, but the summary
  is short and the button is its natural end (TW-09).

**SE-13. The letter-name hint sits under the options. Open, Low.**
- After SE-2, the line "Play each option, then tap the right one."
  moved below the options.
- It reads after the options, but it is a reminder, not the
  instruction; the instruction stays at the top.
- If testing shows it is missed, move it into the prompt.

**SE-14. "+2 XP" shows on a "Don't know". Open, needs Yavor.**
- Seen on the emulator: the verdict "Not quite" showed "+2 XP".
- BRIEF R10 as amended gives XP for first attempts, so this may be
  intended. It is not a layout question.
- Recorded here for Yavor to confirm.

### Thumb-first walk through one item

| Step | Where the eye and thumb are | Assessment |
|---|---|---|
| Present | Prompt at the top (instruction, word, speaker) | Content at the top (TW-03). The speaker button is a 48-dp+ tap target |
| Understand | Prompt; the speaker for audio items | One focal point per screen |
| Interact | Choices at the bottom (after SE-2); typing above the keyboard | Bottom third, or just above the keyboard |
| Submit | Tapping a choice submits it; Check, or the done key, for typing | Check is full width and disabled until there is text |
| Feedback | The panel slides up from the bottom; the verdict is colour, icon and words; a vibration; an optional sound | TW-13, TW-14 |
| Mistake | The correct answer in the panel; "Rule" for the explanation; "I knew it" as undo | The undo is above Continue, not beside it (after SE-3) |
| Continue | Full-width Continue at the bottom | Easiest tap in the app (after SE-3) |

### Today (home)

**TD-1. One full-width primary button and a quiet secondary. Kept.**
- Start or Continue is 56 dp tall and full width, under the plan.
- "Just 5 minutes" is a text button below it (TW-20).

**TD-2. Start sits mid-screen. Open, Low.**
- At y ≈ 1224–1371 of 2424 px on the emulator: inside the reach zone,
  not at its centre.
- Pinning it to the bottom would separate it from the plan it starts.
- Today is a page that is read, not a sprint.

**TD-3. Streak and XP chips look informational, not tappable. Kept.**
- They have no tap action, and none is implied (TW-20).

**TD-4. Settings sit behind the gear, top-right. Kept.**
- TW-16 and TW-17: a rare action, at the far corner.

**TD-5. Loading and failure states. Kept.**
- A skeleton while loading.
- On failure, a calm message and Retry (TW-26).

### Learn and Topic

**LE-1. Topic actions. Kept.**
- One filled primary and one outlined secondary. The guide leads until
  it has been opened.
- They sit near the top of a long list of items. Moving them to the
  bottom would put them behind a list of up to 30 rows.
- The book's scroll rule says primary controls must not scroll away
  (TW-05). Here they are the first thing seen. The list below holds
  words to look up, not more actions.

**LE-2. The guide sheet. Kept.**
- The pager can be swiped and also has ‹ › buttons (TW-11).
- Done on the last card. The sheet can be dragged down (TW-18).

**LE-3. "No items yet." and "Unknown topic". Kept.**
- Plain, calm text. Rare states.

### Library, word page, my card

**LI-1. The delete confirmation's red button. Fixed, Medium.**
- **Before:** "Delete" in the word page's dialog was a filled button in
  the normal accent, so it looked like the safe default.
- **Principles:** TW-12 and TW-25.
- **Fix:** The error colour, as the Reset dialog already uses.
- The same change was made to "Replace progress" (backup import) and
  "Discard" (my card).

**LI-2. Edit and Delete in the word page's app bar, top-right, Delete
last. Kept.**
- TW-04: rare and destructive actions at the far corner, Delete at the
  end.

**LI-3. The "My card" floating button. Kept.**
- Extended, labelled, bottom-right above the navigation bar, with a
  margin (TW-08).

### Progress

**PR-1. Rows tap through to the word or the topic. Kept.**
- TW-22: browsing personal history. Whole rows are the tap target
  (TW-12, lists).

### Settings and Backup

**ST-1. Many options on one page. Open, Low.**
- About twenty options in titled groups: session length, typing
  strictness, speech, voices, reminders, appearance, backup, about.
- TW-10 and TW-16 suggest fewer.
- Each option exists because of an earlier decision in `DECISIONS.md`.
  Removing any of them is Yavor's call. No change.

**ST-2. Reset needs two dialogs, and the second one is red. Kept.**
- Destructive and rare. The book accepts deliberate friction here
  (TW-12).

### Navigation

**NV-1. Four labelled tabs; state kept per tab. Kept.**
- Settings are not a tab (TW-16).
- Wide screens get a rail.

**NV-2. Back. Kept.**
- The standard back arrow on pushed pages.
- The system back gesture ends a session the same way ✕ does (TW-17).

### Onboarding and accounts

**ON-1. No tutorial; a first-run hero and one explainer line. Kept.**
- TW-23.

**ON-2. Accounts are not built (phase C2). Open, note for C2.**
- When sign-in arrives, it gets its own screen, never an alert (TW-23).

### General

**GL-1. Contrast of muted text. Kept, measured.**
- `inkMuted` was measured against the page and card colours. Light
  theme: 6.3:1 and 6.7:1. Dark theme: 8.0:1 and 7.2:1. All pass WCAG AA
  (TW-28).

**GL-2. Minimum touch target. Kept.**
- 48 dp through the button themes (`app_theme.dart`).
- The two places using `VisualDensity.compact` were checked. Both are
  display-only chips, and neither can be tapped:
  - the "New word" label in the gender-rule exercise
  - the plural pattern on the word page

**GL-3. Text size. Kept.**
- Exercise layouts are tested at 1.6× text on a 360-dp phone (TW-30).
  The new `choices` slot scrolls instead of overflowing.
