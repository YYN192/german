# Scoring bands and report format

## Important caveat about this allocation

The regulation gives **block totals only** (20 / 25 / 35 / 20). It does not assign points to
individual bullets — a real commission scores each block holistically. The per-bullet allocation
below is **authored for this tool** so that scoring is repeatable and regressions are detectable
across runs. State this in every report. Do not present these sub-totals as official.

---

## Общи характеристики — 20

| Criterion | Max |
|---|---:|
| Оригиналност на темата и/или решението | 4 |
| Яснота, комплексност и значимост на целите | 3 |
| Пълнота на предоставената функционалност | 4 |
| Степен на завършеност, достоверност, актуалност | 4 |
| Приложимост | 3 |
| Нови технологии или иновативен начин | 2 |

*Достоверност* is where fabricated numbers, invented users, or unsupported performance claims cost
points. An explicit "not measured" is worth more than an unsourced figure.

## Проектиране — 25

| Criterion | Max |
|---|---:|
| Технологии: използват се по предназначение | 3 |
| Технологии: покриват изискванията на задачата | 3 |
| Технологии: използват се ефективно | 2 |
| Архитектура: добре структурирани слоеве и модули | 3 |
| Архитектура: **разделяне на визуализацията от бизнес логиката** | 3 |
| Архитектура: осигурява стабилност и сигурност | 2 |
| Архитектура: използва се ефективно | 2 |
| UI/UX: ясна навигация | 3 |
| UI/UX: естетическо оформление | 2 |
| UI/UX: взаимодействие с потребителя | 2 |

## Реализация — 35

| Criterion | Max |
|---|---:|
| Именуване на програмни единици | 3 |
| Подреденост, четливост, **наличие на коментари** | 3 |
| Спазване на стандарти, защита на данни, валиден код | 3 |
| Ефективно използване на ресурсите | 2 |
| Бързо действие — оптимизация на ниво изпълнение | 3 |
| **Лесна инсталация и експлоатация** | 3 |
| Стабилност и сигурност, **защита от популярни атаки** | 4 |
| Адекватна обработка на грешки и непредвидени събития | 2 |
| **Автоматични тестове** (IV.2) | 2 |
| **Система за контрол на версиите + предоставен достъп** (IV.2) | 2 |
| UI/UX: разпределение на компонентите | 2 |
| UI/UX: **авторски компоненти и дизайн** | 3 |
| UI/UX: лесно четене, въвеждане, възприемане | 1 |
| UI/UX: **книжовно-езикови норми** | 1 |
| UI/UX: **съвместимост, разделителна способност, цветови режими** | 1 |

## Представяне и защита — 20

| Criterion | Max |
|---|---:|
| Валидиране и верифициране (доказателства от тестване) | 4 |
| Потребителска документация | 3 |
| Документацията за НОИТ (Приложение 1) | 4 |
| Рекламни материали | 3 |
| Представяне (поведение, време, акценти) | 3 |
| Защита (отговори, аргументи) | 3 |

---

## Band definitions for any single criterion

| Share of max | Meaning |
|---|---|
| 100% | Fully met, verified by running or observing it. No caveats. |
| ~75% | Met, with a named gap that does not undermine the criterion. |
| ~50% | Partially met. Works in the happy path only, or covers some cases. |
| ~25% | Token presence. A stub, a single instance, or a claim with thin evidence. |
| 0% | Absent, unverifiable, or evidenced only by a plan. |

Round down. When genuinely uncertain, award the lower band and say what evidence would raise it.

---

## Status tag — required on every criterion

| Tag | Meaning |
|---|---|
| `EARNED` | Points awarded. Must cite evidence. |
| `NOT-YET-BUILT` | Out of scope for the current gate. Expected. Not a defect. |
| `DEFICIENT` | Built, but does not meet the criterion. Must say what is wrong. |
| `REGRESSED` | Earned in a previous report, lost in this one. **Report first, above everything.** |

---

## Report file format

Write to `<root>/docs/grading/NOIT-<YYYY-MM-DD>-<short-sha>.md`.

```markdown
# НОИТ оценка — <date> — <short-sha>

Direction: „Софтуерни приложения" · Group: VIII–X · Protocol: Приложение 6в (+ IV.2)
Baseline regulation: 2025–2026 (2026–2027 unpublished — historical baseline only)
Graded against commit <full-sha>, working tree <clean|N uncommitted files>

## ⚠ РЕГРЕСИИ
<list every REGRESSED criterion, or "Няма." — this section is always first>

## Дисквалификационна проверка
<the six-item table from mandatory-requirements.md>
ВЕРДИКТ: <…>

## Точки

| Блок | Точки | Макс. |
|---|---:|---:|
| Общи характеристики | | 20 |
| Проектиране | | 25 |
| Реализация | | 35 |
| Представяне и защита | | 20 |
| **Общо** | | **100** |

Промяна спрямо <previous report or "първа оценка">: <+N / −N / n/a>

## Подробно

### Общи характеристики (N/20)
| Критерий | Точки | Статус | Доказателство / причина |
|---|---:|---|---|
<one row per criterion; evidence must be a file path, command output, test name, or URL>

<repeat for each block>

## Какво струва най-малко за най-много точки
1. <fix> — +N т. — ~Xh — <why it is cheap>
2. …
3. …

## Ограничения на тази оценка
- Per-bullet point allocation is authored by this tool; the regulation gives block totals only.
- The project is 50% of the individual result; the one-hour IT test is the other 50%.
- The final 2–6 mark is relative to the average of the top three projects. No mark is predicted here.
- <anything that could not be verified, and why>
```

## Prohibited in the report

- Any predicted оценка (2, 3, 4, 5, 5.50, 5.75, 6).
- Any point awarded to a plan, a TODO, a roadmap entry, or anything under `docs/handoff/`.
- Encouraging framing that inflates a score ("nearly there", "essentially complete").
- Comparison to other competitors' projects — you have no data on them.
