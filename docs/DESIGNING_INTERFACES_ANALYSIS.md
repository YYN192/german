# *Designing Interfaces* applied to Stufe (2026-12-01)

Yavor asked for Jenifer Tidwell's *Designing Interfaces: Patterns for
Effective Interaction Design* (O'Reilly, 2005) to be read in full and
its principles applied to Stufe. The whole book was read in order: the
preface, the nine chapters with their 94 patterns, and the reference
list. Everything below is in our own words; pattern names are the
book's.

**Status key.** *In Stufe*: already true before this change, with where.
*Applied*: changed on 2026-12-01 (commit `f39303a`). *Not applicable*:
with the reason.

## The book in one paragraph per chapter

- **Preface.** "Intuitive" mostly means familiar. Patterns are reusable
  shapes for solving design tensions, not a checklist; research, testing
  and iteration still decide.
- **1. What users do.** Software is a means to an end, so first find the
  real goal by asking "why" repeatedly, and remove steps rather than
  polishing them. Match the vocabulary and the effort asked to how much
  users want to learn. Twelve common behaviours follow (patterns 1–12).
- **2. Organizing the content.** Decide the structure before the
  screens: lists of objects, actions, categories or tools, matched to
  the user's mental model and not mixed confusingly. Phones suit one
  window that pages from screen to screen.
- **3. Getting around.** Navigation is like commuting: necessary, but
  every jump costs attention. Keep the common 80% of tasks to zero or
  one jump, sign every decision point, and always leave a way back.
- **4. Organizing the page.** Layout steers attention: visual hierarchy,
  a few focal points, a top-to-bottom flow ending at the finishing
  action, and grouping through proximity, similarity, continuity and
  closure, with whitespace before boxes.
- **5. Doing things.** Make the right actions visible, labelled with
  plain verbs and grouped by scope. Hidden gestures need a visible
  equivalent. Long operations need progress and cancelling, and undo
  beats confirmation.
- **6. Showing complex data.** Graphics should let people explore, sort,
  filter and read exact values. Preattentive cues (colour, size,
  alignment) make the important items pop out, and should be doubled up
  for colour-blind users.
- **7. Getting input.** Say what is asked and why, avoid asking what can
  be guessed, show choices instead of making people recall them, pick
  controls whose shape sets the right expectation, and put errors next
  to their cause.
- **8. Builders and editors.** Flow and immediacy, visible modes and
  conventional selection. Mostly about canvas editors, which Stufe
  isn't.
- **9. Making it look good.** Looks build trust, and people forgive more
  in something they enjoy. Readability first (contrast, not red-vs-green
  alone, body text of about 10–12 words a line), then a deliberate mood
  through colour, type, space, shapes and repeated motifs.

## Principles from the chapter introductions

| Principle | Status in Stufe |
|---|---|
| Ask "why" until you reach the real goal | In Stufe: `docs/HOOKED_ANALYSIS.md` (5 whys, narrative), BRIEF §0 |
| Learn users' goals, tasks, words, skill and attitudes; personas | In Stufe: BRIEF §0 (one named learner), `TODAY_RESEARCH.md` |
| Match the effort asked to the motivation to learn; serve beginners and regulars | In Stufe: Today's single action for beginners, Library and Progress for regulars |
| Organise by the users' model; never mix tools, actions and objects in one menu | In Stufe: tabs are places (Today, Learn, Library, Progress) |
| One window that pages, for phones | In Stufe: `go_router` pages; from 840 dp a navigation rail and a two-column Today |
| Signposts and wayfinding at every decision point | In Stufe: app bar titles, the selected tab, the course step |
| Cost of navigation: 80% of tasks in 0–1 jumps | In Stufe: Today → session is one tap. Applied (Hooked): reminder → session is one tap |
| Visual hierarchy, few focal points, flow ending at the finishing action | In Stufe: tokens, Center Stage in sessions, Continue at the bottom right of feedback |
| Gestalt grouping; whitespace before boxes | In Stufe: shaded cards without borders (2026-12-01 design system) |
| Visible actions; hidden gestures need a visible equivalent | In Stufe: no swipe-only actions; every icon button has a tooltip (checked 2026-12-01) |
| Affordances: pressable things look pressable | In Stufe: key-like `ChoiceButton`, filled primary buttons |
| Preattentive cues, doubled for colour blindness | In Stufe: gender = colour + shape + text; verdicts = colour + icon + word |
| Exact values on demand | Applied: chart datatips |
| Form basics: say why, prefill, show choices, control shape sets expectations | In Stufe: sliders for bounded settings, the days-a-week picker, defaults |
| Visual design for trust and mood; readability first | In Stufe: ink on paper, one saffron accent, bundled Fraunces and Noto Sans. Applied: readable width |

## The 94 patterns

### 1. What users do

| # | Pattern | Status |
|---|---|---|
| 1 | Safe Exploration | In Stufe: "I knew it" override, Back everywhere. Applied: leaving a session costs nothing and asks nothing |
| 2 | Instant Gratification | In Stufe: the first run is one Begin button and the alphabet; no sign-up |
| 3 | Satisficing | In Stufe: short plain labels (strings.dart), one primary action per screen |
| 4 | Changes in Midstream | In Stufe: leave any time; Today's "Continue" resumes (reentrance) |
| 5 | Deferred Choices | In Stufe: no onboarding questions; the reminder is offered after the first day. Applied: the leech sheet can be put off |
| 6 | Incremental Construction | In Stufe: the card form keeps its draft and asks before discarding unsaved changes |
| 7 | Habituation | Applied: the routine "Finish this session?" dialog is gone. In Stufe: Continue always sits in the same place |
| 8 | Spatial Memory | In Stufe: fixed tab order; the Today layout keeps its order |
| 9 | Prospective Memory | In Stufe: reminders, "Words that keep slipping", memory hooks. Applied (Hooked): "to watch" links |
| 10 | Streamlined Repetition | In Stufe: "Just 5 minutes" launcher shortcut, one-tap sessions |
| 11 | Keyboard Only | In Stufe: Enter submits typed answers; Continue has autofocus; TalkBack tests |
| 12 | Other People's Advice | Not applicable yet: solo and offline; later with accounts (cloud plan) |

### 2. Organizing the content

| # | Pattern | Status |
|---|---|---|
| 13 | Two-Panel Selector | Not applicable now: Library and Progress open words as pages; a list-and-detail tablet layout is a candidate for UI overhaul part 2 |
| 14 | Canvas Plus Palette | Not applicable: no drawing canvas |
| 15 | One-Window Drilldown | In Stufe: Learn → topic → guide; Library → word |
| 16 | Alternative Views | In Stufe: Library list and Tables |
| 17 | Wizard | In Stufe: a session is a guided sequence with a progress bar |
| 18 | Extras on Demand | In Stufe: Today extras below the main action; Rule link in feedback |
| 19 | Intriguing Branches | In Stufe: "Words that keep slipping", the course step "Open ›" link |
| 20 | Multi-Level Help | In Stufe: input labels, tooltips, guides, the Rule sheet |

### 3. Getting around

| # | Pattern | Status |
|---|---|---|
| 21 | Clear Entry Points | In Stufe: Today's one primary action |
| 22 | Global Navigation | In Stufe: bottom bar (rail when wide), current tab marked |
| 23 | Hub and Spoke | In Stufe: a session is a spoke with only X out |
| 24 | Pyramid | In Stufe: guide cards swipe forward and back; Back returns to the topic |
| 25 | Modal Panel | Applied: the leech sheet is no longer forced. In Stufe: only the backup import confirmation stays modal |
| 26 | Sequence Map | Applied: "N left" beside the session bar |
| 27 | Breadcrumbs | Not applicable: hierarchies are at most three levels deep, with Back |
| 28 | Annotated Scrollbar | Not applicable: Library search and tables fit better than a scrollbar map |
| 29 | Color-Coded Sections | Not applicable on purpose: one accent; colour is kept for gender and verdicts |
| 30 | Animated Transition | In Stufe: 150–250 ms state changes (brief §2) |
| 31 | Escape Hatch | In Stufe: X in sessions, Back on every pushed page |

### 4. Organizing the page

| # | Pattern | Status |
|---|---|---|
| 32 | Visual Framework | In Stufe: `StufeTokens`, `AppTheme` in one place |
| 33 | Center Stage | In Stufe: the prompt word in sessions; Today's hero |
| 34 | Titled Sections | In Stufe: Progress cards, Today sections |
| 35 | Card Stack | In Stufe: guide cards (PageView) |
| 36 | Closable Panels | In Stufe: memory hook editor ("Add a memory hook") |
| 37 | Movable Panels | Not applicable: phone app with fixed layouts |
| 38 | Right/Left Alignment | Not applicable: labels sit above fields (Material), which suits phones |
| 39 | Diagonal Balance | In Stufe: title top left, Continue bottom right in feedback |
| 40 | Property Sheet | In Stufe: Settings tiles show the current value |
| 41 | Responsive Disclosure | In Stufe: hint mask after the Hint tap; feedback after Check |
| 42 | Responsive Enabling | Applied: Check is enabled once there is an answer, and the prompt says why; "Don't know" is always there as the way forward without one |
| 43 | Liquid Layout | In Stufe: edge to edge, 2.0× text tests. Applied: readable width cap on tablets |

### 5. Doing things

| # | Pattern | Status |
|---|---|---|
| 44 | Button Groups | In Stufe: Rule and "I knew it" grouped apart from Continue |
| 45 | Action Panel | In Stufe: Today extras as visible verbs |
| 46 | Prominent "Done" Button | In Stufe: the full-width Begin/Continue; the feedback Continue in the verdict colour |
| 47 | Smart Menu Items | In Stufe: "Practise 3 slipping words", "Save hook" |
| 48 | Preview | In Stufe: Today states the minutes and counts before starting |
| 49 | Progress Indicator | In Stufe: animated session bar. Applied: count left |
| 50 | Cancelability | In Stufe: X ends a session immediately, keeping what was answered |
| 51 | Multi-Level Undo | Not applicable as a stack: answers are graded events; "I knew it" undoes the one grading that matters |
| 52 | Command History | Partly: the word page shows each card's state (due, stability, lapses), not a list of past answers |
| 53 | Macros | Not applicable |

### 6. Showing complex data

| # | Pattern | Status |
|---|---|---|
| 54 | Overview Plus Detail | In Stufe: course staircase plus the step line |
| 55 | Datatips | Applied: tap a Progress bar to read its day and count |
| 56 | Dynamic Queries | In Stufe: Library search filters as you type |
| 57 | Data Brushing | Not applicable: no linked views |
| 58 | Local Zooming | Not applicable |
| 59 | Row Striping | Not applicable: list rows already have generous spacing |
| 60 | Sortable Table | Not applicable: Library is searched, not sorted by columns |
| 61 | Jump to Item | In Stufe: Library search |
| 62 | New-Item Row | In Stufe: "New card" in Library |
| 63 | Cascading Lists | Not applicable |
| 64 | Tree Table | Not applicable |
| 65 | Multi-Y Graph | Not applicable now: charts are separate cards on the same date axis |
| 66 | Small Multiples | In Stufe: mastery by topic as same-scale rows |
| 67 | Treemap | Not applicable |

### 7. Getting input

| # | Pattern | Status |
|---|---|---|
| 68 | Forgiving Format | In Stufe: the typed-answer evaluator compares leniently where case is not the point, and names a missing umlaut in its feedback |
| 69 | Structured Format | Not applicable: no fixed-format fields |
| 70 | Fill-in-the-Blanks | In Stufe: cloze exercises (E07) are literally this |
| 71 | Input Hints | In Stufe: the Hint button reveals a mask (`d__ K___`) |
| 72 | Input Prompt | Applied: "Type your answer" inside the field |
| 73 | Autocompletion | Refused on answer fields (it would give the answer away; retrieval is the point, R1). Library search filters instead |
| 74 | Dropdown Chooser | In Stufe: sliders for bounded settings (Settings) instead of free number fields |
| 75 | Illustrated Choices | In Stufe: the gender-colour setting shows a badge |
| 76 | List Builder | Not applicable |
| 77 | Good Defaults | In Stufe: 5 days a week, retention 0.90, phone voice, reminders off |
| 78 | Same-Page Error Messages | In Stufe: card-form errors sit under their fields |

### 8. Builders and editors

| # | Pattern | Status |
|---|---|---|
| 79 | Edit-in-Place | In Stufe: the memory hook is edited where it is shown |
| 80–87 | Smart Selection, Composite Selection, One-Off Mode, Spring-Loaded Mode, Constrained Resize, Magnetism, Guides, Paste Variations | Not applicable: Stufe has no canvas editor. Magnetism's idea (targets bigger than they look) is covered by 48 dp tap targets |

### 9. Making it look good

| # | Pattern | Status |
|---|---|---|
| 88 | Deep Background | Not applicable on purpose: plain paper keeps text readable |
| 89 | Few Hues, Many Values | In Stufe: ink and paper plus one saffron accent (2026-12-01) |
| 90 | Corner Treatments | In Stufe: one radius family (`radiusMd/Lg/Xl`) everywhere |
| 91 | Borders that Echo Fonts | Not applicable: cards have no borders |
| 92 | Hairlines | In Stufe: `rule` token for dividers |
| 93 | Contrasting Font Weights | In Stufe: bold value with a regular label in StatChips; Fraunces headings |
| 94 | Skins | Not applicable: light/dark only; the theme is part of the learning signals |

## Changes on 2026-12-01 (commit `f39303a`)

- **Answer field** (`TypedAnswerBar`): prompt text, and Check is disabled
  until something is typed. Test: `typed_answer_bar_test.dart`.
- **Session exit**: no confirmation, because answers are saved as they
  are given. Test: the smoke scenario now goes straight to the summary.
- **Leech sheet**: can be swiped away. The existing unresolved path
  sends `LeechResolved()`. No new test; the path is unchanged.
- **Items left** beside the session bar. Test: `shortcut_test.dart`.
- **Datatips** on Progress bar charts. Test: `day_bar_chart_test.dart`.
- **Readable width** (`StufeTokens.readingMaxWidth`, 640) on word and
  topic pages. Test: `library_flow_test.dart` at 1280 dp.
