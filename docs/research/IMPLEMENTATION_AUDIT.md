# Implementation audit

How the research in [`RESEARCH_LEDGER.md`](RESEARCH_LEDGER.md) was
applied to Stufe: the state before, the design system, the decisions,
the changes, and a principle-by-principle check. Started 2026-12-02 on
branch `ui/overhaul` (UI overhaul, part 2 in `docs/WORKPLAN.md`).

## Contents

1. [Method](#method)
2. [Weaknesses found before this pass](#weaknesses-found-before-this-pass)
3. [Screen-by-screen audit](#screen-by-screen-audit)
4. [The design system](#the-design-system)
5. [Decisions](#decisions)
6. [Principle matrix](#principle-matrix)
7. [Verification](#verification)
8. [Outstanding issues and limits](#outstanding-issues-and-limits)
9. [Part 3: motion, vibration and sound](#part-3-motion-vibration-and-sound-2026-12-02)
10. [Progress log](#progress-log)

## Method

- Every screen was opened on the Android emulator (Pixel 9, API 36,
  1080×2424, debug build of `ui/overhaul` at commit `6717610`) with the
  study data already on it, and captured. Screenshots of the final state
  are in `docs/screenshots/`.
- Each screen was checked against the six beginner faults of UIC-27
  (alignment, spacing, type scale, too much at once, consistency,
  contrast), the four words of DH-05 (useful, intuitive, delightful,
  polished), the three heuristics of KH-01 (control and freedom, help,
  minimal design), and the specific ledger rows listed per screen.
- Colours, sizes and spacing were also checked in code: literal values
  outside `lib/core/theme/` and colours used for something other than
  their meaning.

## Weaknesses found before this pass

Part 1 (2026-12-01) built the design system and redesigned Today, the
session, feedback, the summary and Progress. The rest of the app still
showed the earlier design:

1. **Shipping the org (DH-08).** Learn, Topic, Library, word pages and
   Settings used the new colours but not the new layout rules, so the
   tabs looked like three different apps.
2. **No focal point on Learn and Topic (RUI-09, RUI-16).** Learn was a
   column of identical cards; Topic had two equal cards ("1. Guide",
   "2. Practice topic") and no primary action.
3. **No "you are here" on Learn (DW-01, VB-01, DI-08).** Today names the
   next step ("Step 1 of 19 · The German alphabet"), but Learn did not
   mark it.
4. **Noise from empty data (UIC-04, RUI-13).** Every untouched topic
   showed a ring with "0"; the topic page showed "0" with no unit.
5. **Semantic colours used as decoration (RUI-34, HD-02).** Settings
   section headers and the guides' "Try first" label used the grammar
   colour for endings (purple); Library's "learning" icon too. A colour
   that means "ending" elsewhere taught nothing here.
6. **Material defaults leaking through (HD-02).** Sliders and switches
   had no theme, so Material derived a pink track and thumb from the
   seed.
7. **A duplicated hint (DH-06, polish).** Letter feedback said "Say it
   like "ah"." and then "Say it like "ah". [a:]".
8. **Repeated words (UIC-04).** The word page showed the article twice in
   its heading (a "der" badge, then "der Abend"), and the page title
   repeated the heading.

## Screen-by-screen audit

Status after this pass is in the last column; see [Verification](#verification).

| Screen | Before (2026-12-02) | Ledger rows | Decision | After |
|---|---|---|---|---|
| Today | Redesigned in part 1. One action, week, course step. Passes the six checks. | RUI-09, DH-05, T1–T8 | — | Unchanged |
| Learn (course) | Identical shaded cards, "0" rings, no current step, two-line meta wraps on narrow screens | RUI-09, RUI-12, RUI-13, RUI-17, RUI-22, UIC-04, UIC-25, DW-01, VB-01, VB-02, DI-07, DI-08 | LE1 | Changed |
| Topic | Two equal cards, numbered like a document, "0" ring, dense item rows | RUI-14, RUI-16, RUI-22, DI-02, DI-04, KH-04, UIC-17, MR-03 | TO1, TO2 | Changed |
| Guide | "Try first" label in the ending colour | RUI-34 | DS8 | Changed |
| Session and feedback | Redesigned in part 1; duplicated letter hint | DH-06 | FB1 | Changed |
| Summary | Redesigned in part 1; label/value table is right for a scanned summary (RUI-13 allows it) | RUI-13, RUI-29, KH-03 | SU1 (no change) | Unchanged |
| Progress | Redesigned in part 1; stat chips, charts with datatips | RUI-13, DI-05 | — | Unchanged |
| Library | Search, filters, shortcuts and list are sound; type icons as heavy as the text; "learning" icon in the ending colour; plain no-results text | RUI-15, UIC-23, RUI-40 | LI2, LI3 | Changed |
| Word page | Article twice in the heading; title repeats the heading | UIC-04, DH-06 | LI5 | Changed |
| Settings | Purple section headers, pink sliders and switches | RUI-14, RUI-34, HD-02 | SE1 | Changed |

## The design system

The system lives in `lib/core/theme/stufe_tokens.dart` (tokens) and
`lib/core/theme/app_theme.dart` (Material theme built from them). Part 1
created it; this pass documents it and fills the gaps.

**Personality (RUI-05, DI-07).** A calm, warm notebook. Ink on paper,
one saffron accent, a serif display face (Fraunces) for German and
headings, a neutral sans (Noto Sans) for everything else. The repeated
motif is the step: Stufe means "step", and both Today and Learn show the
course as a staircase.

**Colour (RUI-31–34, UIC-05–09).**

| Role | Tokens | Use |
|---|---|---|
| Surfaces | `paper`, `paperRaised`, `paperShade`, `rule` | Page, pressable keys and inputs, grouped panels, hairlines |
| Text | `ink`, `inkMuted` | Primary and secondary text; icons beside text use `inkMuted` (RUI-15) |
| Accent (~10%) | `accent`, `accentContainer` | Streak, XP, the selected tab, the current step. Nothing else. |
| Meaning | `der/die/das` (+ containers), `plural`, `ending`, `vowelChange`, `correct`, `almost`, `wrong` | Only where they mean that thing. Never decoration (DS8). |

**Type (RUI-10, RUI-23, RUI-27).** Material text-theme roles only. Display
and headline roles use Fraunces 600; body uses Noto Sans with line
height 1.45–1.5. Two weights in UI text: 400 and 600/700.

**Spacing (RUI-18, UIC-02–03).** 4, 8, 12, 16, 24, 32, 48 (`xs`–`xxxl`).
8 inside a group, 24–32 between groups, 16 page margins.

**Shape (RUI-06).** `radiusSm` 6 for badges and small chips, `radiusMd` 12
for inputs and list tiles, `radiusLg` 24 for cards, panels and buttons.
An ink ripple always uses the radius of the shape it sits in.

**Depth (RUI-35–37, UIC-11).** Flat. Panels are wells a shade darker
than the paper (`paperShade`). Pressable answer keys are lighter
(`paperRaised`) with one short solid shadow that disappears when
pressed. No blurred shadows, no gradients.

**Actions (RUI-16, UIC-15–18).** One filled ink button per screen for
the primary action, 56 dp. Secondary: outlined or tonal, 48 dp.
Tertiary: text buttons. Verbs that name the outcome.

**Motion (TB-03, AB-03, DS9).** 150 / 200 / 250 ms, ease-out cubic. Motion
only confirms something the learner did (a press, a verdict, a step).

**Accessibility (UIC-05, UIC-17, HD-03, RUI-34).** Contrast checked by
`test/core/accessibility_test.dart`; tap targets ≥ 48 dp; meaning never
by colour alone; every screen works at 1.6× text.

## Decisions

| ID | Decision | Why (ledger) | Status |
|---|---|---|---|
| DS1 | Keep the ink-on-paper identity from part 1 and carry it to every screen; no mascot, candy palette or gradients | RUI-05, RUI-07, TB-01, conflict 1 | done |
| DS2 | Every value from the tokens and text theme; add `xxxl` = 48 for section breaks; no new literal sizes in touched files | RUI-08, RUI-18, RUI-23, UIC-02 | done; three fixed sizes remain in the step marker (40 dp tile, 1.5 border, 20 dp icon) |
| DS3 | One radius per role; ripples match their container | RUI-06 | partial: Learn rows fixed (the old card had a 24 radius and a 12 ripple); other screens not re-checked |
| DS4 | Flat depth: wells for panels, raised keys for answers | RUI-35–37, UIC-11, conflict 4 | done (part 1) |
| DS5 | One primary action per screen; links in ink, not accent | RUI-16, RUI-28, UIC-15–18 | done for Topic; other screens already had one |
| DS6 | Icons beside text in `inkMuted`; one outlined icon set | RUI-15, HD-02 | done in Library and Learn |
| DS7 | Empty and no-result states say why and offer one action | RUI-40, UIC-23 | partial: Library no-results done; other empty states not reviewed |
| DS8 | Meaning colours only for their meaning; never colour alone | RUI-11, RUI-34, DI-05, UIC-05 | done: the three decorative uses of `ending` removed |
| DS9 | Motion only to confirm an action, within the 150–250 ms tokens | TB-03, AB-03, DH-11 | done (part 1) |
| DS10 | Theme sliders and switches from the tokens (ink thumb, `rule` track) | HD-02, RUI-34 | done |
| LE1 | Learn as a staircase: numbered step markers, the next step (the earliest topic with something new, as on Today) marked with the accent and the word "Next"; no ring until a topic is started; one meta line; reading width | RUI-09, RUI-12, RUI-13, UIC-04, DW-01, VB-01, VB-02, DI-07, DI-08, conflict 2 | done |
| TO1 | Topic page: a summary line, then one primary button (read the guide if unread, else practise) with the other as secondary; plain verbs | RUI-14, RUI-16, DI-02, DI-04, KH-04 | done |
| TO2 | Topic item rows ≥ 48 dp; states in words with a matching marker | UIC-17, MR-03, RUI-34 | done |
| LI2 | Library type icons and status icons muted, "learning" no longer purple | RUI-15, DS8 | done |
| LI3 | Library no-results: say nothing matched the search and filters, one button to clear | UIC-23, RUI-40 | done |
| LI5 | Word page: article once in the heading | UIC-04, DH-06 | done |
| SE1 | Settings: section headers as small muted labels, not purple | RUI-14, DS8, DH-08 | done |
| FB1 | Letter feedback shows the hint once, with IPA | DH-06 | done |
| LI4 | My card form: labels, inline errors | UIC-20 | not done in this pass |
| SU1 | Summary keeps its label/value table | RUI-13 (labels allowed when scanning similar values) | no change |
| PR1 | Progress unchanged | — | no change |

## Principle matrix

Status of every ledger row after this pass. **Implemented**: changed now
and seen on the emulator or in a test. **In Stufe**: already true before
this pass (where it lives is in the ledger). **Partial** and **Not
verified**: what is missing is said. **NA**: not applicable, reason in
the ledger.

### S1. Refactoring UI

| ID | Status | Evidence or reason |
|---|---|---|
| RUI-01 | Implemented | Screens redesigned one task at a time (Learn, Topic, then the rest) |
| RUI-02 | Not verified | No greyscale capture was made; hierarchy rests on size, weight and the well, not on colour, but this was not checked by removing colour |
| RUI-03 | Implemented | Built and checked on the emulator after each step; the check found "A / A" on letter rows, fixed |
| RUI-04 | Implemented | No placeholders for cloud features |
| RUI-05 | Implemented | Learn, Topic, Library, Settings now use the part 1 identity (screenshots) |
| RUI-06 | Partial | See DS3 |
| RUI-07 | Implemented | No Duolingo colours, mascot or path graphics |
| RUI-08 | Partial | See DS2 |
| RUI-09 | Implemented | Learn: the next step in a well; Topic: one filled button (`docs/screenshots/learn.png`, `topic.png`) |
| RUI-10 | Implemented | Learn meta in `inkMuted` at `bodySmall`; "Next" in bold ink |
| RUI-11 | In Stufe | No grey text on a coloured container was added |
| RUI-12 | Implemented | Steps that are not next have no fill |
| RUI-13 | Implemented | "3 of 30 started · 40% secure" (`topicProgressLine`) |
| RUI-14 | Implemented | "Items" and Settings headers as small muted labels |
| RUI-15 | Implemented | Library type and status icons and Learn chevrons in `inkMuted` |
| RUI-16 | Implemented | Topic: filled primary + outlined secondary |
| RUI-17 | Implemented | 48 dp between lessons; Library stays dense on purpose |
| RUI-18 | Implemented | `StufeTokens.xxxl` = 48 |
| RUI-19 | Implemented | Learn within `readingMaxWidth` |
| RUI-20 | Implemented | No percentage widths added |
| RUI-21 | In Stufe | |
| RUI-22 | Implemented | 4 dp lesson title → subtitle, 12 dp to the steps, 48 dp to the next lesson; Topic actions 8 apart, 32 to the items |
| RUI-23 | Implemented | No `fontSize` literals added; the one in `MasteryRing` went with it |
| RUI-24, RUI-25, RUI-27, RUI-29, RUI-30 | In Stufe | |
| RUI-26 | Not verified | `StatChip` baselines not inspected this pass |
| RUI-28 | In Stufe | "Open ›" on Today is ink |
| RUI-31, RUI-32, RUI-33 | In Stufe | |
| RUI-34 | Implemented | The next step is accent **and** the word "Next"; secure is a check icon, not only green |
| RUI-35, RUI-36, RUI-37 | In Stufe | Part 1's keys and wells |
| RUI-38 | NA | |
| RUI-39 | In Stufe | Photo and upload rules NA |
| RUI-40 | Partial | See DS7; no borders added |

### S2. How to Design Better UI Components 3.0

| ID | Status | Evidence or reason |
|---|---|---|
| UIC-01 | Partial | Emulator is 411 dp wide; the Learn widget test runs at 390 dp; 360 dp not checked |
| UIC-02 | In Stufe | |
| UIC-03 | Implemented | See RUI-22 |
| UIC-04 | Implemented | "0" rings, "A / A" letter rows, the article twice on word pages removed |
| UIC-05 | Implemented | `test/app/accessibility_test.dart` passes with the new colours |
| UIC-06, UIC-07, UIC-08, UIC-09 | In Stufe | |
| UIC-10 | Not verified | Same as RUI-02 |
| UIC-11 | In Stufe | |
| UIC-12, UIC-13 | NA | |
| UIC-14, UIC-15 | In Stufe | |
| UIC-16 | Not verified | Focus and disabled states not inspected |
| UIC-17 | Implemented | Topic item rows no longer `dense` (≥ 48 dp) |
| UIC-18 | Not verified | Dialog wording not reviewed this pass |
| UIC-19 | Implemented | Trailing chevrons on Learn rows |
| UIC-20 | Not implemented | My card form not reviewed (LI4) |
| UIC-21, UIC-22 | In Stufe | |
| UIC-23 | Implemented | Library no-results: reason and the clear button (`23_nomatch` capture, see Verification) |
| UIC-24 | In Stufe | |
| UIC-25 | Implemented | One meta line per Learn row |
| UIC-26 | Implemented | This library and the design system section |
| UIC-27 | Implemented | The six checks applied in the audit table |
| UIC-28, UIC-29 | NA | |
| UIC-30 | Implemented | Method of this audit |

### S3. The Duolingo Handbook

| ID | Status | Evidence or reason |
|---|---|---|
| DH-01, DH-02 | In Stufe | Reminder limits |
| DH-03 | Implemented | Conflict 1 decided; DECISIONS 2026-12-02 |
| DH-04 | Implemented | LE1 |
| DH-05 | Implemented | Used as a check per screen |
| DH-06 | Implemented | Duplicates removed (letter hint, article, letter rows) |
| DH-07 | Implemented | Fewer screens, each finished |
| DH-08 | Implemented | All four tabs and Settings share one system |
| DH-09, DH-10, DH-11 | In Stufe | |
| DH-12 | NA | |

### S4. Designing Interfaces

| ID | Status | Evidence or reason |
|---|---|---|
| DI-01 | Implemented | Learn → topic → practise: two taps |
| DI-02, DI-03, DI-04 | Implemented | Topic actions; Learn without cards; plain verbs |
| DI-05 | Implemented | See RUI-34 |
| DI-06 | In Stufe | |
| DI-07 | Implemented | The step motif now on Learn as on Today |
| DI-08 | Implemented | "Next" marks where the learner is |

### S5–S12

| ID | Status | Evidence or reason |
|---|---|---|
| HD-01 | Implemented | Audit table |
| HD-02 | Partial | Icon colours fixed where touched; icon sizes not audited app-wide |
| HD-03 | Implemented | See UIC-05, UIC-17 |
| HD-04 | Implemented | Consistent, intuitive, inclusive used as checks |
| HD-05 | Partial | The row widget is still called `TopicCard` (kept so tests did not churn) |
| KH-01 | Implemented | Checks per screen |
| KH-02, KH-03, KH-05 | In Stufe | |
| KH-04 | Implemented | One explanatory sentence under the topic actions |
| DW-01 | Implemented | LE1 |
| DW-02, DW-03, DW-05 | In Stufe | |
| DW-04 | Implemented | Rows say what is started and secure |
| DW-06 | NA | |
| VB-01, VB-02 | Implemented | Next step; three marker states (not started, started, secure) |
| VB-03 | In Stufe | |
| VB-04 | Implemented | Design system section |
| VB-05 | Implemented | Settings in scope (SE1, DS10) |
| TB-01, TB-02 | Implemented | Part 1 identity carried over |
| TB-03 | Partial | No new motion in part 2; Learn and Topic use only ink ripples |
| TB-04 | In Stufe | No badges |
| MR-01 | NA | |
| MR-02, MR-04, MR-05 | In Stufe | |
| MR-03 | Partial | Topic item states are words; Library uses icons; not one shared marker |
| AB-01 | Implemented | Conflict 1 decided |
| AB-02 | Implemented | LE1 |
| AB-03 | In Stufe | |
| SD-01 | NA | |
| SD-02 | In Stufe | |

## Verification

Run on 2026-12-02 on the Mac, branch `ui/overhaul` with the changes of
this pass uncommitted on top of `6717610`:

- `dart format --set-exit-if-changed lib test integration_test test_driver tool`: 0 files changed.
- `flutter analyze --fatal-infos`: no issues.
- `flutter test`: 685 passed, 4 skipped (the benchmarks).
- New tests: `test/features/learn/course_page_test.dart` (next step says
  "Next"; untouched topics show no percentage; a secure topic shows a
  check), `CourseCubit` next step in `test/features/today/cubits_test.dart`,
  letter feedback reason in `test/features/practice/generators_test.dart`
  (fails without the fix, passes with it).
- Emulator (Pixel 9, API 36, debug build): Today, Learn, Topic, Library,
  Library with no results, a word page and Settings, in light and dark,
  and Learn and Topic at 1.6× font scale. Screenshots of the light state
  replace `docs/screenshots/learn.png` and `library.png` and add
  `topic.png` and `settings.png`.

## Outstanding issues and limits

- **Not seen on the emulator:** the letter feedback fix (covered by the
  unit test only), a topic without a guide (no such topic in Unit 1),
  the "secure" check marker (no topic is fully secure in the test data;
  covered by the widget test).
- **Not verified:** greyscale check (RUI-02), 360 dp width (UIC-01),
  focus and disabled states (UIC-16), `StatChip` baselines (RUI-26),
  dialog wording (UIC-18).
- **Not done:** My card form review (LI4, UIC-20); empty states outside
  Library (DS7); radius check outside Learn (DS3); no new motion (TB-03).
- **Known difference:** when every topic of a unit is started, Today
  points at the weakest step and Learn marks no step.
- **Pre-existing:** many Settings and Library labels are inline strings,
  not in `lib/core/l10n/strings.dart`; only new text went there.
- **Not on the phone:** nothing in this pass was installed on Yavor's
  Xiaomi.

## Part 3: motion, vibration and sound (2026-12-02)

Asked by Yavor after part 2: animation, vibration, shake and sound, with
existing libraries wherever they do the job, plus the checks part 2 left
open. Reasoning and rejected options: DECISIONS → "Motion, vibration and
sound".

### Decisions

| ID | Decision | Why | Status |
|---|---|---|---|
| MO1 | `lib/core/theme/motion.dart`: `ShakeWhen`, `SettleWhen`, `SettleOnChange`, `entrance` on `flutter_animate`; all skipped under reduced motion | One small motion vocabulary (RUI-08); WCAG 2.3.3 | done |
| MO2 | Wrong choice and the wrong part of a typed answer shake once (6 dp, 250 ms); never the screen | Signalling the error; BRIEF §10 amended | done |
| MO3 | Right choice swells to 106% and settles; XP and stat numbers settle when they grow | RUI-36 (pressed and released states), AB-03 | done |
| MO4 | Shared-axis slide between exercises (`animations`), tab cross-fade, summary fades in line by line | TB-03, DI pattern 30 (Animated Transition) | done |
| MO5 | Confirm / reject vibrations for verdicts, light tap for almost, confirm at the end of a session, reject on form errors, a tick per slider step | Felt feedback without a package; follows the phone's setting | done |
| MO6 | Four synthesised answer sounds, on by default, Settings switch | Yavor's choice | done |
| MO7 | My card form: error vibration and a shake of the fields that need fixing | UIC-20 | done |
| MO8 | No confetti, particles, whole-screen shake or per-answer celebration | R10, BRIEF §10 | kept |

### Matrix updates

| ID | Was | Now | Evidence |
|---|---|---|---|
| TB-03 | Partial | Implemented | MO4; slide seen in an emulator screen recording (one frame shows the new exercise fading in) |
| AB-03 | In Stufe | Implemented | MO3, MO5 |
| RUI-36 | In Stufe | Implemented | MO3 adds release motion to the pressed key |
| RUI-02, UIC-10 | Not verified | Implemented | Greyscale of Today, Learn, Topic and feedback: the filled button and the "Next" well still lead; right and wrong options differ by icon |
| UIC-01 | Partial | Implemented | Emulator at 360 dp (`wm density 480`): Today, Learn, Progress, Library and the summary fit with no clipping |
| UIC-16 | Not verified | Partial | Disabled Check button seen (muted fill); focus states rely on Material's default focus overlay, not tried with a keyboard |
| UIC-20, LI4 | Not implemented | Implemented | My card form already labels every field, marks optional ones and shows a message under each invalid field; MO7 adds feel |
| DS7 | Partial | Implemented | Empty states checked: Progress ("Shows up once cards reach review"), word page ("Not studied yet. It comes up in its topic in Learn."), Library no-results |

### Verification

- Gates on 2026-12-02: `dart format` 0 changed, `flutter analyze
  --fatal-infos` no issues, `flutter test` 689 passed, 4 skipped.
- Emulator (Pixel 9, API 36, debug build, dark theme at the time):
  wrong typed answer → panel and shake (frames recorded with
  `screenrecord`); Continue → slide to the next card; closing the
  session → summary fades in line by line; ExoPlayer started for the
  sounds with no errors in `logcat`.
- **Not verified:** vibrations (the emulator has no vibrator; covered by
  `verdict_haptics_test.dart` at the platform-channel level), how the
  sounds sound on the Xiaomi, the shake visible frame by frame (the
  screen recorder drops frames; the motion is covered by
  `test/core/motion_test.dart`), the letter see-and-pick feedback on
  screen.

## Progress log

| Date | Step | Result |
|---|---|---|
| 2026-12-02 | Read S1–S12 (see `README.md` for each status) | Done; ledger written |
| 2026-12-02 | Audited every screen on the emulator | Findings above |
| 2026-12-02 | Plan for LE1, TO1, TO2, LI2, LI3, LI5, SE1, FB1, DS2–DS10 | Approved by Yavor |
| 2026-12-02 | Implemented the plan; tests added; emulator re-audit | Letter rows showed "A / A"; fixed (topic rows hide an English line equal to the German) |
| 2026-12-02 | Gates on the final code | format 0 changed, analyze 0 issues, 685 tests passed, 4 skipped |
| 2026-12-02 | Part 3: motion, vibration and sound (MO1–MO8) and the open checks | Gates: 689 passed, 4 skipped |
| 2026-12-02 | *Tapworthy* (S14): read, audited for reach and slips, five changes (`STUFE_TAPWORTHY_IMPLEMENTATION_REPORT.md`) | Gates: 691 passed, 4 skipped |
