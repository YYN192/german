# *Tapworthy* implementation report

This report covers the changes made on 2026-12-02 on branch
`ui/overhaul`, after the audit in
[`STUFE_TAPWORTHY_UI_AUDIT.md`](STUFE_TAPWORTHY_UI_AUDIT.md). The
principles (TW-xx) are in
[`TAPWORTHY_DESIGN_PRINCIPLES_AND_APPLICATION.md`](TAPWORTHY_DESIGN_PRINCIPLES_AND_APPLICATION.md).
The source is S14 in the [research library](README.md).

The changes are not committed yet. They sit in the working tree with
the rest of the UI overhaul work in progress.

## What changed

| ID | Change | Files | Principles |
|---|---|---|---|
| SE-1 | "Don't know" moved above the answer field, right-aligned, away from Check | `lib/features/practice/presentation/exercises/common.dart` (`TypedAnswerBar`) | TW-04, TW-12 |
| SE-2 | New `choices` slot in `ExerciseLayout`: options sit at the bottom when there is room and scroll with the prompt when there is not. Used by six views: MeaningChoice, Plural (pick), NumberCheck, LetterName (pick), SoundRule, WhoCouldItBe (context) | `common.dart`, `vocabulary_exercises.dart`, `audio_exercises.dart`, `grammar_exercises.dart` | TW-03, TW-05 |
| SE-3 | Continue is full width on its own row; "Rule" and "I knew it" sit above it | `lib/features/practice/presentation/widgets/feedback_panel.dart` | TW-04, TW-06, TW-07 |
| SE-4 | Gap between the FSRS grade buttons widened from 6 dp to 8 dp | `vocabulary_exercises.dart` (`_RatingButtons`) | TW-07 |
| LI-1 | The destructive button in three dialogs uses the error colour, like Reset: Delete card, Replace progress (import), Discard (my card) | `word_detail_page.dart`, `backup_section.dart`, `my_card_page.dart` | TW-12, TW-25 |

Nothing was removed. No dependency, schema, content or string changed.
No German text was added.

## Before and after

| | Before | After |
|---|---|---|
| Typed answer, bottom strip | Field · umlauts · Check · **Don't know**, touching | **Don't know** above the field · field · umlauts · Check. The gap to Check is more than 48 dp |
| Choice options, emulator, letter-name item | y = 646–1309 of 2424 px (middle of the screen); position depends on the prompt | Bottom of the screen, just above the gesture bar (screenshot); same place on every item |
| Continue | Normal width, bottom-right, next to "I knew it" | Full width minus the page margins, its own row (screenshot) |
| Grade buttons | 6 dp apart | 8 dp apart |
| Destructive dialog button | Filled, accent colour (looks like the default) | Filled, error colour |

The "before" numbers are bounds read with `uiautomator dump` on a Pixel 9
size emulator (1080×2424) running a debug build. The "after" screenshots
were looked at during the work. They are not saved in the repo.

## Verification

- **Gates on 2026-12-02**, with the changes in place:
  - `dart format --set-exit-if-changed lib test integration_test test_driver tool`: 0 files changed
  - `flutter analyze --fatal-infos`: no issues
  - `flutter test`: 691 passed, 4 skipped. Before the changes: 689 passed, 4 skipped.
- **Two new widget tests** in
  `test/features/practice/exercise_widgets_test.dart`:
  - "Given a typed exercise, then Don't know sits above the field, away
    from Check". It checks that the button's bottom is above the field,
    and that its gap to Check is larger than `StufeTokens.tapTarget`.
  - "Given a short multiple-choice prompt, then the options sit at the
    bottom of the screen". On a 400×900 screen, the last option ends
    within 48 dp (twice `StufeTokens.xl`) of the bottom.
- **Existing tests that still pass and cover the change:**
  - the correct-answer and "Don't know" tests for every exercise type
  - the 360-dp, 1.6× text overflow tests
  - the session summary, haptics and app-flow tests
- **Emulator** (emulator-5554, not the phone): Today, a typed exercise
  with the keyboard open, the feedback panel after "Don't know", and a
  multiple-choice item before and after SE-2.

## Not done, and why

| ID | Item | Reason |
|---|---|---|
| SE-10 | Sentence-builder tiles stay in the prompt | The tiles belong next to the line they build (the book's own exception, p. 123–127) |
| SE-11 | VerbGroupSort and Accusative choice rows not moved | VerbGroupSort becomes a typed step after the pick; both are rare. Revisit after real use |
| SE-13 | The letter-name hint now sits under the options | A reminder, not the instruction. Move it if testing shows it is missed |
| SE-14 | "+2 XP" shown for "Don't know" | A rule question for Yavor (BRIEF R10), not layout |
| TD-2 | Today's Start is mid-screen | It belongs with the plan it starts; Today is read, not sprinted |
| ST-1 | Settings has about twenty options | Each comes from a recorded decision; removing one is Yavor's call |
| TW-33 | Not tried on the real phone (Xiaomi) | Only Yavor installs on it. Try a session one-handed before the next release |

Not measured: time per item, slip rates and frame times. No study was
run, so this report claims no improvement in numbers. The expected
benefit is fewer wrong grades from slips, and reaching every frequent
tap with either thumb.
