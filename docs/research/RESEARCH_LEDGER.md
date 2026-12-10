# Research ledger

Every principle taken from the sources in [`README.md`](README.md), in
our own words. Each row says what the principle means and why the author
holds it, what it means for Stufe, where in the app it applies, and the
decision it led to. Decision IDs (`DS…` for the design system, `LE…`,
`TO…`, `LI…`, `SE…`, `PR…`, `SU…`, `FB…` for screens) are defined in
[`IMPLEMENTATION_AUDIT.md`](IMPLEMENTATION_AUDIT.md#decisions), which also
holds the verification status of every row.

Tags: **motion**, **a11y**, **copy**, **NA** (not applicable, with the
reason in the row).

Written 2026-12-02. Source pages are the printed page numbers.

## S1. Refactoring UI

### Starting from scratch (pp. 6–28)

| ID | Principle and its reasoning | What it means for Stufe | Where | Decision |
|---|---|---|---|---|
| RUI-01 | Design a feature, not the shell. The shell (navigation, layout) can only be decided once a few real features exist. | The shell (four tabs) is settled; redesign screen by screen from the task each one serves. | All | Method |
| RUI-02 | Work in low fidelity and greyscale first, so spacing, contrast and size carry the hierarchy before colour does. | Check each redesigned screen with colour removed: the primary action and the next step must still stand out. | Learn, Topic, Library | DS1 |
| RUI-03 | Don't design every edge case up front; build the real thing in short cycles and fix problems in the working app. | Iterate on the running app on the emulator, not on mockups. | Process | Method |
| RUI-04 | Be a pessimist: don't imply features you can't build yet; ship the smallest useful version. | No placeholders for accounts, sync or Studio in this pass (they belong to the cloud plan). | All | Scope |
| RUI-05 | Choose a personality and keep it consistent: font, colour, corner radius and wording each carry it. | Stufe's personality is a calm, warm notebook: serif display face, ink on paper, one saffron accent, rounded but not bubbly corners, plain friendly English. | Theme | DS1 |
| RUI-06 | Don't mix square and rounded corners in one interface. | One radius per role; ripples must match the shape they sit in. | Cards, buttons, inputs | DS3 |
| RUI-07 | Don't copy direct competitors too closely, or you look like a second-rate version of them. | Take Duolingo's and Babbel's reasoning, not their look (no green owl palette, no cartoon mascot). | All | DS1 |
| RUI-08 | Limit choices: pick sizes, colours, shadows and weights from small sets defined in advance, and choose by elimination. | All values come from `StufeTokens` and the text theme; no new one-off values. | All | DS2 |

### Hierarchy is everything (pp. 29–54)

| ID | Principle and its reasoning | What it means for Stufe | Where | Decision |
|---|---|---|---|---|
| RUI-09 | Visual hierarchy is the biggest factor in a design feeling "designed": de-emphasise secondary and tertiary content so the important element wins. | Each screen gets one focal element: Today's next action, the topic's next step, the word being asked. | All | DS5, LE1, TO1 |
| RUI-10 | Size isn't everything: use weight and colour before making text bigger or smaller. Two or three text colours, two weights, nothing under 400. | Primary text ink, secondary `inkMuted`; weights 400/600(700). | Text theme | DS2 |
| RUI-11 | Don't put grey text on coloured backgrounds; choose a colour of the same hue with less contrast. | Text on gender, verdict or accent containers uses that hue's dark shade, never `inkMuted` grey. | Feedback panel, chips | DS8 |
| RUI-12 | Emphasise by de-emphasising the competitors (softer inactive items, no background on side content). | Inactive tabs and secondary rows sit back; the current step is the only accented row on Learn. | Learn, nav bar | LE1 |
| RUI-13 | Labels are a last resort: format or context often shows what a value is; combine label and value ("12 left in stock"); when labels are needed, make them secondary. | Learn rows say "3 of 100 started", not "Started: 3/100"; Summary keeps labels because it is a scanned table (RUI allows this). | Learn, Summary | LE1, SU1 |
| RUI-14 | Visual hierarchy is separate from document hierarchy: section titles often act as labels and should be small. | Section headers on Learn, Topic, Settings are small labels; the content leads. | Learn, Topic, Settings | LE1, TO1, SE1 |
| RUI-15 | Balance weight and contrast: heavy icons next to text need a softer colour; thin borders may need more width instead of a darker colour. | Word-type icons in Library and row icons in Topic and Settings in `inkMuted`. | Library, Topic | DS6, LI2 |
| RUI-16 | Semantics are secondary to hierarchy: one primary action (solid), secondary (outline or soft), tertiary (link). A destructive action is big and red only in its own confirmation. | One filled ink button per screen; Topic gets one primary; reset/delete stay tertiary until confirmed. | Topic, Library, Settings | DS5, TO1 |

### Layout and spacing (pp. 55–86)

| ID | Principle and its reasoning | What it means for Stufe | Where | Decision |
|---|---|---|---|---|
| RUI-17 | Start with too much white space and remove it; dense layouts must be a deliberate choice. | Learn and Topic get room between groups; Library's word list stays dense on purpose (it is a list to scan). | Learn, Library | LE1 |
| RUI-18 | A spacing scale needs values at least ~25% apart, packed at the small end and spread at the large end. | Scale 4, 8, 12, 16, 24, 32 plus 48 for section breaks; every step is ≥ 25% apart. (The book's example scale is a figure; its exact values were not taken.) | Tokens | DS2 |
| RUI-19 | You don't have to fill the screen; give elements the width they need and use columns on wide screens. | Keep `readingMaxWidth` and `sessionMaxWidth`; Learn adopts the reading width. | Learn | LE1 |
| RUI-20 | Grids are overrated: fixed widths for things with an optimal size, max-width instead of shrinking columns. | Same as RUI-19; no percentage widths. | All | DS2 |
| RUI-21 | Relative sizing doesn't scale: large things shrink faster than small ones; padding needn't scale with font size. | Display sizes on phones stay moderate; buttons keep fixed padding. | Text theme | In Stufe |
| RUI-22 | Avoid ambiguous spacing: more space around a group than inside it. | Learn: lesson header closer to its steps than to the previous lesson. Topic: actions grouped apart from the item list. | Learn, Topic | LE1, TO1 |

### Designing text (pp. 87–117)

| ID | Principle and its reasoning | What it means for Stufe | Where | Decision |
|---|---|---|---|---|
| RUI-23 | Use a hand-picked type scale, not arbitrary sizes, and absolute units. | Only Material text-theme roles; no `fontSize:` literals in widgets except the mastery-ring number. | Text theme | DS2 |
| RUI-24 | Use good fonts: neutral sans for UI; families with many weights; legibility at small sizes. | Noto Sans (UI and IPA) and Fraunces (display), both bundled. | Theme | In Stufe |
| RUI-25 | Keep lines 45–75 characters. | `readingMaxWidth` 640 dp on tablets. | Guides, Topic, Settings | In Stufe |
| RUI-26 | Align mixed font sizes by baseline, not centre. | Stat chips and the XP counter mix sizes; check baseline alignment. | `StatChip` | DS2 |
| RUI-27 | Line height is proportional: taller for small or long lines, ~1 for big headings. | Body 1.45–1.5, display 1.05–1.1 (already in `AppTheme`). | Theme | In Stufe |
| RUI-28 | Not every link needs colour; ancillary links can be quieter. | "Guide ›" and "Show" links use ink weight, not the accent. | Today, Library | DS5 |
| RUI-29 | Left-align most text; centre only short blocks; right-align numbers in tables. | Summary numbers right-aligned (already). | Summary | In Stufe |
| RUI-30 | Letter-spacing: tighten big headings, widen all-caps. | Display styles already tightened; no all-caps labels in the app. | Theme | In Stufe |

### Working with colour (pp. 118–148)

| ID | Principle and its reasoning | What it means for Stufe | Where | Decision |
|---|---|---|---|---|
| RUI-31 | Think in hue, saturation and lightness, and define shades up front (8–10 greys, 5–10 per hue). | Stufe defines named roles (paper, paperRaised, paperShade, rule, inkMuted, ink; container + strong per hue) rather than numbered ramps; enough for this app. | Tokens | DS1 |
| RUI-32 | Greys don't have to be grey: tint them warm or cool. | Paper and ink are warm (yellow-tinted); keep it. | Tokens | In Stufe |
| RUI-33 | Accessible doesn't have to be ugly: flip contrast (dark text on light tint) for elements that shouldn't dominate. | Chips and verdict panels use dark hue on light container. | Chips, feedback | In Stufe |
| RUI-34 | Don't rely on colour alone. | Gender: colour + shape + text; verdict: colour + icon + word; Learn's current step: accent + "Next" label. | All | DS8, LE1 |

### Creating depth (pp. 149–172)

| ID | Principle and its reasoning | What it means for Stufe | Where | Decision |
|---|---|---|---|---|
| RUI-35 | Emulate a light from above: raised things have a lighter top and a shadow below; inset things the reverse. | Pressable answer keys are lighter than the paper with a short solid shadow underneath. | `ChoiceButton` | DS4 |
| RUI-36 | Shadows show elevation; use a small fixed set; pressing can lower an element. | Stufe uses no blurred shadows; the pressed key loses its solid shadow (sinks). | `ChoiceButton` | DS4, **motion** |
| RUI-37 | Flat designs still have depth: lighter = closer, darker = further away; short solid shadows. | Rule: answer keys and inputs are raised (`paperRaised`); panels, shortcuts and the highlighted Learn step are wells (`paperShade`). | All cards | DS4 |
| RUI-38 | Overlap elements to create layers. | Not used: it would fight the flat notebook look. **NA** for now. | — | NA |

### Images and finishing touches (pp. 173–214)

| ID | Principle and its reasoning | What it means for Stufe | Where | Decision |
|---|---|---|---|---|
| RUI-39 | Everything has an intended size: don't scale icons up; put small icons in a shape. Photos, overlays and user uploads (pp. 174–190). | No photos or uploads in Stufe; icons stay at 20–24 dp. Photo rules **NA**. | Icons | DS6 |
| RUI-40 | Supercharge defaults (custom checkboxes, bullets), accent borders, decorated backgrounds, rich empty states, fewer borders, think outside the box (selectable cards instead of radios). | Empty states get a reason and one action; fewer borders (cards without outlines); segmented choices are already selectable. Background patterns **NA** (notebook paper stays plain). | Empty states, cards | DS7, LE1, LI3 |

## S2. How to Design Better UI Components 3.0

| ID | Principle and its reasoning | What it means for Stufe | Where | Decision |
|---|---|---|---|---|
| UIC-01 | Design mobile for the smallest common frame (360×800 on Android) first; scaling up is easier. (ch. 1) | Check every screen at 360 dp wide and at 1.6× text. | All | Verification |
| UIC-02 | 8-point spacing (4 for fine detail); mobile margins ≥ 16 px. | Stufe's scale is 4-based with 16 dp page margins. | Tokens | In Stufe |
| UIC-03 | Vertical rhythm: title–description 8–20, groups 20–40, container padding 12–20+. | Matches RUI-22; use 8 inside a group, 24–32 between groups. | Learn, Topic | DS2 |
| UIC-04 | Consistency builds trust; strip elements that don't earn their place ("less is more"; cognitive load). | Remove the "0" mastery rings on untouched topics; remove repeated words. | Learn | LE1 |
| UIC-05 | Contrast: body text ≥ 4.5:1, large text ≥ 3:1, controls ≥ 3:1; check while designing. (ch. 2) **a11y** | `accessibility_test.dart` covers contrast; new colour pairs must pass it. | Tokens | DS8 |
| UIC-06 | Colour psychology is cultural and mostly a feeling; choose by the mood wanted. | Saffron = warm, studious; no claim beyond that. | Theme | DS1 |
| UIC-07 | 60-30-10: about 60% primary tones, 30% neutral, 10% accent. | Stufe: paper and ink ~90%, saffron ~10%, gender and verdict hues only where they mean something. | Theme | DS1 |
| UIC-08 | Tint your greys and blacks with the brand colour. | Same as RUI-32. | Tokens | In Stufe |
| UIC-09 | At least three system colours (error, warning, success) with good contrast. | `wrong`, `almost`, `correct`. | Tokens | In Stufe |
| UIC-10 | Design in greyscale first. | Same as RUI-02. | Process | DS1 |
| UIC-11 | One light direction for all shadows; layered and tinted shadows; on dark backgrounds use highlights. | Only one shadow style exists (the key's solid bottom edge); in dark mode it is a darker paper tone. | `ChoiceButton` | DS4 |
| UIC-12 | Gradients in moderation, close hues only. | No gradients in Stufe. Decorative gradient, noise and "light rays" techniques **NA** (they would break the notebook look). | — | NA |
| UIC-13 | UI vocabulary (journeys, flows, IA, wireframes, design systems, Material, HIG). (ch. 3) | Background knowledge; no design action. **NA** | — | NA |
| UIC-14 | Thumb zone: primary actions within reach at the bottom; disruptive ones (close, delete) out of easy reach. | Session: Continue bottom right, close top left (already). Topic: primary action near the top of a short page is fine; keep it in reach. | Session, Topic | In Stufe, TO1 |
| UIC-15 | Buttons must look pressable, be findable and say what they do; height ≥ 48 dp on Android. (ch. 4) | Filled 56 dp primary, 48 dp minimum for others. | Theme | In Stufe |
| UIC-16 | Button states: enabled, pressed, focused, disabled, loading — distinct but not loud. **a11y** | Check focus and disabled styles of `ChoiceButton` and filled buttons. | Buttons | DS5 |
| UIC-17 | Invisible padding: links and list rows need ≥ 44–48 dp tap areas. **a11y** | Topic item rows use `ListTile(dense)`: check ≥ 48 dp. | Topic | TO2 |
| UIC-18 | Order inline buttons by importance; verbs that name the outcome ("Delete", not "Yes"). **copy** | Dialog buttons in My card and backup say what they do. | Dialogs | SE1 |
| UIC-19 | Lead with an icon when it helps scanning; trailing icons hint where an action goes. | Row chevrons on Learn (trailing = goes somewhere). | Learn | LE1 |
| UIC-20 | Forms: visible labels, mark optional fields not required ones, descriptive errors with an icon, the right control for the choice, validate inline and confirm success. (Forms) | My card form: label every field, errors next to the field. | My card | LI4 |
| UIC-21 | Dropdowns for more than ~5 options; long lists as a searchable sheet. | Voice picker is a list sheet (already). | Settings | In Stufe |
| UIC-22 | Navigation: short labels, a visible active state, sticky. | Bottom bar with labels and an accent indicator. | Nav bar | In Stufe |
| UIC-23 | Search: easy to find, clear button, helpful placeholder, a useful "no results" state. | Library search: placeholder with an example; no-results explains and offers to clear. | Library | LI3 |
| UIC-24 | Modals only for critical moments; always an escape; positive, single-negative wording; prefer inline errors. **copy** | No new modals; leaving a session asks nothing (already). | All | In Stufe |
| UIC-25 | Cards: concise content, consistent padding (16–24), one clear call to action at the bottom, consistent heights. | Learn rows: title + one meta line, never two lines of meta. | Learn | LE1 |
| UIC-26 | A style guide and reusable components keep a product consistent; document everything. | This library plus `StufeTokens` and the shared widgets in `lib/core/widgets`. | Docs | DS1 |
| UIC-27 | Beginner faults: no alignment, random spacing, no type scale, too much creativity, inconsistency, low contrast. | The audit checks each screen for exactly these six. | Audit | Verification |
| UIC-28 | Pricing pages and conversion tactics (scarcity, social proof, charm pricing). | **NA**: Stufe sells nothing; scarcity and urgency would also break R10's no-guilt rule. | — | NA |
| UIC-29 | Web hero sections, F/Z patterns, teasing continuation. | **NA**: no landing page. The F-pattern (left-aligned text scans better) agrees with RUI-29. | — | NA |
| UIC-30 | Learn by tracing good apps and analysing why they work. | Process advice; this audit is that analysis. | Process | Method |

## S3. The Duolingo Handbook

| ID | Principle and its reasoning | What it means for Stufe | Where | Decision |
|---|---|---|---|---|
| DH-01 | Take the long view: a short-term gain that hurts long-term trust is wrong (ads, notifications). (pp. 8–15) | Matches R10 and the reminder limits (stop after a week). Keep. | Reminders | In Stufe |
| DH-02 | Firm limits on notifications: people who feel bombarded leave. | Same as DH-01. | Reminders | In Stufe |
| DH-03 | "Juicy": brighter colours, rounder corners and friendlier characters made learning feel like a game; it was a long-term bet, not a metric win. | **Conflict** with Stufe's calm notebook look. Resolved in [Conflicts](#conflicts-between-sources): keep Stufe's identity, add warmth through motion and small rewards, not a cartoon palette. | Theme | DS1 |
| DH-04 | The Path replaced the Tree: a single order stopped learners from skipping foundations and showed what to do next. (pp. 22–23) | Learn should show the recommended next step clearly while keeping topics open. See Conflicts. | Learn | LE1 |
| DH-05 | The bar for features: useful, intuitive (no explanation needed), delightful (a hint of magic), polished. (pp. 28–29) | Every redesigned screen is checked against the four words. | All | Verification |
| DH-06 | Polished means nothing clunky or inconsistent, e.g. no Back and X doing the same thing on one screen. | Check every screen for duplicate controls. | All | Verification |
| DH-07 | V1s, not MVPs: ship smaller, but polished. | This pass finishes three screens fully rather than touching every screen a little. | Scope | Method |
| DH-08 | Shipping the org: tabs owned by different teams drift apart; look at the whole app. (p. 37) | Exactly the problem part 2 fixes: Learn, Library and Settings were left on the old look. | Learn, Library, Settings | LE1, LI1, SE1 |
| DH-09 | Great products don't explain themselves: design, motion and short prompts instead of pop-overs and long onboarding. (p. 44) | No coach marks or tours; labels and the one next step carry it. | All | In Stufe |
| DH-10 | Teach patterns through exercises, not long rule lists. | **Partial conflict** with R9 (short explicit guide). Stufe already opens guides with try-first questions (R11) and keeps guides short; no change. | Guides | In Stufe |
| DH-11 | Make it fun: delight, humour and characters keep people engaged; "wholesome but unhinged". (pp. 48–57) | Stufe adds warmth through small moments (milestone lines, the pressed key, the step marker); no mascot or jokes about the learner. See Conflicts. | Summary, Today | DS9 |
| DH-12 | Culture, hiring, marketing stunts, monetisation, OKRs, the Green Machine's staffing steps. | **NA** to the interface. The Green Machine's "build, then set up feedback loops; double down on what works" matches RUI-03 and the PERF_LOG habit. | — | NA |

## S4. Designing Interfaces

The full mapping of all 94 patterns is in
[`../DESIGNING_INTERFACES_ANALYSIS.md`](../DESIGNING_INTERFACES_ANALYSIS.md).
Only the principles this redesign relies on are repeated here.

| ID | Principle and its reasoning | What it means for Stufe | Where | Decision |
|---|---|---|---|---|
| DI-01 | Keep the common 80% of tasks to zero or one jump; sign every decision point. (ch. 3) | Learn → topic → practise is two taps; keep it. | Learn | LE1 |
| DI-02 | Visual hierarchy with few focal points; a flow that ends at the finishing action. (ch. 4) | Topic page ends its action group with the primary button. | Topic | TO1 |
| DI-03 | Gestalt grouping and whitespace before boxes. | Fewer cards on Learn; group by space. | Learn | LE1 |
| DI-04 | Make actions visible, with plain verbs. (ch. 5) | "Practise this topic", "Read the guide". | Topic | TO1 |
| DI-05 | Preattentive cues doubled for colour-blind users. (ch. 6) | Same as RUI-34. | All | DS8 |
| DI-06 | Show choices instead of asking people to recall them; controls whose shape sets expectations. (ch. 7) | Settings keep sliders and segmented buttons. | Settings | In Stufe |
| DI-07 | Looks build trust; readability first, then mood through colour, type, space, shapes and repeated motifs. (ch. 9) | The step motif (Stufe = "step") repeats on Today and Learn. | Today, Learn | DS1, LE1 |
| DI-08 | Wayfinding: the current location is always visible. | The nav indicator and page titles; Learn marks the current step. | Nav, Learn | LE1 |

## S5. Hoo-Dini

| ID | Principle and its reasoning | What it means for Stufe | Where | Decision |
|---|---|---|---|---|
| HD-01 | Audit everything first (colours, type, icons, components) to find drift; break the UI into atoms, molecules and organisms. | The audit in `IMPLEMENTATION_AUDIT.md` lists components per screen. | Audit | Method |
| HD-02 | Even a strong brand drifts: icons of different sizes and weights, endless button styles. | Use one icon set (Material outlined) at fixed sizes; buttons only from the theme. | Icons, buttons | DS5, DS6 |
| HD-03 | Low contrast was found early; raise contrast and touch targets. **a11y** | Same as UIC-05, UIC-17. | All | DS8 |
| HD-04 | Principles for a system: consistent, intuitive, inclusive. | Used as the three checks in the verification matrix. | Audit | Verification |
| HD-05 | People search a component library more than they browse: name things the way people think of them. | Shared widgets get plain names (`StepMarker`, `StatChip`). | Code | DS1 |

## S6. Duolingo usability study

| ID | Principle and its reasoning | What it means for Stufe | Where | Decision |
|---|---|---|---|---|
| KH-01 | Heuristic violations found: user control and freedom, help, minimal design. | The audit checks those three per screen. | Audit | Verification |
| KH-02 | Losing all progress on leaving a lesson was the most trust-damaging behaviour; let people leave and resume. | Stufe saves every answer as it is given; leaving a session costs nothing (already). | Session | In Stufe |
| KH-03 | Condense end-of-lesson recaps into one screen. | Stufe has one summary screen (already). | Summary | In Stufe |
| KH-04 | Users want short contextual explanations, not restrictions on exploring. | Topic page subtitles explain each action in one line. | Topic | TO1 |
| KH-05 | Clear, labelled navigation icons beat ambiguous ones. | Nav icons always have labels (already). | Nav | In Stufe |

## S7. Duolingo path whitepaper

| ID | Principle and its reasoning | What it means for Stufe | Where | Decision |
|---|---|---|---|---|
| DW-01 | A linear path made the next step clear; learners on the path reached higher reading and listening scores than on the tree (tentative: different tests). | Supports marking one recommended next step on Learn. | Learn | LE1 |
| DW-02 | Review sessions and three difficulty levels were built into the path to give spacing and recall practice. | Stufe gets spacing from FSRS and recall from the ladder (R3, R5); no change. | Sessions | In Stufe |
| DW-03 | Session accuracy predicted proficiency; Duolingo keeps accuracy around 92–93% on purpose. | Stufe's FSRS target retention 0.90 sits in the same band; nothing to change. | SRS | In Stufe |
| DW-04 | Self-efficacy (belief in one's ability) correlated with proficiency. | Show progress as what the learner can now do ("Step 3 of 19", words secure), not only counts. | Learn, Progress | LE1 |
| DW-05 | About 20% turned listening or speaking off permanently, and speaking lagged. | Keep speaking on by default and the switch honest; no change in this pass. | Settings | In Stufe |
| DW-06 | Learners with less prior knowledge needed more sessions and scored lower; placement matters. | Note for the cloud plan (placement test); **NA** to this redesign. | — | NA |

## S8. Babbel 2015–2016

| ID | Principle and its reasoning | What it means for Stufe | Where | Decision |
|---|---|---|---|---|
| VB-01 | Learners felt overwhelmed by the complexity of language learning; they needed guidance about where they are and what comes next. | Same as DW-01: Learn shows the next step. | Learn | LE1 |
| VB-02 | A simple, playful way to move through course → chapter → lesson, with clear states for completed and unlocked lessons. | Learn rows show three states: not started, started (mastery), secure. | Learn | LE1 |
| VB-03 | Spaced-repetition timing drives review notifications. | Already: reminders carry the real due count. | Reminders | In Stufe |
| VB-04 | One cross-platform style guide: type, colour, components, motion specs; custom icons for lesson types. | Tokens + this library are that style guide. | Docs | DS1 |
| VB-05 | Onboarding, settings and notifications deserve the same design care as lessons. | Settings is in scope for part 2. | Settings | SE1 |

## S9. Babbel rebrand

| ID | Principle and its reasoning | What it means for Stufe | Where | Decision |
|---|---|---|---|---|
| TB-01 | Keep what people trust (Babbel's orange, its expertise) and modernise around it. | Keep Stufe's existing identity and extend it to the remaining screens instead of starting over. | All | DS1 |
| TB-02 | Help every team apply new styles so the product stays consistent. | Part 2 applies part 1's system to the remaining screens. | Learn, Library, Settings | LE1, LI1, SE1 |
| TB-03 | Animate exercises, loading and transitions to make practice feel alive. **motion** | Keep motion short (150–250 ms) and purposeful: the key press, verdict panel, step marker. | Session, Learn | DS9 |
| TB-04 | Streaks, daily tasks and badges were added for motivation. | Streak already (R10 amended); badges **not used** (R10: only real milestones as text). | — | In Stufe |

## S10. Memrise redesign

| ID | Principle and its reasoning | What it means for Stufe | Where | Decision |
|---|---|---|---|---|
| MR-01 | Goal-based word lists: vocabulary tied to what the learner wants to do. | Course units already have can-do goals; **NA** to the UI now. | — | NA |
| MR-02 | A personal dictionary of everything learned, trackable and under the learner's control. | That is Stufe's Library; keep its filters for state. | Library | In Stufe |
| MR-03 | Progress in real-world stages (recognised → understood → used). | Matches the item states new / learning / reviewing / mastered; show them consistently. | Topic, Library | TO2 |
| MR-04 | A motivation model that celebrates effort. | XP for first attempts, milestones (R10). | Summary | In Stufe |
| MR-05 | Public comments ask to repeat lessons, drill verb tenses, get streak credit for reviews, and complain about a promised update that did not arrive. | Stufe already credits reviews and lets topics be practised again; announce nothing before it ships. | — | In Stufe |

## S11. Behind the Design: Duolingo

| ID | Principle and its reasoning | What it means for Stufe | Where | Decision |
|---|---|---|---|---|
| AB-01 | "A fun and motivation company": fun is the core of their work. | **Conflict** with Stufe's rule that recall beats play (R10). See Conflicts. | — | DS1 |
| AB-02 | The path put everyone on a single route so equal effort leads to the same place. | Same as DW-01. | Learn | LE1 |
| AB-03 | Small character animations on correct answers are rewards in themselves. **motion** | Stufe rewards with a short verdict animation and haptics, no characters. | Feedback | In Stufe |

## S12. Server-driven UI

| ID | Principle and its reasoning | What it means for Stufe | Where | Decision |
|---|---|---|---|---|
| SD-01 | Describing screens from the server speeds up experiments and keeps versions consistent. | **NA**: Stufe is offline-first with no shop; screens ship in the app. | — | NA |
| SD-02 | A shared stylesheet of named appearance properties keeps components consistent across platforms. | Same idea as `StufeTokens`. | Tokens | In Stufe |

## S14. Tapworthy

Josh Clark, 2010. The full write-up, with every principle's PDF page,
reasoning, priority and check, is in
[`TAPWORTHY_DESIGN_PRINCIPLES_AND_APPLICATION.md`](TAPWORTHY_DESIGN_PRINCIPLES_AND_APPLICATION.md).
Only the rows that drive a change or a standing rule are repeated here.
Audit IDs (SE-, LI-) are in
[`STUFE_TAPWORTHY_UI_AUDIT.md`](STUFE_TAPWORTHY_UI_AUDIT.md).

| ID | Principle and its reasoning | What it means for Stufe | Where | Decision |
|---|---|---|---|---|
| TW-01 | Phones are used one-handed, half-attentively, in short sprints; fingers are blunt and miss. (ch. 1, p. 11–14, 21) | The session is such a sprint: every recurring tap must be big, low and hard to confuse. | Session | SE-1 – SE-4 |
| TW-03 | Content at the top, controls at the bottom, because the hand covers the bottom. (ch. 3, p. 122–127) | Choice options anchored to the bottom of the exercise. | Exercises | SE-2 |
| TW-04 | Only about a third of the screen is easy for the thumb; frequent actions there, rare and data-changing ones out of reach. (ch. 3, p. 96–99) | "Don't know" (grades Wrong) moved away from Check; the close ✕ stays top-left. | Typed exercises | SE-1, SE-8 |
| TW-05 | Primary controls never scroll away and stay in the same place each time. (ch. 3, p. 130–140; p. 347) | Options in a fixed place on every item; Check disabled, not hidden. | Exercises | SE-2, SE-6 |
| TW-06 | Full-width controls are fair to both hands; a mirror setting is rarely worth it. (ch. 3, p. 100–103) | Continue full width. | Feedback | SE-3 |
| TW-07 | 44 pt (≈ 7 mm; 48 dp on Android) minimum; spacing matters as much as size. (ch. 3, p. 104–110) | 48 dp everywhere; grade buttons 8 dp apart. | Flashcards | SE-4 |
| TW-12 | Make slips hard; destructive actions red and far away; undo beats confirmation. (ch. 5, p. 264–287; ch. 8, p. 422–424) | Red destructive dialog buttons; "I knew it" is the undo. | Dialogs, feedback | LI-1 |
| TW-14 | Sound restrained, never the only cue, and optional. (ch. 3, p. 111–121; ch. 8, p. 425–429) | Confirms part 3's sound switch and phone-setting haptics. | Session | In Stufe |
| TW-25 | Alerts only when needed; calm question titles; the safe choice is the default. (ch. 10, p. 449–455) | Same as TW-12 for dialogs. | Dialogs | LI-1 |

## S15–S17. Typography

Practical Typography (Butterick), Detail in Typography (Hochuli) and Thinking with Type (Lupton), with the two Refactoring UI chapters (S1) that the notes also use. Written 2026-12-09. One row per rule in [`TYPOGRAPHY_BOOKS_NOTES.md`](TYPOGRAPHY_BOOKS_NOTES.md) (rule *n* is `TYP-nn`). The checklist with files is in [`TYPOGRAPHY.md`](TYPOGRAPHY.md).

| ID | Principle and its reasoning | What it means for Stufe | Where | Decision |
|---|---|---|---|---|
| TYP-01 | Four choices decide how text looks: size, line spacing, line length and font (Butterick, summary of key rules). | Each is set once, in one place, and not per screen. | Theme (`StufeTypeScale`, `StufeText` in `lib/core/theme/stufe_type.dart`) | In Stufe |
| TYP-02 | Line spacing of 120–145% of the size; lighter faces and long lines want more (Butterick, Hochuli). | Body roles use 1.40 to 1.44; headings are tighter on purpose. The dark theme adds at most 0.02 (a convention, not measured). | All text (`test/core/type_scale_test.dart` checks 1.20–1.45 for reading roles) | In Stufe |
| TYP-03 | Line length 45–90 characters; German words are longer, so German wants a slightly longer line (Butterick, Hochuli). | On a phone the line is fixed by the screen. Tablets cap the reading width. | Word detail, Session (`StufeTokens.readingMaxWidth` (640) and `sessionMaxWidth` (560)) | In Stufe |
| TYP-04 | Phone lines are 30–40 characters, below the range: keep paragraphs short and use the snug end of line spacing. | Explanations are short; body height is 1.40, not more. | Guide, Feedback (`bodyMedium`, `bodyLarge`) | In Stufe |
| TYP-05 | Phone body text works at 15–17sp. | `bodyMedium` is 15sp, `bodyLarge` and the instruction line 17sp. | All text (`StufeScale`) | In Stufe |
| TYP-06 | Compare x-heights when pairing fonts; adjust size if they differ (Butterick, Lupton). | Source Serif 4 (0.475) and Source Sans 3 (0.486) match by their OS/2 values; no size correction needed. | Fonts (`docs/research/TYPOGRAPHY.md`) | In Stufe |
| TYP-07 | Combine size, weight and colour for hierarchy, not size alone (Refactoring UI). | Roles differ by size plus weight or colour; secondary text is muted ink. | All text (`StufeTypeScale`) | In Stufe |
| TYP-08 | Two weights are enough (Refactoring UI). | Sans 400 and 600 only. The serif has 400, italic and 600 (text) and 500 and 600 (display). | Fonts (`pubspec.yaml`; `test/core/no_stray_type_test.dart` forbids `w700` and heavier) | In Stufe |
| TYP-09 | De-emphasise with lighter colour, not a tiny size (Refactoring UI). | Glosses, helper text and the date line use `inkMuted`. | Library rows, Today (`inkMuted`; contrast test) | In Stufe |
| TYP-10 | Emphasise by de-emphasising what competes (Refactoring UI). | Today's date line is 20sp muted, so the 28sp sentence leads. Two 28sp lines did not separate on the emulator. | Today (`TodayHeader`; `DECISIONS.md` 2026-12-09) | In Stufe |
| TYP-11 | Labels are a last resort: drop them where the value explains itself; keep them quieter than the value (Refactoring UI). | Word detail lost its Plural, Example, Topic and Pattern labels. "Past" stays as a quiet eyebrow. | Word detail (`_Line` in `word_detail_page.dart`) | In Stufe |
| TYP-12 | A section title can be small: document structure and visual size are separate (Refactoring UI). | Section labels are 14sp small-caps eyebrows. | Settings, Topic, Today (`labelSmall`) | In Stufe |
| TYP-13 | Choose sizes by hand from a short list (Refactoring UI). | Nine sizes plus the 14sp eyebrow; the German example role is 18sp (see TYPOGRAPHY.md). | Theme (`StufeScale.sizes`) | In Stufe |
| TYP-14 | At most three cues per level, applied the same way; name styles by role (Lupton). | Every style is a role (`headword`, `lemma`, `eyebrow`), not a look; no screen sets its own. | Theme (`test/core/no_stray_type_test.dart`) | In Stufe |
| TYP-15 | Small size differences look timid; strong contrast looks decided (Lupton). | Neighbouring roles differ by at least about 15% or by weight plus colour: 56 / 17 in the session, 28 / 20 on Today. | Session, Today (`StufeScale`) | In Stufe |
| TYP-16 | Headings: two levels, no all caps for sentences, no title case, no underline, no centred headings (Butterick). | UI strings are sentence case; `toUpperCase()` is banned in widgets; titles are left aligned. Underline stays only where it marks a letter or ending the learner must see (see TYPOGRAPHY.md). | All screens (`test/core/no_stray_type_test.dart`) | In Stufe, one exception |
| TYP-17 | Button pyramid: one solid primary, outline or soft secondary, tertiary as a link (Refactoring UI). | Topic: solid "Practise this topic", outline "Read the guide". Feedback: solid Continue, text buttons Rule and I knew it. | Topic, Feedback (`app_theme.dart` button themes) | In Stufe |
| TYP-18 | Bold or italic, never both, and rarely (Butterick). | Markup bold is 600; German emphasis and example sentences are italic; nothing is both. | Feedback, Guide (`parseMarkup`) | In Stufe |
| TYP-19 | All caps and small caps are for short labels and need 5–12% tracking (Butterick, Hochuli). | Eyebrows only, +0.8 at 14sp (5.7%). | Section labels (`labelSmall`) | In Stufe |
| TYP-20 | Use real small caps from the font, not shrunk capitals (Butterick, Hochuli). | `smcp` and `c2sc` are in both families and enabled by `FontFeature`. | Eyebrows (`test/content/font_coverage_test.dart` reads the GSUB features) | In Stufe |
| TYP-21 | A caps abbreviation in running text is too loud: use small caps or a smaller size (Hochuli). | "XP" is in 13sp chips. In running prose "XP" and "TTS" are still capitals: not done. | Strings (`strings.dart`) | Open |
| TYP-22 | Lining, tabular figures for tables, stats and counters (Hochuli, Butterick). | Stufe Sans default figures are tabular lining; a test checks every digit has the same advance. | XP, streak, axes, sliders (`test/core/tabular_figures_test.dart`) | In Stufe |
| TYP-23 | Oldstyle figures suit running text; lining figures look restless there (Hochuli). | **NA**: the fonts' default figures are lining and the app has no running text with figures that need oldstyle. | — | NA |
| TYP-24 | A single standard set of figures sized for text is fine (Butterick). | Same as TYP-22. | — | In Stufe |
| TYP-25 | Curly quotes and apostrophes, never straight (Hochuli, Butterick). | UI strings use “ ” and ’; German quotes use „ “. Some course hints in `assets/content` still hold straight quotes; content is not edited here. | strings.dart, content (`test/core/strings_typography_test.dart`) | In Stufe, content open |
| TYP-26 | Real ellipsis character (Butterick). | Strings use `…`; the test rejects `...`. | strings.dart (`test/core/strings_typography_test.dart`) | In Stufe |
| TYP-27 | Hyphen, en dash and em dash are three marks (Butterick). | The en dash is used for ranges and "–" for empty values; `--` is rejected. | strings.dart (`test/core/strings_typography_test.dart`) | In Stufe |
| TYP-28 | No-break space between a number and its label (Butterick). | `nb()` joins "10 XP", "Step 1", "5 min"; `balanceTail` joins the last two words of headlines. | Today, Progress, Library, Feedback (`lib/core/text/text_helpers.dart`) | In Stufe |
| TYP-29 | Some marks need a little space before them in some fonts; check by eye (Butterick). | Checked by eye on the emulator; no change was needed. | — | Checked, no change |
| TYP-30 | One space between sentences (Butterick). | The strings test rejects double spaces. | strings.dart (`test/core/strings_typography_test.dart`) | In Stufe |
| TYP-31 | Keep kerning on (Butterick). | Flutter's default is on and is not changed. | All text | In Stufe |
| TYP-32 | Ragged right; justified text needs a long line and hyphenation (Hochuli, Butterick). | No `TextAlign.justify` anywhere. | All text (`test/core/no_stray_type_test.dart`) | In Stufe |
| TYP-33 | Centre only very short text (Hochuli, Lupton). | Centred: the session prompt word, the tile letter, one short hint line. Paragraphs are left aligned. | Session, Tables (by review) | In Stufe |
| TYP-34 | Avoid single words alone on a line, stair-step rags and rivers (Hochuli). | `balanceTail` on headlines; rivers are not an issue in ragged-right text. | Today, Guide (`lib/core/text/text_helpers.dart`) | In Stufe |
| TYP-35 | Small sizes need slightly more letter spacing, large sizes slightly less (Hochuli, Lupton). | `bodySmall` +0.1, `labelMedium` +0.2; display roles −0.2 to −0.5. | Theme (`StufeTypeScale`) | In Stufe |
| TYP-36 | One font per paragraph; two families are fine; pair by designer and x-height (Butterick, Lupton). | German is Source Serif 4, everything else Source Sans 3 (Stufe Sans); one family per string. | All text (`GermanText`; `test/core/german_rule_test.dart`) | In Stufe |
| TYP-37 | All caps lose word shape; German capital nouns can sit a little low (Hochuli). | All caps are not used. Lowering capitals in the font is **NA**: it would need a custom font build. | — | Partly NA |
| TYP-38 | For text people must read, choose familiar letter shapes (Hochuli). | Both families are conventional text faces. | Fonts | In Stufe |
| TYP-39 | Reference works use bold, italic, small caps and fixed punctuation for fixed jobs (Hochuli). | Word detail: headword, gender badge, IPA in brackets, plural, italic example with gloss. | Word detail (`word_detail_page.dart`) | In Stufe |

## Overlaps

- **Systems over one-off values**: RUI-08, RUI-18, RUI-23, UIC-02, UIC-26, HD-01, HD-02, VB-04, SD-02. One rule in Stufe: every value comes from the tokens or the text theme.
- **One clear next step**: RUI-09, RUI-16, DI-02, DH-04, DW-01, VB-01, AB-02, and T8 in `RESEARCH.md`.
- **Never colour alone**: RUI-34, DI-05, UIC-05, HD-03, R6.
- **Remove, don't add**: RUI-17, RUI-40 (fewer borders), UIC-04, DH-07, KH-03.
- **Consistency across tabs**: DH-08, HD-02, TB-02, UIC-26.

## Conflicts between sources

1. **Juicy and fun-first (DH-03, DH-11, AB-01) vs a calm notebook (RUI-05, RESEARCH R10).**
   Duolingo's bright, rounded, character-led look serves a product that
   calls itself "a fun and motivation company". Stufe's brief puts
   recall and honest progress first and bans guilt, hearts and leagues
   (R10). Refactoring UI says the personality must fit the audience and
   stay consistent, and warns against copying a competitor (RUI-07).
   **Decision:** keep the ink-on-paper identity built in part 1. Take
   from Duolingo the *reasons* for delight (it keeps people coming back)
   and deliver it through short motion, a pressed-key feel, the step
   motif and real milestones, not a mascot or a candy palette. (DS1, DS9)
2. **Path vs tree (DH-04, DW-01, AB-02 vs DI "Safe Exploration", R8).**
   Duolingo forced one order; its report links that to better outcomes,
   but tentatively. Stufe's adult learner may want to jump to a topic,
   and interleaving across topics is part of Stufe's method (R8).
   **Decision:** keep every topic open, but mark one recommended next
   step on Learn, the same step Today shows. (LE1)
3. **Teach by doing vs explicit rules (DH-10 vs R9, R11).** Duolingo
   avoids rule explanations; the research in `RESEARCH.md` supports a
   short explicit guide before practice. **Decision:** keep guides, keep
   them short and open them with try-first questions. No change.
4. **Gradients and layered shadows (UIC-11, UIC-12) vs flat depth
   (RUI-37).** Both books allow either; mixing them would break
   RUI-06's consistency. **Decision:** flat; depth from lightness and one
   solid shadow on pressable keys. (DS4)
5. **Badges (TB-04) vs R10.** Babbel added badges; R10 allows only real
   milestones as text. **Decision:** no badges.
