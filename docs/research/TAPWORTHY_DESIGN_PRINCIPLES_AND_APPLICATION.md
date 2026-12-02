# *Tapworthy*: design principles and how they apply to Stufe

Source **S14** in the [research library](README.md).
Josh Clark, *Tapworthy: Designing Great iPhone Apps*, O'Reilly Media,
2010. Read in full on 2026-12-02, from the introduction to the end of
chapter 11, in page order, from a local PDF that is not in the repo.

Related documents:

- [`STUFE_TAPWORTHY_UI_AUDIT.md`](STUFE_TAPWORTHY_UI_AUDIT.md): the app checked against these principles.
- [`STUFE_TAPWORTHY_IMPLEMENTATION_REPORT.md`](STUFE_TAPWORTHY_IMPLEMENTATION_REPORT.md): what was changed, how it was verified, and what is still open.

## How to read this document

- **Page numbers.** The PDF is an e-book conversion with no printed page
  numbers. Every reference is a **PDF page** (`p. 97` means page 97 of
  the 512-page PDF). Printed pages are not available, so none are given.
- **Chapters.** The request listed chapter names that do not match the
  book. The book's real chapters are:
  1. Touch and Go (p. 9)
  2. Is It Tapworthy? (p. 24)
  3. Tiny Touchscreen (p. 92)
  4. Get Organized (p. 163)
  5. The Standard Controls (p. 225)
  6. Stand Out (p. 303)
  7. First Impressions (p. 357)
  8. Swipe! Pinch! Flick! (p. 403)
  9. Know the Landscape (p. 431)
  10. Polite Conversation (p. 448)
  11. Howdy, Neighbor (p. 472)

  Each chapter ends with interviews with the makers of real apps (for
  example Gowalla, PCalc, USA Today, Things, Twitterrific and Facebook).
  They are cited like the rest of the text.
- **Author vs us.** In each entry, *The book* gives the author's advice
  and his reasons, in our own words. *For Stufe* and everything after
  it are our conclusions. Nothing here is quoted at length. Figures are
  described, never copied.
- **2010 vs today.** The book was written for the iPhone 3GS: 320×480
  points, iOS 3, no Android. Each entry says whether the principle
  **still holds** or is **2010-specific**. Where it is 2010-specific,
  the entry gives the modern form. One rule applies throughout:
  - The book's 44 px means 44 points at 163 ppi, about 7 mm.
  - On Android that is **48 dp**: Material 3 and Android's accessibility
    guidance both set 48×48 dp as the minimum touch target.
  - Stufe already uses 48 dp (`StufeTokens.tapTarget`).
- **Priority.** High: it affects every session or risks a wrong grade.
  Medium: it affects a screen used often. Low: polish, or rare screens.
