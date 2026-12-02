# Rounds, deadlines, and the availability window

Source: Регламент НОИТ 2026–2027, „График на провеждане", pages 14–17. These are the official
2026–2027 dates. The commission may still move them; check `https://edusoft.fmi.uni-sofia.bg`.

---

## Three rounds

**Общински** → **Областен** → **Национален**

Up to **15 projects per direction** in groups V–VII and VIII–X advance to the national round
(at most 100 in total), selected by the national commission from the regional protocols,
documentation and uploaded material.

---

## Deadlines 2026–2027

| Date | Who | What |
|---|---|---|
| 7 Nov 2026 | Национална комисия | Registration opens; list of coordinating schools published |
| **до 12 Dec 2026** | **Ученик** | **Register the идеен проект on the olympiad site** (in Bulgarian) |
| 13 Dec 2026 | Национална комисия | Sends every РУО the list of registered projects |
| до 15 Dec 2026 | Училищна комисия / ученик | School commission checks registrations; student presents the printed annotation, answers questions, fixes gaps |
| 16 Dec 2026 | Училищна комисия | Sends protocols to the училище координатор |
| 21 Dec 2026 | Училище координатор | Consolidated protocol to `edusoft@fmi.uni-sofia.bg` |
| до 21 Dec 2026 | Национална комисия | Publishes the IT test syllabus (конспекти) and a sample test |
| 9 Jan 2027 | Национална комисия | Publishes the full list admitted to the next round |
| 30 Jan 2027 | Национална комисия | Opens electronic project submission for the областен кръг |
| **до 25 Feb 2027** | **Ученик** | **Приложение 1 + декларации 2, 3 и 4 — on paper — to the school commission** |
| до 27 Feb 2027 | Училищна комисия | Passes paper sets to the coordinating school |
| 28 Feb 2027 | Училище координатор | Defence schedule to the national commission |
| **до 1 Mar 2027** | **Ученик** | **Upload source code, executables, documentation and all project files to edusoft.fmi.uni-sofia.bg** |
| 2 Mar 2027 | Национална комисия | Sends project links to each РУО |
| **до 6 Mar 2027** | **Областна комисия / ученик** | **Public defence before the regional commission** |
| 10 Mar 2027 | Областна комисия | Consolidated protocols (Приложение 7) to the national commission and МОН |
| 17 Apr 2027 | Национална комисия | Publishes the list admitted to the national round |
| 5 May 2027 | Национална комисия | Publishes the programme — test start time, defence schedule |
| **8 May 2027** | **Ученик** | **National round: IT test (1 astronomical hour) + project defence (20 min incl. questions)** |
| 11 May 2027 | Национална комисия | Winners and laureates announced |

The AI declaration (Приложение 5) and the Приложение 4 declaration travel with the project at
every submission and are updated with every new version.

Updates are possible between the admitted-projects announcement and the start of the national round:
the updated archive must contain the same documentation plus a scanned copy of Приложение 4.

---

## The availability window — a disqualification condition

> поне една седмица преди началото на областния кръг и поне един месец след завършване на финалния
> кръг на Олимпиадата

For „Софтуерни приложения" section II.2 adds: internet applications must be reachable „от
регистрацията за областния кръг до завършването на националния кръг". On the 2026–2027 calendar
that means from **30 Jan 2027** (electronic submission opens) to at least **8 Jun 2027** — about
**nineteen weeks** of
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
