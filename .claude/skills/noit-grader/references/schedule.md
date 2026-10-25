# Rounds, deadlines, and the availability window

Source: Регламент НОИТ 2025–2026, section III.2 (График на провеждане), pages 13–16.

**The 2026–2027 dates are unpublished.** Treat the pattern below as the expected shape, shifted by
roughly one year. Never state a 2026–2027 date as fact. Official source when published:
`https://edusoft.fmi.uni-sofia.bg`.

---

## Three rounds

**Общински** → **Областен** → **Национален**

Up to **15 projects per direction** advance to the national round, selected by the national
commission from the regional protocols, documentation, and uploaded material.

---

## Pattern of deadlines (2025–2026 actuals)

| Date | Who | What |
|---|---|---|
| 7 Nov 2025 | Национална комисия | Registration opens; list of coordinating schools published |
| **до 12 Dec 2025** | **Ученик** | **Register the идеен проект on the olympiad site** |
| 13 Dec 2025 | Национална комисия | Sends every РУО the list of registered projects |
| до 15 Dec 2025 | Училищна комисия / ученик | School commission checks registrations; student presents printed annotation and answers questions |
| 16 Dec 2025 | Училищна комисия | Sends protocols to the училище координатор |
| 21 Dec 2025 | Училище координатор | Consolidated protocol to `edusoft@fmi.uni-sofia.bg` |
| до 21 Dec 2025 | Национална комисия | Publishes the IT test syllabus (конспекти) and a sample test |
| 9 Jan 2026 | Национална комисия | Publishes the full list admitted to the next round |
| 30 Jan 2026 | Национална комисия | Opens electronic project submission for the областен кръг |
| **до 25 Feb 2026** | **Ученик** | **Приложение 1 + декларации 2, 3 и 4 — on paper — to the school commission** |
| до 27 Feb 2026 | Училищна комисия | Passes paper sets to the coordinating school |
| 28 Feb 2026 | Училище координатор | Defence schedule to the national commission |
| **до 1 Mar 2026** | **Ученик** | **Upload source code, executables, documentation and all project files to edusoft.fmi.uni-sofia.bg** |
| 2 Mar 2026 | Национална комисия | Sends project links to each РУО |
| **до 7 Mar 2026** | **Областна комисия / ученик** | **Public defence before the regional commission** |
| 10 Mar 2026 | Областна комисия | Consolidated protocols (Приложение 5) to the national commission and МОН |
| 17 Apr 2026 | Национална комисия | Publishes the list admitted to the national round |
| 6 May 2026 | Национална комисия | Publishes the programme — test start time, defence schedule |
| **9 May 2026** | **Ученик** | **National round: IT test (1 astronomical hour) + project defence (20 min incl. questions)** |
| 12 May 2026 | Национална комисия | Winners and laureates announced |

Updates are possible between the admitted-projects announcement and the start of the national round:
the updated archive must contain the same documentation plus a scanned copy of Приложение 4.

---

## The availability window — a disqualification condition

> поне една седмица преди началото на областния кръг и поне един месец след завършване на финалния
> кръг на Олимпиадата

On the 2025–2026 calendar that means roughly **28 Feb → 9 Jun** — about **fourteen weeks** of
continuous public availability. The project must be reachable **at any time of checking** during
that window.

Grading implications:
- A signed-out HTTP request must land on the application, not a hosting provider's login page.
- The URL in the documentation must be the live one.
- Plan hosting continuity across the whole window, including free-tier limits and any sleep or
  idle-suspend behaviour.

---

## The other 50%

The national result is **50% test, 50% project**:

> Теглото на теста в крайната оценка на всеки един участник в националния кръг на олимпиадата е
> 50%. Останалите 50% се формират от качествата, представянето и защитата на разработения проект.

The test runs **one astronomical hour** on an electronic platform. Final test questions are **not
published**, but the syllabus (конспект) and a sample variant are published around late December.
Test preparation must be tracked separately from development hours.

## Final mark

Relative to the top three, not absolute:

- **Отличен 6** — first place, and anyone with ≥90% of the average points of the top three
- **Отличен 5.75** — 85% to <90% of that average
- **Отличен 5.50** — 75% to <85% of that average
- Много добър and Добър assigned analogously

This is why the grader must never predict a mark: the same 78/100 could be a 6 or a 5 depending
entirely on the other fifteen projects.

---

## Defence timing

**20 minutes total, including questions.** Any rehearsal plan that runs the presentation to 20
minutes and then adds Q&A on top is over time. Build the presentation to about 15 minutes and
reserve 5 for the commission.

Also scored at the regional round: *"спазването на регламента за време, начина на изказване,
контакта с публиката, точността при отговарянето на въпроси, адекватната реакция при задаване на
въпроси, подходящото поведение при технически проблем"* — including how the author handles a
technical failure. A prepared fallback (recording, local build) is worth points, not an admission
of weakness.
