# НОИТ 2026/27: регистрация на идеен проект

**Submitted 2026-12-07, registration no. 221.** Yavor entered the
fields below on edusoft.fmi.uni-sofia.bg; the site confirmed the
number, which identifies the project for the rest of the olympiad.
Until registration closes, the data can be edited under „Участници /
Редакция на проект“. Next: the school defence with the printed
annotation by 15.12.2026.


Draft for the edusoft.fmi.uni-sofia.bg form. Rewritten 2026-12-07 with
Claude Code from the product vision Yavor set that day
(`docs/VISION.md`, issue #49); the 2026-12-02 version described the
beginner-only, Android-only app. Deadline: 12.12.2026. Yavor fills in
and submits the form himself. Character counts were checked with Python.
The Bulgarian still needs a proofread by a fluent reader before it is
submitted. The annotation follows the seven parts of the regulation
(Регламент, т. 2 „Общински кръг“) in its order and wording.

## Полета на формата

The form (checked 2026-12-07 from Yavor's screenshot) has three steps:
Проект, Участници, Потвърждение. Step 1 has no separate annotation box,
so the description and plan fields carry the short version, and the
full seven-part annotation below goes on the printout for the school
commission. The description says „самоучител“ because the regulation
names it as an example of „Софтуерни приложения“. Counts rechecked
2026-12-07: 30, 291, 136, 298, 30. The description, the plan and
the annotation were reworded for natural Bulgarian with the bg-text rules (ИБЕ при БАН,
BERON): "му я припомня точно навреме", "граматиката се учи",
"първа стъпка към TestDaF"; the calque „въвеждащ процес“
(onboarding) became „настройка на курса“. The description leads with the
problem and explains the method in plain words; the jury may not know
Anki or FSRS, so those names stay in the technologies field and the
annotation. Platforms: Yavor asked on 2026-12-07 to name every Flutter
target; the same day he narrowed it to Android, iOS and the web,
with Windows, macOS and Linux later.

**Име на проекта** (до 50 символа):

> Stufe: немски стъпка по стъпка

Chosen by Yavor on 2026-12-07. In English: "Stufe: German, step by step".

**Кратко описание и целева потребителска група** (до 300):

> Новите думи се забравят за дни. Самоучителят Stufe изчислява кога ученикът ще забрави всяка немска дума и му я припомня точно навреме, а граматиката се учи с кратки упражнения. За начинаещи от цял свят: курсове до ниво A2 за Cambridge IGCSE и първа стъпка към TestDaF. За Android, iOS и уеб.

**Технологии** (до 150):

> Flutter и Dart, BLoC, SQLite (Drift), алгоритъм FSRS, Supabase (PostgreSQL, Auth, Edge Functions), Claude API, Qwen3-TTS, GitHub Actions

**План за реализация** (до 300):

> Вече работи: офлайн курс за Android с 29 вида упражнения, аудио и автоматични тестове. До 03.2027: курс според целта на ученика, акаунти и синхронизация, Stufe Studio за уроци, версии за iOS и уеб, начален екран „стълба“, AI учител (Stufe Plus). До 05.2027: курс на български и класации с приятели.

**Възрастова група:** 8. – 10. клас

**Категория:** Софтуерни приложения

**Брой участници:** двама (Явор Николов и Виктор Деванатан, съавтори).
Viktor also needs his own edusoft profile.

**Интернет адрес** (до 80): https://github.com/YYN192/german
(public since 2026-12-07; the web version's address can be added to the
documentation later).

**Ръководител** („име, длъжност“, до 100): Николай Иванов Палашев, преподавател

The regulation (т. 2 „Общински кръг“) requires the registration in
Bulgarian with the supervisor named; т. III.1 defines the supervisor
as „учител или специалист“; Приложение 1 later asks the documentation
for his three names, phone, email and position. The form asks only
„име, длъжност“, so: all three names, a comma, the position. Middle name
Иванов (Yavor, 2026-12-03); position „преподавател“ as in the school's
participant data (`Данни за участниците.docx`), confirmed by Yavor on
2026-12-03.

**e-mail адрес на ръководител:** nikolai.palashev@buditel.bg

## Анотация

For the annotation field and the printout for the school commission
(by 15.12.2026). Reworded 2026-12-07 for natural Bulgarian with the
bg-text rules; the meaning of every part is unchanged.

**1. Анализ на потребностите.**
Да научиш чужд език означава преди всичко да запомниш много: хиляди
думи, а при немския и рода и множественото число на всяко
съществително, и спреженията на глаголите. Студентите по медицина се
справят с подобна задача с Anki – приложение с флашкарти, което показва
всяка карта отново малко преди да я забравиш. Anki обаче няма готов
курс: картите ученикът прави сам, а граматиката не се упражнява.
Популярните езикови приложения са забавни, но проверяват най-вече дали
ученикът разпознава думата и не подготвят за конкретен изпит.
Учебниците за изпити пък се четат, без думите да се припомнят активно.
Начинаещият има нужда от готов курс, който повтаря всяка дума в точния
момент, упражнява отделно трудните части на немския, веднага показва
къде е грешката и води към изпит, който има значение за него.

**2. Цел.**
Начинаещ ученик от всяка страна да достигне ниво A2 по немски по път,
който сам избира: подготовка за Cambridge IGCSE German или първия етап
към изпита TestDaF (нива B2–C1). Мярка за успех на първата учебна
единица: след три седмици по 15 минути на ден ученикът казва члена и
множественото число на всяко съществително от единицата, спряга
глаголите в сегашно време, избира правилно между du и Sie и различава
звуковете от курса.

**3. Задачи.**
- Планиране на повторенията с алгоритъма FSRS, който използва и Anki.
- Цялото учебно съдържание е в данни (JSON); в програмния код няма
  немски думи.
- Кратки упражнения за всяко умение поотделно. При грешка ученикът
  вижда верния отговор, разликата буква по буква и правилото.
- Настройка на курса: приложението пита ученика за целта, изпита,
  нивото и свободното му време и подрежда курса според отговорите.
- Акаунт и синхронизация между устройствата по желание; приложението
  работи и без интернет.
- Stufe Studio – уеб система за съдържание, в която се добавят нови
  уроци, без да се обновява приложението. Изкуственият интелект
  подготвя чернови, а човек ги проверява, преди да стигнат до
  учениците.
- Версии за Android, iOS и уеб с общ код (Flutter).
- Сигурност и лични данни: ключът за AI услугата се пази само на
  сървъра, базата данни проверява правото на достъп до всеки ред, а за
  ученици под 16 години е нужно съгласие на родител
  (`docs/TUTOR_PRIVACY.md`).
- AI учител (Stufe Plus), с когото ученикът разговаря на немски и който
  знае в какво той греши най-често.
- Автоматични тестове и проверки при всяка промяна в кода.

**4. Потребители.**
Начинаещи по немски от целия свят, най-вече ученици, които искат
истински резултат и изпит. Курсът за Cambridge IGCSE German е на
английски, защото изпитът и програмата му са на английски. Курсът към
TestDaF е на английски, а по-късно ще бъде и на български. Първите
потребители са ученици от училището на авторите (пилотно използване
през февруари 2027 г.). Авторите и учител, който проверява
съдържанието, добавят и одобряват уроците в Stufe Studio.

**5. Основни очаквани характеристики.**
- Начален екран „стълба“: човече се изкачва по стъпалата на курса, а
  балонче до него казва колко думи чакат повторение (*Stufe* на немски
  означава „стъпало“).
- Настройка на курса, която предлага акаунт в началото и отново след
  първия урок.
- 29 вида кратки упражнения – от разпознаването на думата до
  изписването ѝ, спрежението и употребата ѝ в изречение; вградено
  аудио.
- Речник с търсене на немски и английски, таблици и упражнения за
  звуковете на немския.
- Статистика за напредъка; поредица от учебни дни и точки, но без
  наказания и без да се внушава вина.
- Работи изцяло без интернет; акаунт и синхронизация по желание.
- Класации с приятели за потребителите с акаунт.
- Приложението е безплатно; платен е само AI учителят.
- Дизайн в стил „хартия“ с ясна и разпознаваема визуална идентичност.

**6. Съществуващи решения.**
- **Anki:** отлично интервално повторение (FSRS), но картите ученикът
  прави сам, а граматически упражнения, курс и изпит липсват.
- **Duolingo:** мотивира и е безплатно, но проверява главно дали
  думите се разпознават и не подготвя за конкретен изпит.
- **Babbel и Busuu:** готови уроци срещу абонамент, но без подготовка
  за IGCSE и без планиране на повторенията с FSRS.
- **AI приложения за разговор** (Speak, Praktika, Loora): добри за
  говорене, но не повтарят систематично думите и граматиката.
- **Stufe** съчетава интервалното повторение на Anki с готов курс,
  граматически упражнения и път към признат изпит – безплатно и без
  интернет, а по желание и с AI учител.

**7. План за реализация.**
- Готово (септември – декември 2026 г.): офлайн приложение за Android с
  първата учебна единица, 29 вида упражнения, вградено аудио и
  автоматични тестове.
- Декември 2026 г. – февруари 2027 г.: настройка на курса; акаунти и
  синхронизация чрез Supabase; Stufe Studio; версии за iOS и уеб;
  начален екран „стълба“ и нов дизайн; AI учител; пилотно използване с
  ученици.
- Март – май 2027 г.: курс към TestDaF на български, класации с
  приятели, докладване на грешки в задачите.
- Технологии: Flutter и Dart, BLoC, Drift (SQLite), FSRS, Supabase,
  Claude API, GitHub Actions.
- Разпределение на работата: Явор отговаря за учебната логика,
  съдържанието, архитектурата, облачната част и AI учителя, а Виктор –
  за потребителския интерфейс и визуалния дизайн.

## Before submitting

- [ ] Yavor proofreads every Bulgarian line, or a fluent reader does.
- [ ] Recheck the character counts after any change (Python `len`).
- [x] Project name chosen (2026-12-07).
- [x] Registration submitted: no. 221 (2026-12-07).
- [ ] Check the claims in part 6 against each app's current version
      (written from general knowledge on 2026-12-07).
- [ ] Each participant has an edusoft profile in Bulgarian: three names,
      school, class, city (updated for this year).
- [ ] Viktor has his own edusoft profile with current data.
- [ ] Check the Cyrillic spelling of Viktor's surname (Деванатан?).
- [x] Supervisor agreed: Николай Палашев.
- [x] Viktor's role: co-author, interface and visual design.
- [ ] Printout of the registered annotation for the school commission
      (by 15.12.2026).
