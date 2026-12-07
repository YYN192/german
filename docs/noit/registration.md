# НОИТ 2026/27: регистрация на идеен проект (чернова)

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
2026-12-07: 30, 291, 125, 282, 30. The description was
reworded for natural Bulgarian with the bg-text rules (ИБЕ при БАН,
BERON): "му я припомня точно навреме", "граматиката се учи",
"първа стъпка към TestDaF". The description leads with the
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

> Flutter, Dart, BLoC, Drift (SQLite), FSRS, Supabase (PostgreSQL, Auth, Edge Functions), Claude API, Qwen3-TTS, GitHub Actions

**План за реализация** (до 300):

> Готово: офлайн курс за Android, 29 вида упражнения, аудио, автоматични тестове. До 03.2027: въвеждащ процес, акаунти и синхронизация, Stufe Studio за съдържание, версии за iOS и уеб, начален екран „стълба“, AI учител (Stufe Plus). До 05.2027: курс на български, класации с приятели.

**Възрастова група:** 8. – 10. клас

**Категория:** Софтуерни приложения

**Брой участници:** двама (Явор Николов и Виктор Деванатан, съавтори).
Viktor also needs his own edusoft profile.

**Интернет адрес** (до 80, optional): leave it empty. The repository
https://github.com/YYN192/german is private, so a link would be dead for
the commission. Fill it in only if Yavor makes the repository public
(it is GPL-3.0 anyway), or later with the web version's address.

**Ръководител** („име, длъжност“, до 100): Николай Иванов Палашев, учител
(confirm his exact job title with him)

**e-mail адрес на ръководител:** nikolai.palashev@buditel.bg

## Анотация

For the annotation field and the printout for the school commission
(by 15.12.2026).

**1. Анализ на потребностите.**
Чуждият език е преди всичко задача за паметта: хиляди думи, родът и
множественото число на всяко съществително, спреженията. Студентите по
медицина решават подобна задача с Anki, приложение за флашкарти, което
показва всяка карта отново малко преди тя да бъде забравена. Anki обаче
дава само празни карти, които ученикът сам трябва да направи, и не
упражнява граматика. Популярните приложения за езици са забавни, но
проверяват главно дали думата е разпозната и не водят към конкретен
изпит. Учебниците за изпитите пък се четат, без да се упражнява
активното припомняне. На начинаещия му трябва готов курс, който
повтаря всяка дума в точния момент, упражнява отделно трудните части на
немския, дава веднага ясна обратна връзка и води до изпит, който има
стойност за него.

**2. Цел.**
Приложение, с което начинаещ ученик от която и да е страна достига ниво
A2 по немски по избран от него път: подготовка за Cambridge IGCSE German
или първият етап към изпита TestDaF (нива B2–C1). Мярка за първата
учебна единица: ученикът, който учи по 15 минути на ден в продължение
на три седмици, казва члена и множественото число на всяко
съществително, спряга глаголите в сегашно време, избира правилно между
du и Sie и различава звуковете от курса.

**3. Задачи.**
- Планиране на повторенията с алгоритъма FSRS, същия, който използва
  Anki.
- Цялото учебно съдържание като данни (JSON), без немски думи в
  програмния код.
- Кратки упражнения за всяко умение поотделно, с обратна връзка:
  верният отговор, разликата буква по буква и правилото.
- Въвеждащ процес, който пита за целта, изпита, нивото и времето на
  ученика и настройва курса според отговорите.
- Незадължителни акаунти и синхронизация между устройствата;
  приложението работи и без интернет.
- Stufe Studio: уеб система за съдържание, в която нови уроци се
  добавят без обновяване на приложението; изкуственият интелект
  подготвя чернови, които се проверяват, преди да стигнат до учениците.
- Версии за Android, iOS и уеб от общ код (Flutter).
- Сигурност и защита на личните данни: ключът към AI услугата е само на
  сървъра, правила за достъп до всеки ред в базата, съгласие на родител
  за ученици под 16 години (`docs/TUTOR_PRIVACY.md`).
- AI учител (Stufe Plus), с когото ученикът разговаря на немски и който
  знае къде греши най-често; ключът към AI услугата е само на сървъра.
- Автоматични тестове и проверки при всяка промяна.

**4. Потребители.**
Начинаещи по немски език по целия свят, предимно ученици, които искат
реален резултат и изпит. Курсът за Cambridge IGCSE German се води на
английски, защото изпитът и програмата му са на английски. Курсът към
TestDaF се води на английски, а по-късно и на български. Първите
потребители са ученици от училището на авторите (пилот през февруари
2027 г.). Авторите и проверяващ учител използват Stufe Studio, за да
добавят и одобряват уроци.

**5. Основни очаквани характеристики.**
- Начален екран „стълба“: човече се изкачва по стъпалата на курса;
  дължимите повторения се показват в балонче до него (*Stufe* на немски
  означава „стъпало“).
- Въвеждащ процес, който предлага акаунт в началото и след първия урок.
- 29 вида кратки упражнения: от разпознаване на думата до писането ѝ,
  спрежение и употреба в изречение; вградено аудио.
- Речник с търсене на немски и английски, таблици и упражнения за
  звуковете.
- Статистика на напредъка; серия и точки без наказания и без чувство на
  вина.
- Пълна работа без мрежа; по желание акаунт и синхронизация.
- Класации с приятели за потребителите с акаунт.
- Безплатно приложение; единствената платена функция е AI учителят.
- Дизайн, който напомня хартия, с ясна визуална идентичност.

**6. Съществуващи решения.**
- **Anki:** силно интервално повторение (FSRS), но ученикът сам прави
  картите и няма граматически упражнения, курс или изпит.
- **Duolingo:** мотивира и е безплатен, но проверява главно
  разпознаването на думи и не подготвя за конкретен изпит.
- **Babbel и Busuu:** готови уроци срещу абонамент, но без подготовка за
  IGCSE и без планиране на повторенията с FSRS.
- **AI приложения за разговор** (Speak, Praktika, Loora): силни в
  говоренето, но без систематично повторение на думите и граматиката.
- **Stufe** съчетава интервалното повторение на Anki с готов курс,
  граматически упражнения и път към признат изпит, безплатно и без
  интернет, с AI учител по желание.

**7. План за реализация.**
- Готово (септември – декември 2026 г.): офлайн приложение за Android с
  курса на първата единица, 29 вида упражнения, вградено аудио и
  автоматични тестове.
- Декември 2026 г. – февруари 2027 г.: въвеждащ процес; акаунти и
  синхронизация в Supabase; Stufe Studio; версии за iOS и уеб; начален екран
  „стълба“ и нов дизайн; AI учител; пилот с ученици.
- Март – май 2027 г.: курс към TestDaF на български език, класации с
  приятели, докладване на грешки във въпросите.
- Технологии: Flutter и Dart, BLoC, Drift (SQLite), FSRS, Supabase,
  Claude API, GitHub Actions.
- Разпределение на работата: Явор отговаря за учебната логика,
  съдържанието, архитектурата, облака и AI учителя; Виктор отговаря за
  потребителския интерфейс и визуалния дизайн.

## Before submitting

- [ ] Yavor proofreads every Bulgarian line, or a fluent reader does.
- [ ] Recheck the character counts after any change (Python `len`).
- [x] Project name chosen (2026-12-07).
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
