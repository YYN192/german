# Приложение 1 — required documentation structure

Source: Регламент НОИТ 2026–2027, Приложение 1, pages 18–19.

> Документацията на проекта е файл във формат pdf с име на файла, съвпадащо с регистрационния
> номер на проекта. В него се прави детайлно представяне на проекта с илюстрации от
> потребителския интерфейс.

## Format — mechanically checkable, and points are lost for each miss

- **PDF**
- **Filename = the project's registration number** (e.g. `12345.pdf`)
- **A4**
- **Times New Roman**
- **12 pt**
- **1.5 line spacing**
- Must contain **real illustrations from the user interface**

## Required sections, verbatim

1. **ТЕМА**
2. **АВТОРИ** — for each: три имена, ЕГН, телефон, имейл, училище, клас
3. **РЪКОВОДИТЕЛ** — три имена, телефон, имейл, длъжност
4. **РЕЗЮМЕ**
   - **4.1 Цели** — предназначение, кратък анализ на потребностите и на съществуващите решения
   - **4.2 Основни етапи в реализирането на проекта** — основни дейности, роли на авторите
   - **4.3 Ниво на сложност на проекта** — основни проблеми при реализация на поставените цели
   - **4.4 Логическо и функционално описание на решението** — архитектура, от какви модули е
     изградено, какви са функциите на всеки модул, какви са взаимодействията помежду им
   - **4.5 Реализация** — обосновка за използвани технологични средства, алгоритми, литература,
     програмни приложения
   - **4.6 Описание на приложението** — как се стартира и/или инсталира, как се използва, как се
     поддържа
   - **4.7 Заключение** — какъв е основният резултат, дали има приложения до момента, какви
     възможности съществуват за развитие и усъвършенстване

## Submission archive (new in 2026–2027)

All submitted material goes into one archive named after the registration number, with at least
this structure. Folders that would be empty may be left out; every folder present must hold files
that are actually needed.

```
project/
├── README.md
├── LICENSE
├── CHANGELOG.md
├── src/
├── tests/
├── assets/
├── docs/
│   ├── noit/<рег. №>.pdf
│   ├── installation.md
│   ├── user-guide.pdf
│   ├── architecture.md
│   ├── testing.md
│   ├── security.md
│   ├── online-addresses.md
│   └── third-party-resources.md
├── presentation/
│   ├── presentation.pptx
│   └── presentation.pdf
└── demo/
    └── demo-video.mp4
```

This is the layout of the **archive**, not of the repository. A Flutter app keeps `lib/` and
`test/` in the repo; the archive maps them to `src/` and `tests/`.

## How to grade this

The 6в criterion is *"добре структурирано описание на системата (документацията за НОИТ)"* — 4
points in this tool's allocation.

- A missing numbered section is a direct deduction.
- Placeholder text still in the final PDF (`[ПОПЪЛНЕТЕ]`) is worse than a missing section — it
  signals an unfinished submission and also risks the *достоверност* criterion in Общи характеристики.
- Screenshots must be **real** UI, current with the submitted release. Mockups or Stitch exports
  presented as the working application are a credibility failure, not a documentation shortcut.
- Section 4.4 is where the modular architecture pays off — a module table with responsibilities and
  interactions maps directly onto the Проектиране block. Weak 4.4 tends to mean weak architecture
  scoring too.
- 4.6 must match reality: follow the stated install steps literally and see whether they work.

## Separate from Приложение 1

**Потребителска документация** (user manual) is scored as its own criterion — 3 points. It is a
different artifact from the НОИТ documentation and must exist separately. A README aimed at
developers does not satisfy it; it must be written for a learner and a reviewer.

**Рекламни материали** — 3 points, explicitly *"рекламен сайт, социални мрежи, стикери и др."* A
landing page alone is partial credit. This criterion is cheap to satisfy and frequently ignored.

## Личните данни

The template carries real personal data — ЕГН, address, phone. Grade the *structure* and note
whether placeholders remain, but never copy personal data into a grading report, and never invent
values for missing fields.

## Municipal-round annotation (separate, earlier artifact)

Registered on edusoft.fmi.uni-sofia.bg before the общински кръг, in Bulgarian, containing: име на
проекта, ръководител, анотация, възрастова група, направление. The анотация itself must include
анализ на потребностите, цел, задачи, потребители, основни очаквани характеристики, съществуващи
решения, план за реализация.

If the project is registered, the built product must match what was registered — direction and
scope cannot drift afterwards.
