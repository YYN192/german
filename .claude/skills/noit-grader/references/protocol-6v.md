# Приложение 6в — „Софтуерни приложения" scoring protocol

Source: Регламент НОИТ 2026–2027, Приложение 6в, page 31 (unchanged from 2025–2026). Transcribed verbatim below, then
annotated. Total **100 points**, filled in by a three-member commission.

> Протокол за оценка на проект в направление „Софтуерни приложения" с рег. № ………

---

## Общи характеристики — 20 т.

- Оригиналност на избраната тема и/или на предложеното решение
- Яснота, комплексност и значимост на поставените цели
- Пълнота на предоставената функционалност
- Степен на завършеност, достоверност, актуалност
- Приложимост
- Използват се нови технологии или по иновативен начин

## Проектиране — 25 т.

**Подходящо избрани технологии**
- използват се по предназначение
- покриват изискванията на задачата
- използват се ефективно

**Подходящо избрана архитектура**
- добре структурирани слоеве и програмни модули
- разделяне на визуализацията от бизнес логиката
- осигурява стабилност и сигурност
- използва се ефективно

**Потребителски интерфейс и изживяване (UI / UX)**
- ясна навигация или откриване на нужната функционалност
- естетическо оформление
- взаимодействие с потребителя

## Реализация — 35 т.

**Качество на изпълнението**
- Именуване на програмни единици (променливи, функции и др.)
- Подреденост и четливост на кода и наличие на коментари
- Спазване на стандарти, защита на данни, валиден код
- Ефективно използване на ресурсите

**Качество на системата**
- Бързо действие — оптимизация на кода на ниво изпълнение
- Лесна инсталация и експлоатация
- Ниво на стабилност и сигурност, защита от популярни атаки
- Адекватна обработка на грешки и непредвидени събития

**Потребителски интерфейс и изживяване (UI / UX)**
- Разпределение на компонентите
- Авторски компоненти и дизайн
- Лесно четене, въвеждане и възприемане на информацията
- Спазени са книжовно-езиковите норми
- Съвместимост, разделителна способност на екрана, цветови режими

## Представяне и защита на проекта — 20 т.

- валидиране и верифициране (доказателства от тестване)
- наличие на потребителска документация
- добре структурирано описание на системата (документацията за НОИТ)
- рекламни материали (рекламен сайт, социални мрежи, стикери и д.р.)
- представяне (поведение, спазване на време, акцент върху важните неща)
- защита (отговаряне на въпроси, представяне на аргументи)

---

## Two additions from section IV.2 that are NOT in the 6в table

Regulation IV.2 (page 11) describes the same 35-point Реализация block as covering:

> качество, код, стандарти, **автоматични тестове**, **използване на система за контрол на
> версиите (предоставен акаунт за достъп)**, ресурси, ефективност, бързо действие, обработване на
> грешки, графично оформление

Neither *автоматични тестове* nor *система за контрол на версиите* appears in the 6в bullet list.
They **do** appear explicitly in the 6д, 6е and 6ж protocols (the XI–XII directions) under
"Качество на системата". They were omitted from 6в and 6г.

**Grade against both documents.** Score automated testing and version control inside Реализация.
The jury has the general construction in front of it even when the protocol table omits the bullets,
and a project with no tests and no accessible repository will lose points somewhere in those 35
regardless of which sheet is used.

Note the parenthetical: *предоставен акаунт за достъп*. Version control scores only if the jury is
actually **given access**. A private repository with no access granted earns nothing.

---

## Annotations that matter for Stufe

**„разделяне на визуализацията от бизнес логиката"**: rewards the feature-first layer rule:
`lib/features/*/domain` imports neither Flutter nor drift, widgets hold no business logic (Cubits and
BLoCs do), repositories return `Result`. Checkable mechanically: grep the imports of `domain/`, and
the analyzer at 0 issues.

**„защита от популярни атаки"**: before phase C2 the evidence is the offline design (no `INTERNET` in
the release APK, checked by `tool/ci/check_release_apk.sh`), the secret scan (gitleaks) and OSV. From
C2 on: passing negative tests for row-level security (a learner cannot read another learner's rows,
a learner cannot publish content), sign-in rate limits, and no service key in the client. Evidence is
passing tests, not a threat-model document.

**„Лесна инсталация и експлоатация"**: an APK that installs on a clean Android phone from a written
guide, verified by someone other than the author, and the Google Play listing once it exists.

**„Спазени са книжовно-езиковите норми"**: the interface is English and the course is German; both
must be correct, and the documentation for the jury (Bulgarian) must follow the literary norms.
Unreviewed machine translation loses points. Requires a proofread pass by a fluent reader.

**„Съвместимост, разделителна способност на екрана, цветови режими"**: colour modes are scored.
Evidence: light and dark themes, 1.0x and 2.0x text scale, phone and wide layouts, all covered by
widget tests (`test/features/today/today_page_test.dart` and similar), plus the web version from
phase C6.

**„Авторски компоненти и дизайн"**: own components and design are rewarded over stock UI kits.
Stufe's theme tokens and custom widgets (`lib/core/theme`, `lib/core/widgets`) are the evidence;
Material defaults left as they are score worse.

**„Степен на завършеност, достоверност, актуалност"**: *достоверност* (credibility) punishes
fabricated metrics, invented users, and unsupported claims harder than missing features. An honest
"not yet measured" beats an unsourced number. `docs/PERF_LOG.md` holds every measurement with its
commit and device.
