# Ръководство за журито: Stufe (НОИТ 2026/27, рег. № 221)

Този файл е входна точка за комисията. Той не повтаря документацията, а
казва къде да намерите доказателство за всяко изискване на Регламента.
Съставен е на 2026-12-10. Датите в таблиците, към които води, показват
кога е проверено всяко твърдение.

**Проект:** Stufe, самоучител по немски език за Android. Курсът е
изграден върху интервално повторение (алгоритъм FSRS) и кратки
упражнения. Приложението работи изцяло без интернет и без акаунт.
Упражнението „Say it“ ползва разпознаването на реч на телефона, което не
е част от Stufe и може да изпрати изговореното на онлайн услуга
(`documentation.md`, „Мрежа и лични данни“).
Направление „Софтуерни приложения“, група VIII–X клас.

**Хранилище:** https://github.com/YYN192/german (публично, лиценз GPL-3.0).

## 1. Проверка за 10 минути

| Стъпка | Какво да направите | Къде е описано |
|---|---|---|
| 1 | Прочетете какво прави приложението | [README](../../README.md) („What it does“) |
| 2 | Инсталирайте APK файла на Android телефон | [installation.md](../installation.md), раздел „From the APK file“ |
| 3 | Разгледайте как се ползва | [user-guide.md](https://github.com/YYN192/german/blob/main/docs/user-guide.md) |
| 4 | Стартирайте автоматичните тестове | команди по-долу, резултати в [testing.md](../testing.md) |
| 5 | Проверете задължителните изисквания | таблицата в точка 2 |

Команди (нужен е Flutter SDK): изпълнете ги от корена на хранилището.
Ако ползвате архива, първо разопаковайте `source/stufe-<commit>.zip`
и влезте в получената папка `stufe/`:

```bash
flutter pub get
flutter analyze --fatal-infos
flutter test
```

Броят преминали тестове се записва в [testing.md](../testing.md) с
commit, дата и машина. Числото трябва да се измери отново върху
предадения commit.

## 2. Задължителни изисквания (Регламент, т. IV.1)

| № | Изискване | Къде е доказателството |
|---|---|---|
| 1 | Авторски права | [third-party-resources.md](../third-party-resources.md): всеки шрифт, икона, звук, зависимост и учебен материал с източник и лиценз |
| 2 | Изходни кодове | цялото хранилище; в архива: `src/`, `tests/`, `assets/` и пълно копие в `source/` |
| 3 | Достъп до онлайн проекти | [online-addresses.md](../online-addresses.md): всеки адрес и състоянието му |
| 4 | Тестови акаунти | [online-addresses.md](../online-addresses.md), раздел „Test accounts“ |
| 5 | Лиценз GPL-3.0 | [LICENSE](../../LICENSE) и [Приложение 4](https://github.com/YYN192/german/blob/main/docs/noit/declaration-appendix-4.md) |
| 6 | Еднократно участие | Потвърждение от авторите, че проектът не е участвал в национален кръг; вижте R-DQ-06 в [traceability-matrix.md](https://github.com/YYN192/german/blob/main/docs/compliance/traceability-matrix.md) |
| 7 | Декларация за използване на ИИ | [ai-declaration.md](ai-declaration.md) (Приложение 5) и записите в [ai/](ai/sessions.md) |

Всяко изискване с източника му в Регламента (страница и цитат), статуса
му и доказателството е в
[traceability-matrix.md](https://github.com/YYN192/german/blob/main/docs/compliance/traceability-matrix.md).

## 3. Къде се оценява всеки критерий (Приложение 6в)

Пълната карта е в [assessment-matrix.md](https://github.com/YYN192/german/blob/main/docs/compliance/assessment-matrix.md),
а проверените доказателства са в [evidence-index.md](https://github.com/YYN192/german/blob/main/docs/compliance/evidence-index.md).

| Блок (точки) | Какво да видите | Къде |
|---|---|---|
| Общи характеристики (20) | цели, анализ на потребностите, обхват и завършеност | [documentation.md](https://github.com/YYN192/german/blob/main/docs/noit/documentation.md), [VISION.md](https://github.com/YYN192/german/blob/main/docs/VISION.md), [registration.md](https://github.com/YYN192/german/blob/main/docs/noit/registration.md) |
| Проектиране (25): архитектура | слоеве `domain` / `data` / `presentation` във всеки модул, логиката в Cubit/BLoC, не във визуалните компоненти | `lib/features/*/`, [architecture.md](../architecture.md) |
| Проектиране (25): интерфейс | собствена тема, шрифтове и компоненти | `lib/core/theme/`, `lib/core/widgets/`, [research/](https://github.com/YYN192/german/tree/main/docs/research) |
| Реализация (35): код и стандарти | форматиране и статичен анализ без забележки | `analysis_options.yaml`, CI в `.github/workflows/ci.yml` |
| Реализация (35): автоматични тестове | единични, компонентни и интеграционен тест | `test/`, `integration_test/`, [testing.md](../testing.md) |
| Реализация (35): контрол на версиите | цялата история, задачи, заявки за сливане и преглед | https://github.com/YYN192/german, [CONTRIBUTING.md](https://github.com/YYN192/german/blob/main/CONTRIBUTING.md) |
| Реализация (35): сигурност и грешки | офлайн дизайн (изданието не иска разрешение `INTERNET`), сканиране за тайни, репозиториите връщат `Result` | [security.md](../security.md), `tool/ci/check_release_apk.sh` |
| Реализация (35): бързодействие | всяко измерване с commit, устройство и режим; неизмереното е записано като „not measured“ | [PERF_LOG.md](https://github.com/YYN192/german/blob/main/docs/PERF_LOG.md) |
| Представяне и защита (20) | потребителска документация, документация за НОИТ, рекламни материали, презентация | [user-guide.md](https://github.com/YYN192/german/blob/main/docs/user-guide.md), [documentation.md](https://github.com/YYN192/german/blob/main/docs/noit/documentation.md), [marketing/](https://github.com/YYN192/german/tree/main/docs/marketing), `presentation/` в архива |

## 4. Хранилище и архив

Flutter изисква свое разположение на папките, затова архивът на НОИТ ги
преименува, без да променя съдържанието им. Архивът се сглобява със
`tool/noit_archive.sh`.

| В хранилището | В архива |
|---|---|
| `lib/` | `src/` |
| `test/`, `integration_test/`, `test_driver/` | `tests/` |
| `assets/` | `assets/` |
| `docs/*.md` (изискваните от Приложение 1) | `docs/` |
| `docs/noit/ai/`, `docs/noit/ai-declaration.md` | `docs/noit/` |
| последното издание (APK) | `bin/` |
| цялото хранилище, готово за компилиране | `source/stufe-<commit>.zip` и `source/stufe.bundle` (с историята) |

## 5. Как се чете следата от изкуствения интелект

Приложение 5 е в [ai-declaration.md](ai-declaration.md): карти за
инструментите (раздел А), записи по задачи (раздел Б) и опис на
доказателствата (раздел В). Пълните заявки и отговори на всяка сесия
са в `docs/noit/ai/requests/` и `docs/noit/ai/outputs/`, а
[sessions.md](ai/sessions.md) ги свързва с commit-ите. Правилото на
проекта е commit, написан с помощта на ИИ, да носи ред `Co-Authored-By`
в съобщението си; архивът съдържа `docs/noit/ai-commits.txt` със
списък на тези commit-и и засегнатите файлове.

## 6. Какво не е в приложението

Частите, които още не съществуват (акаунти, синхронизация, уеб версия),
са записани като планирани в [online-addresses.md](../online-addresses.md)
и в [WORKPLAN.md](https://github.com/YYN192/german/blob/main/docs/WORKPLAN.md). Проверявайте състоянието им там, а не
в описанията на плановете.
