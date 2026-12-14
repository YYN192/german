# Stufe brand plan, first draft (2026-12-07)

A starting identity for the НОИТ poster and later the app. It is a
proposal: the font and palette reach the app only after Yavor approves
them (a bundled font is a change to the app, logged in DECISIONS).
Made with the `frontend-design` skill; the vision is `docs/VISION.md`.

## Where the look comes from

Spaced repetition began on paper, in Germany: Sebastian Leitner's card
box (*Lernkartei*, 1972) moved each index card forward when you knew it
and back when you did not. German pupils write in squared notebooks
(*Karopapier*, 5 mm squares) with blue school ink. Stufe's look takes
those three things: **index cards, squared paper, blue ink**. The steps
the climber goes up are stacked index cards with real course words on
them. That is "paper" with a reason, and it says what the app does.

## Tokens

| Name | Hex | Use |
|---|---|---|
| Karo paper | `#F5F7F6` | Background: cool white, not cream |
| Karo line | `#D3DEE6` | The 5 mm grid |
| Ink | `#1B2232` | Text: blue-black fountain-pen ink |
| School blue | `#2C4FD0` | The one accent: the climber, the drawn curve, links |
| Card | `#FFFFFF` | Index cards, with a 1 px rule `#E6E1D6` |
| der / die / das | `#1F5AA6` / `#B3261E` / `#2B7432` | Only on the card's top strip, the same colours the app uses for gender |

Type: **Jost** (OFL, covers German and Cyrillic), one family. It descends
from Futura, the German geometric type of the 1920s, which fits a German
course with an engineer's precision. Heavy (800) for the wordmark,
regular (400) for text, italic for the Bulgarian line. Sentence case
everywhere; no all-caps labels.

## Poster layout (A3 portrait)

The two lines under the wordmark changed on 2026-12-13 (#96). The poster's
PDF and PNG still show "German, step by step." until they are rendered again.

```
+------------------------------------------+
| Stufe                      [card mark]   |  wordmark, huge, left
| One step ahead of forgetting.            |
| Една стъпка пред забравата.              |
|                                          |
|                     ┌die Stufe┐  ⚑       |
|            ┌das Buch┐  ladder+climber    |  the one bold element:
|   ┌der Mond┐                             |  a staircase of index cards
|                                          |
|  ~~\__/~~\___/~~~\_____/~~~~~~~~~~        |  forgetting curve drawn in
|  "brings each word back just before..."  |  school-blue ink on the grid
|                                          |
|  plain facts, left column | right column |
|  footer: НОИТ, names, school             |
+------------------------------------------+
```

Everything is left-aligned to the 5 mm grid. The staircase is the
memorable part; the rest stays quiet.

## Checked against generic AI design

The first poster (same day) had five generic tells. What changed:

- Cream background with a high-contrast serif and a red accent → cool
  squared paper, Jost, one blue accent.
- Three identical rounded cards numbered 01/02/03 that were not a
  sequence → plain text columns; the only cards are the index cards,
  which are the subject.
- An all-caps tracked label and "A · B · C" strings → removed.
- A sun and hills as decoration → removed; the forgetting curve replaces
  them and explains the method.
- Step labels A1–B2 as big serif numbers → small handwritten-style level
  marks in the card corners.

## Copy rules

Plain claims we can support: FSRS, the scheduler Anki uses; two tracks
to A2; free and offline; an AI tutor with Stufe Plus. No user numbers,
no ratings, no "best". German on the poster comes only from the course
content (`assets/content`).