- **IDs.** TW-01 to TW-33. The ledger rows in
  [`RESEARCH_LEDGER.md`](RESEARCH_LEDGER.md#s14-tapworthy) and the code
  comments use these IDs.

## Summary: what this book adds to Stufe's research

The earlier sources (Refactoring UI, Tidwell, the Duolingo material)
cover how a screen looks and how it is organised. *Tapworthy* is about
the **hand**. It asks:

- where the thumb rests
- what a slip costs
- whether a control stays in the same place
- how a learner on a bus, with one hand and half an eye, gets through a
  three-minute sprint

That fits Stufe's session screen closely. The session is the one
screen used for most of a learner's time, a tap at a time.

---

## Chapter 1: Touch and Go

### TW-01. One hand, one eye, a few minutes

- **Source:** ch. 1, "One Hand, One Eye, One Big Blur" and "Get It Done
  Quick", p. 11–14; "Clumsy Fingers", p. 21.
- **The book:** People use phones with partial attention, often one
  hand, in short sprints between other things. Fingers are blunt and
  hide what they touch, so they miss and hit neighbours. The design
  answer is big targets, few of them, and ruthless editing.
- **Still holds.** Phones are larger now, which makes one-handed reach
  *harder*, not easier.
- **For Stufe:** A session is exactly this kind of sprint ("Just 5
  minutes", the reminder). Screens: the session, every exercise, Today.
- **Recommendation:** Treat the session as a one-handed, half-attention
  screen. Every recurring tap must be large, low on the screen and hard
  to confuse with its neighbour.
- **Priority:** High. **Verify:** Play a session one-handed on the
  emulator with the keyboard open, and look at where each tap lands.

### TW-02. Every tap has to pay off; optimise the one task

- **Source:** ch. 2, p. 24–25; "Throw Out the Babies", p. 81–85.
- **The book:** Every tap costs time and attention, so it should return
  something: information, a finished task, a small pleasure. Find the
  single most important recurring task and make it excellent before
  anything else.
- **Still holds.**
- **For Stufe:** The core task is "answer one item, then continue". It
  happens hundreds of times. Today's Start and the session loop matter
  far more than Settings or the Library.
- **Recommendation:** Spend the design effort on the answer → feedback
  → Continue loop first.
- **Priority:** High. **Verify:** Count taps per item: one to answer,
  one to continue. Typed answers add the keyboard.

---

## Chapter 2: Is It Tapworthy?

### TW-20. The first screen shows what to do now, with one big next step

- **Source:** ch. 2, Gowalla interview, p. 40–46; ch. 7, "First Screen",
  p. 388–392.
- **The book:**
  - The opening screen should show what is happening now, not
    statistics.
  - Give one big, obvious next step.
  - Keep the main button visible, and dim it rather than hide it when
    it cannot be used, so people still see where the goal is.
  - Numbers that can be tapped must look tappable.
  - Pass the "glance test": understandable at arm's length.
- **Still holds.**
- **For Stufe:** Today. It names the plan ("You've done 19 today. 13 to
  go.") and has one full-width primary button (Start, Continue, Begin).
- **Recommendation:** Keep this. Check that stats on Today (streak, XP)
  are not mistaken for buttons.
- **Priority:** Medium. **Verify:** Emulator screenshot of Today.

### TW-21. Fixed content gets dropped; unlock as the learner masters it

- **Source:** ch. 2, "Heartbeat", p. 72–80. The book names flash-card
  vocabulary apps as its example, p. 72.
- **The book:** Apps with fixed content are abandoned once it runs out.
  Unlock new content as earlier lessons are mastered, or open a little
  each day, to give the app a pulse.
- **Still holds.** It is a product principle, not a platform one.
- **For Stufe:** Stufe already does this. New items come in five at a
  time per topic, FSRS brings old ones back, and Learn marks the next
  step.
- **Recommendation:** No change.
- **Priority:** Low. **Verify:** Already covered by the session planner
  tests.

### TW-22. Plan for the quick task and the leisurely browse

- **Source:** ch. 2, "Mobile Mindsets", p. 52–54 (microtasking) and
  p. 63–66 ("I'm bored": browsing one's own history).
- **The book:**
  - Most use is short and repeated, so build features around it.
  - People also browse when bored, and apps that record personal
    history become something to explore.
  - Fig. 2-10 shows a to-do app whose "+" sits in the same bottom-left
    place on every screen.
- **Still holds.**
- **For Stufe:** Today and the session are the quick task. Progress and
  the Library are the browse. Each word in Progress can be tapped
  through to its page.
- **Recommendation:** Keep the browse screens one tap from detail.
- **Priority:** Low. **Verify:** Code: Progress rows push `Routes.word`.

---

## Chapter 3: Tiny Touchscreen

### TW-03. Content at the top, controls at the bottom

- **Source:** ch. 3, "Pointed Design" (five guidelines), p. 122; "Take
  It From the Top", p. 123–127.
- **The book:**
  - The hand covers the lower part of the screen, so information goes
    at the top and controls at the bottom.
  - The keyboard slides in from the bottom, with results above it.
  - Even when the content itself can be tapped, the most frequent
    targets still belong at the bottom. His examples are a check-in
    button and a run tracker's Stop and Pause, both under the stats.
- **Still holds.**
- **For Stufe:** In every exercise, the prompt goes at the top and the
  answer controls go at the bottom. Before this pass, several
  multiple-choice exercises had their options right under the prompt,
  in the middle of a tall phone.
- **Recommendation:**
  - Anchor answer options to the bottom of the exercise area when there
    is room.
  - Let them scroll with the prompt when there is not.
- **Priority:** High. **Verify:** A widget test checks that options sit
  at the bottom of a 900-dp screen. Emulator screenshot.

### TW-04. The Rule of Thumb: frequent at the bottom, rare and risky out of reach

- **Source:** ch. 3, "Rule of Thumb", p. 96–99, figs. 3-3 and 3-4.
  Twitterrific interview, p. 347.
- **The book:**
  - For a right-handed person holding the phone in that hand, only
    about a third of the screen is effortless: the bottom and the side
    opposite the thumb.
  - The top corner on the thumb's side is hardest.
  - Put frequent actions in the easy zone.
  - Put rarely used and data-changing ones (Edit, Delete) at the top,
    where they are not hit by accident.
  - One app orders its action buttons by frequency, with Delete at the
    far end.
- **Still holds.** The zones are bigger on today's tall phones, so the
  top is even harder to reach.
- **For Stufe:**
  - The session's close ✕ is top-left, out of the way. That is right
    for a rare action.
  - Check and Continue should be low.
  - "Don't know" grades the item wrong. Before this pass it sat directly
    under Check, so a slip cost a wrong grade.
  - The word page's Edit and Delete are top-right. That is right.
- **Recommendation:**
  - Move "Don't know" away from Check.
  - Make Continue easy for either thumb.
- **Priority:** High. **Verify:** A widget test checks the gap between
  "Don't know" and Check is more than one tap target. Emulator
  screenshot.

### TW-06. Full-width controls are fair to both hands

- **Source:** ch. 3, on left-handed users, p. 100–103.
- **The book:**
  - About one person in ten is left-handed.
  - A mirror-image setting costs reading order, a preference and code.
    It is only worth it for very tap-heavy screens.
  - The middle way is full-width buttons, which both thumbs reach
    equally.
- **Still holds.**
- **For Stufe:**
  - Before this pass, Continue sat in the bottom-right of the feedback
    panel: easy for the right thumb, a stretch for the left.
  - Today's Start, the exercise's Check and the summary's "Back to
    Today" are already full width.
- **Recommendation:** Make Continue full width. Keep "Rule" and "I knew
  it" as smaller links above it.
- **Priority:** High. **Verify:** Emulator screenshot of the feedback
  panel.

### TW-07. Size and spacing: 44 points then, 48 dp now

- **Source:** ch. 3, size and importance, p. 104; "The Magic Number Is
  44", p. 105–107; "Don't Crowd Me", p. 108–110.
- **The book:**
  - A fingertip is about 44 points, about 7 mm. A tap area can be larger
    than what is drawn.
  - When space is tight, 44×30 is the practical minimum, as on keyboard
    keys.
  - Bigger targets signal importance.
  - Spacing matters as much as size.
  - At most five items in a bar.
- **2010-specific number, principle holds.** Use 48 dp on Android.
- **For Stufe:**
  - Every button inherits a 48-dp minimum from `app_theme.dart`.
  - The umlaut keys are 48 dp tall.
  - The four FSRS grade buttons (Again, Hard, Good, Easy) were only
    6 dp apart, and a slip there schedules the card wrongly.
- **Recommendation:** Widen the gap between grade buttons to 8 dp. Keep
  48 dp everywhere.
- **Priority:** Medium. **Verify:** Code review of minimum sizes; the
  existing 360-dp overflow tests.

### TW-08. The strip above the tab bar is where slips happen

- **Source:** ch. 3, p. 108–110 (fig. 3-11); USA Today interview,
  p. 151–162.
- **The book:** Small buttons right above the tab bar get missed, and a
  miss there switches tabs and throws away the user's place.
- **Still holds.** Android's gesture bar adds a second risky edge.
- **For Stufe:**
  - The session hides the bottom navigation, which is right for a
    focused task.
  - The Library's "My card" button floats above the navigation bar, on
    the right. It is large (extended button) and has a margin.
- **Recommendation:** No change. Keep sessions free of the navigation
  bar.
- **Priority:** Low. **Verify:** Route check: the session is outside the
  shell.

### TW-05. Primary controls never scroll away, and stay in the same place

- **Source:**
  - ch. 3, "Be a Scroll Skeptic", p. 130–137: fixed screens keep content
    in the same place visit after visit.
  - p. 138–140: when a screen scrolls, the primary controls stay
    anchored.
  - Twitterrific interview, p. 347: buttons that appear and disappear
    lose their position, so use a fixed set and disable the ones that
    don't apply.
- **Still holds.**
- **For Stufe:**
  - Check stays in the bottom bar and is disabled, not hidden, until
    there is an answer. That is right.
  - Multiple-choice options used to follow the prompt, so their position
    changed with every prompt's height. Muscle memory could not form.
- **Recommendation:** Anchor options to the bottom (same change as
  TW-03).
- **Priority:** High. **Verify:** As TW-03.

### TW-09. The glance test: clarity over density

- **Source:** ch. 3, p. 130–137.
- **The book:**
  - A screen should be readable at arm's length, with big text and
    generous space.
  - A tap is a question in a conversation, so extra taps are fine when
    each one gives an answer.
  - Tap quality beats tap count.
- **Still holds.**
- **For Stufe:** The feedback panel shows the verdict, the answer, the
  rule line and an example. It is capped at 62% of the screen and
  scrolls inside. The guide sheet uses pages instead of one long scroll.
- **Recommendation:** Keep the feedback short. Leave "more" (the full
  rule) behind the "Rule" link.
- **Priority:** Medium. **Verify:** Screenshots.

### TW-10. Edit, edit, edit

- **Source:** ch. 3, p. 141–143.
- **The book:**
  - Include a control only if most people use it most of the time.
  - Every element costs attention.
  - Move second-tier options to another view.
- **Still holds.**
- **For Stufe:** Settings has around twenty options on one page. The
  session top bar has four things: close, progress, items left, XP.
- **Recommendation:** Audit Settings for options nobody changes (see the
  audit). No change to the session bar.
- **Priority:** Low. **Verify:** Audit item ST-1.

### TW-11. Hidden doors need a visible latch; every gesture needs a visible backup

- **Source:** ch. 1, p. 17–19; ch. 3, "Secret Panels and Hidden Doors",
  p. 144–149; ch. 8, "Shortcuts and Backup Plans", p. 410–412.
- **The book:**
  - Gestures are invisible, so use them as shortcuts, with a visible
    control for the same action.
  - Hide only what you must, and show the latch.
- **Still holds.**
- **For Stufe:**
  - Swiping away the leech sheet has buttons as well.
  - The guide pager can be swiped and also has ‹ › buttons.
  - Sequence ordering can be dragged and also has ↑ ↓ buttons.
- **Recommendation:** No change. Keep this rule for new gestures.
- **Priority:** Low. **Verify:** Code review.

### TW-33. Test the feel on a real device early

- **Source:** ch. 3, PCalc interview, p. 111–121; ch. 4, p. 209–210.
- **The book:** A simulator misleads about size and reach. Put a rough
  prototype in the hand early.
- **Still holds.**
- **For Stufe:**
  - The changes in this pass were checked on the Android emulator
    (Pixel 9 size).
  - The real phone (the Xiaomi) is Yavor's to install on.
- **Recommendation:** Try the new session layout on the Xiaomi before
  release.
- **Priority:** Medium. **Verify:** Open: needs Yavor.

---

## Chapter 4: Get Organized

### TW-16. Tab bar: few labelled tabs, state kept per tab, Settings elsewhere

- **Source:** ch. 4, "Tab Bar", p. 181–186; "Combine", p. 193–196.
  ch. 5, "Settings", p. 296–300.
- **The book:**
  - Tabs are modes, each like a small app, and are labelled.
  - At most five tabs, and no "More" tab.
  - When the user comes back to a tab, it should be as they left it.
  - Settings belong inside the app, behind a gear, not as a tab.
  - Fewer preferences are better.
- **Still holds.** On Android the tab bar is the navigation bar.
- **For Stufe:**
  - Four labelled tabs (Today, Learn, Library, Progress), each kept
    alive.
  - Settings sit behind the gear on Today.
- **Recommendation:** No change.
- **Priority:** Low. **Verify:** Code: `ShellPage`, `FadingBranches`.

### TW-18. Modals are dead ends with a clear way out

- **Source:** ch. 4, "Modal Views", p. 197–200.
- **The book:** A modal is a temporary task that slides up and always
  has Done or Cancel.
- **Still holds.**
- **For Stufe:**
  - The guide sheet has Done on its last card and can be dragged down.
  - The leech sheet has its buttons.
  - The session has ✕ and the system back.
- **Recommendation:** No change.
- **Priority:** Low.

### TW-34 (not used). One room, one door

- **Source:** ch. 4, p. 201–204.
- **The book:** Each screen should be reached by one predictable path.
- Stufe's word page is reached from the Library, Topic, Progress and the
  session summary. These are all "look up this word" from different
  lists, which the book allows (lists drilling into detail, p. 187–192).
- **Not adopted as a change.**

### TW-29. Icons only where they carry meaning; actions in words

- **Source:** ch. 4, Things interview, p. 219–220; ch. 5, p. 243–248;
  ch. 6, p. 324–327.
- **The book:**
  - Standard icons are chosen for what they mean, not how they look.
  - Overused icons get ignored.
  - Action buttons in words are unambiguous.
  - A tab's label carries the meaning; its icon adds context.
- **Still holds.**
- **For Stufe:** Action buttons are words (Check, Continue, Start). Icon
  buttons have tooltips (Settings, Play, Hint, Finish).
- **Recommendation:** No change.
- **Priority:** Low.

---

## Chapter 5: The Standard Controls

### TW-17. The back slot is for going back; risky actions go top-right

- **Source:** ch. 5, "Navigation Bar", p. 232–238.
- **The book:**
  - The title says where you are.
  - The top-left slot is only for going back (never Edit or Logout).
  - The right side is for rare or destructive actions.
  - Keep hierarchies shallow.
- **Still holds.** Android adds a system back gesture, which must behave
  the same way.
- **For Stufe:**
  - Every pushed page has the standard back arrow.
  - The session's top-left ✕ ends the session. It acts as "back", and
    the system back does the same through `PopScope`.
  - Answers are saved as they are given, so leaving loses nothing.
- **Recommendation:** No change.
- **Priority:** Low.

### TW-15. Choosing beats typing; typing fields fit their content

- **Source:** ch. 5, autocorrect, p. 272; return-key labels,
  p. 275–278; choosing over typing, p. 279–283.
- **The book:**
  - Turn off autocorrect for words that are not in the dictionary.
  - Label the return key with what it does.
  - Picking from a list is faster and causes fewer errors than typing.
- **Still holds.** Stufe's typed recall is a *learning* choice: producing
  a word is stronger practice than recognising it. It is not a UI
  convenience, so typing stays where the exercise asks for production.
- **For Stufe:**
  - The answer field turns off autocorrect and suggestions, so the
    keyboard cannot "fix" German into English.
  - The return key is "done" and submits.
  - Umlauts are one tap away.
- **Recommendation:** No change.
- **Priority:** Low. **Verify:** Code: `TypedAnswerBar`.

### TW-12. Defensive design: make slips hard; undo beats confirmation

- **Source:**
  - ch. 5, deleting from lists, p. 264–266
  - ch. 5, action sheets, p. 283–287: Cancel at the bottom; destructive
    actions red and far from the thumb; confirmations soon become muscle
    memory
  - ch. 8, "Awkwardness for Self-Defence", p. 422–424: undo is better
    than asking first
- **Still holds.**
- **For Stufe:**
  - "Don't know" is a one-tap action that cannot be undone and grades
    the item wrong. It needs distance from Check (TW-04).
  - "I knew it" already acts as an undo for a wrong verdict.
  - Delete card, Import backup and Discard card used a filled button in
    the normal accent for the destructive choice. It looked like the
    safe default.
- **Recommendation:**
  - Move "Don't know" away from Check.
  - Colour the destructive dialog buttons with the error colour, as the
    Reset dialog already does.
- **Priority:** High for "Don't know", Medium for the dialogs.
- **Verify:** Widget test and code review.

### TW-13. Every touch gets visible feedback; buttons have states

- **Source:** ch. 5, p. 288–290; ch. 8, "Phone Physics", p. 425–429.
- **The book:**
  - Every touch should answer at once.
  - Buttons need normal, pressed, disabled and selected states.
  - Use outsized feedback where the finger hides the target, like the
    keyboard's key pop-up.
- **Still holds.**
- **For Stufe:**
  - `ChoiceButton` sinks when pressed and shows its state by colour and
    icon.
  - Wrong answers shake and right ones settle.
  - Material ink ripples run on every button.
- **Recommendation:** No change.
- **Priority:** Low.

### TW-19. At most one row of controls top and bottom

- **Source:** ch. 5, p. 301–302; Facebook interview, p. 394–402.
- **The book:**
  - Never stack two bars.
  - At most one row of controls at the top and one at the bottom.
  - Notices that don't block slide up from the bottom and go away.
- **Still holds.**
- **For Stufe:**
  - The session has one top row and one bottom area.
  - Notices are snack bars, which follow the bottom-notice advice.
  - The typed exercise's bottom area is taller (field, umlaut row,
    Check), but it is one unit for one task.
- **Recommendation:** No change.
- **Priority:** Low.

---

## Chapter 6: Stand Out

### TW-28. Personality on purpose; contrast; don't alter standard affordances

- **Source:** ch. 6, p. 303–313.
- **The book:**
  - Choose a personality deliberately.
  - Decoration must not upstage content.
  - A custom version of a standard control can lose its meaning.
  - Avoid low-contrast grey text.
  - Be frugal with fonts.
- **Still holds.**
- **For Stufe:**
  - The ink-on-paper identity is deliberate (DECISIONS, part 1).
  - Muted text was measured on 2026-12-02:
    - light theme: `inkMuted` #5F5A52 is 6.3:1 on the page and 6.7:1 on
      cards
    - dark theme: #B3AC9F is 8.0:1 on the page and 7.2:1 on cards

    Both pass WCAG AA (4.5:1).
- **Recommendation:** No change.
- **Priority:** Low.

### TW-35 (merged into TW-13). Animation that explains, quickly

- **Source:** ch. 6, p. 328–336; ch. 8, p. 425–429.
- **The book:** Animation should explain a change of state, be quick and
  never slow the task.
- **For Stufe:** Motion runs 150–250 ms and turns off under reduced
  motion (`motion.dart`). No change.

---

## Chapter 7: First Impressions

### TW-24. Launch looks like the app; come back to where you were

- **Source:** ch. 7, launch image, p. 371–375; "Illusion of Suspended
  Animation", p. 376–379.
- **The book:**
  - The launch image should look like the empty first screen, not a
    logo splash.
  - On relaunch, restore exactly where the user was.
- **Partly 2010-specific.** Android 12+ dictates the splash: an icon on
  the background colour.
- **For Stufe:**
  - The splash is the app icon on paper colour.
  - Today offers "Continue" for an unfinished session, with the count
    done.
- **Recommendation:** No change.
- **Priority:** Low.

### TW-23. A welcome mat, not a manual

- **Source:** ch. 7, "Welcome Mat", p. 380–382; "Instructions Can't Make
  You Super", p. 383–387.
- **The book:**
  - The basics must be obvious without help.
  - People don't read instructions.
  - An empty first screen can carry one-time hints.
  - Sign-in should have its own purposeful screen.
- **Still holds.**
- **For Stufe:**
  - First run shows a hero ("Begin") and one short explainer. There is
    no tutorial.
  - Accounts (phase C2) are not built yet; when they are, sign-in should
    be its own screen.
- **Recommendation:** No change now. Note for C2.
- **Priority:** Low.

---

## Chapter 8: Swipe! Pinch! Flick!

### TW-31. Pave the cowpaths; borrow standard gestures, don't hijack them

- **Source:** ch. 8, p. 407–417.
- **The book:**
  - Watch for gestures people try that fail, and for repeated tap
    sequences; then add the shortcut.
  - Reuse the platform's gestures with their usual meaning.
- **Still holds.**
- **For Stufe:** No usage data exists yet. Analytics are out of scope
  (offline-first, no tracking).
- **Recommendation:** None now.

### TW-14. Sound is restrained, never the only cue, and can be turned off

- **Source:** ch. 3, PCalc interview, p. 111–121 (flash and vibrate
  rather than beep); ch. 8, p. 425–429.
- **The book:**
  - Sound should be quiet, symmetric (the same weight for right and
    wrong), never the only signal, and possible to turn off.
  - In public, a flash and a vibration are kinder than a beep.
- **Still holds.**
- **For Stufe:**
  - Each verdict is colour, icon and words.
  - The vibration follows the phone's touch-feedback setting.
  - Answer sounds are soft and have their own switch (DECISIONS,
    2026-12-02, "Motion, vibration and sound").
- **Recommendation:** No change.
- **Priority:** Low.

---

## Chapter 9: Know the Landscape

### TW-30. Do one orientation well; offer text size

- **Source:** ch. 9, p. 431–446.
- **The book:**
  - Do one orientation well before adding the other.
  - Features only in landscape are invisible.
  - People rotate to get bigger text, so offer text size instead.
  - Don't lose the reader's place on rotation.
- **Mostly 2010-specific.** Android has system font scaling, and
  foldables and tablets need wide layouts.
- **For Stufe:**
  - Stufe follows the system text size, and tests run at 1.6× on a
    360-dp phone.
  - Wide screens get a navigation rail and two panes.
  - Session content is capped at 560 dp wide.
- **Recommendation:** No change.
- **Priority:** Low.

---

## Chapter 10: Polite Conversation

### TW-25. Alerts only when needed; calm words; the safe choice is the default

- **Source:** ch. 10, p. 449–455.
- **The book:**
  - Use a blocking alert only when the app cannot go on, needs help, or
    is about to do something with unexpected consequences.
  - Never use one for welcomes or brief network trouble.
  - Words should be short and calm: a question as the title and answers
    as the buttons.
  - The default should be the safe choice.
- **Still holds.**
- **For Stufe:**
  - Dialogs appear only for deleting a card, importing a backup,
    resetting, and discarding an edit.
  - Titles are questions ("Delete Haus?", "Import backup?").
  - The destructive button was visually the strongest and looked like
    the default. Now it is red. See TW-12.
- **Recommendation:** As TW-12.
- **Priority:** Medium.

### TW-26. Spinners, stale content and no alerts for success

- **Source:** ch. 10, p. 462–470.
- **The book:**
  - Show a spinner after about a second, with a label.
  - Show older content rather than a blank screen.
  - Success needs no alert: the spinner going away is enough.
  - Progress bars make waits feel shorter.
- **Still holds.**
- **For Stufe:**
  - Today shows a skeleton while loading and a calm message with Retry
    on failure.
  - Other pages show a bare spinner, but they load from the local
    database in well under a second.
  - The session's progress bar shows the remaining items.
- **Recommendation:** No change.
- **Priority:** Low.

### TW-27. Notifications under the user's control; honest badges

- **Source:** ch. 10, p. 456–461.
- **The book:** Let people choose what is sent and when. Badges must
  never miscount.
- **Still holds.**
- **For Stufe:** Reminders are opt-in, offered once, set to a time the
  learner chooses, and never include XP (BRIEF R10). There are no
  badges.
- **Recommendation:** No change.

---

## Chapter 11: Howdy, Neighbor

### TW-32. Link out only at the end of a task, and say so

- **Source:** ch. 11, p. 472–489.
- **The book:** Hand off to other apps only at the end of a task, and
  warn before leaving the app.
- **Still holds.**
- **For Stufe:** The one hand-off is "Open speech settings" in the voice
  banner on Today. The button names its destination.
- **Recommendation:** No change.

---

## Where the book does not fit Stufe

- **Next/previous arrows (USA Today interview, p. 151–162).** The book
  drops them unless people go through content in order. Stufe's session
  *is* consumed in order, so a single "Continue" is right. The guide's
  ‹ › arrows are right for the same reason.
- **Mirror layouts for left-handed users (p. 100–103).** Not adopted.
  Full-width controls (TW-06) cover both hands without a setting.
- **Shake gestures (p. 418–420).** Stufe uses none.
- **iPhone-only controls** (picker wheels, the "i" info button,
  iOS-style action sheets). Stufe uses their Material counterparts:
  segmented buttons, the gear and bottom sheets.
