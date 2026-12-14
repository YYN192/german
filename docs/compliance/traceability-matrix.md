# НОИТ traceability matrix

Every requirement of the НОИТ 2026–2027 regulation that applies to
Stufe, with its exact source, what we take it to mean, which part of the
project meets it, how that is checked and where the proof is. The scoring
criteria are in `assessment-matrix.md`; the proof files are listed in
`evidence-index.md`.

## The source

- **Document:** „Регламент на Националната олимпиада по информационни
  технологии (НОИТ) през 2026-2027 учебна година“, 36 pages.
- **Copies:** `docs/noit/regulation-2026-27.pdf`, plus the two files
  Yavor downloaded (`Reglament_NOIT_2026-2027.pdf`, `26regl_ol_noit.pdf`).
  All three are byte-identical: SHA-256
  `0fd871f45996f74ebfddad97286edd2d5011b5dc2255d92ba927d7cf22bffc78`
  (checked 2026-12-08). There is one regulation, not two versions.
- **Text:** `.claude/skills/noit-grader/references/regulation-2026-27.txt`.
  It matches the PDF apart from line breaks and hyphenation (compared
  word by word with `pdftotext` on 2026-12-08).
- **Page numbers** below are the printed numbers, which equal the PDF
  page numbers. Where this file and the regulation disagree, the
  regulation wins.

## Stufe's place in the olympiad

Втора състезателна група (VIII–X клас), направление „Софтуерни
приложения“ (II.1, p. 4; II.2, p. 5), scored with Приложение 6в (p. 31).
Idea project registered on 2026-12-07 as **no. 221**
(`docs/noit/registration.md`). Two authors: Явор Николов and Виктор
Деванатан.

## How to read and keep this file

- **Mandatory?** `Yes` is a rule; `Yes, if …` is a rule only under that
  condition; `Disqualifier` is one of the seven rules in IV.1 whose breach
  removes the project.
- **Status:** `Not started`, `In progress`, `Implemented` (done, not
  re-checked), `Verified` (checked on the date given, with the method in
  the row), `Blocked`, `Needs Yavor` (only an author can do or confirm
  it), `Not applicable` (with the reason). A row is `Verified` only if
  someone ran the check or read the file on that date.
- **Evidence** names entries of `evidence-index.md` (E-nn).
- Interpretations are ours, not the regulation's. Ambiguities we could
  not settle are listed under "Open questions" at the end, for Yavor.
- The `noit-compliance` skill keeps this file current. Change a status
  only together with its evidence.

## 1. The project itself (I.1, II.2, IV.1)

| ID | Requirement | Exact source | Mandatory? | Interpretation | Project component | Verification method | Evidence | Status |
|---|---|---|---|---|---|---|---|---|
| R-GEN-01 | „В разработката на проекта могат да участват до двама ученици.“ | I.1, p. 1 | Yes | At most two authors. | Authors | Read the registration record | E-20 | Verified 2026-12-08 (two authors) |
| R-GEN-02 | „Всеки участник има право да участва само в един проект, в една състезателна група и в едно направление.“ | I.1, p. 1 | Yes | Neither author may enter another НОИТ project this year. | Authors | Authors confirm | – | Needs Yavor (and Viktor) to confirm |
| R-GEN-03 | „…за създаването им е използван лицензиран или свободно разпространяван софтуер.“ | I.1, p. 1 | Yes | Every development tool is licensed or free: Flutter, Dart, Android SDK, Git, VS Code/Android Studio, Claude Code and the other AI tools. Listed in Приложение 4. | Toolchain; Приложение 4 | Compare the tool list with the declaration | E-08, E-33 | In progress (Приложение 4 draft in `docs/noit/declaration-appendix-4.md`, merged 2026-12-08 in #55; [NEEDS-YAVOR] items open; unsigned) |
| R-GEN-04 | „При използване на външни ресурси (текст, аудио, видео, графични изображения, анимации) учениците спазват лицензионните изисквания на авторите на тези ресурси.“ | I.1, p. 1 | Yes | Same scope as R-DQ-01. | Assets, fonts, audio, content | See R-DQ-01 | E-08 | In progress |
| R-GEN-05 | „Авторите на представените проекти ги разработват и предоставят в съответствие с изискванията на общото право на обществено ползване ГНУ (GNU General Public License version 3)“ | I.1, p. 1; IV.1, p. 11 | Yes | GPL-3.0 for the whole project. Same as R-DQ-05. | `LICENSE` | See R-DQ-05 | E-01, E-35 | Verified 2026-12-08; in-app notice Implemented 2026-12-14 (E-35) |
| R-DEF-01 | „Проект е: компютърна система, която представлява самостоятелен софтуерен продукт.“ | IV.1, p. 11 | Yes | A runnable product, not a demo or a library. | Whole app | Install the release APK and use it | E-04, E-12 | Implemented |
| R-DEF-02 | „Проектът трябва да бъде завършен от гледна точка на потребителя…“ | IV.1, p. 11 | Yes | Every screen a learner can reach works, with no placeholder or dead end in the submitted build. | Whole app | Walk every screen on the emulator and phone; `integration_test/app_smoke_test.dart` | E-05, E-13 | In progress (cloud phases C2–C8 planned, `docs/WORKPLAN.md`) |
| R-DEF-03 | „…да включва изходен (сорс) код…“ | IV.1, p. 11 | Yes | Same as R-DQ-02. | `lib/`, `test/`, `tool/` | See R-DQ-02 | E-02 | Implemented |
| R-DEF-04 | „…подробна документация…“ | IV.1, p. 11 | Yes | The Приложение 1 PDF plus the technical docs it lists. | `docs/` | See R-DOC rows | E-10, E-11 | In progress |
| R-DEF-05 | „…ръководство за потребители…“ | IV.1, p. 11 | Yes | A user manual; Приложение 1 names it `docs/user-guide.pdf`. | `docs/user-guide.md` → PDF | File exists and matches the build | E-11 | In progress (Markdown exists; PDF not made) |
| R-DEF-06 | „…средства за защита и сигурност на информацията…“ | IV.1, p. 11 | Yes | Protection fitting what the app holds: offline data on the device, backup files, no network in release; with accounts (C2) also auth, row-level security and key handling. | `docs/security.md`, release checks | Read the doc; release APK check; tests for backup import validation | E-07, E-14 | Implemented for the offline app; C2 not built |
| R-DEF-07 | „…и да отговаря на определени критерии, специфицирани в т. 4…“ and „…в рамките на едно от посочените в т. II. 2. направления.“ | IV.1, p. 11 | Yes | Scored with 6в; the project must fit „Софтуерни приложения“. | Whole project | `assessment-matrix.md` | – | In progress |
| R-DIR-01 | „Самостоятелен софтуер, предназначен за решаване на конкретен бизнес и/или социален проблем.“ … „Конкретната задача трябва да има практическо приложение (например … самоучител …).“ | II.2 „Софтуерни приложения“, p. 5 | Yes | Stufe is a self-study program (самоучител) for German; the problem and its users are stated in the registration. | Product scope | Read the registration and README | E-20, E-12 | Implemented |
| R-DIR-02 | „За приложения, които са самостоятелни програми, трябва да са предоставени и средства за инсталация и деинсталация.“ | II.2, p. 5 | Yes | A way to install (signed APK, later the store) and a documented way to uninstall. | `docs/installation.md` | Read both sections; install and uninstall on the emulator | E-06 | Implemented (doc read 2026-12-08; install and uninstall not run on the emulator) |
| R-DIR-03 | Internet apps „трябва да са достъпни онлайн по време на оценяването и защитите на проектите … На журито трябва да са предоставени тестови акаунти за всяка роля в тях.“ | II.2, p. 5 | Yes, if the project has an online part | Applies from phase C2 (accounts, sync, Studio). | Supabase, Stufe Studio, web build | See R-DQ-03, R-DQ-04 | E-15 | Not applicable until C2 ships (release build has no `INTERNET`) |

## 2. The seven disqualifiers (IV.1, pp. 11–12)

„Проекти, за които не е спазено дори и едно от задължителните изисквания,
не се допускат до участие в олимпиадата и се декласират.“ (p. 12)

| ID | Requirement | Exact source | Mandatory? | Interpretation | Project component | Verification method | Evidence | Status |
|---|---|---|---|---|---|---|---|---|
| R-DQ-01 | „Зачитане на авторски права – никъде в текст или ресурси, използвани в проекта, не трябва да се нарушават някакви авторски права“ | IV.1, p. 11 | Disqualifier | Every dependency, font, image, audio clip, icon, voice model, course text and copied excerpt has a source and a licence that allows GPL-3.0 distribution. | `docs/third-party-resources.md`, `pubspec.lock`, `assets/` | Compare the inventory with `pubspec.lock` and every file under `assets/` | E-08 | In progress (inventory rechecked in #55, merged 2026-12-08, not re-verified here; course handout permission is with Yavor) |
| R-DQ-02 | „Предоставяне на изходни кодове – всеки ученик трябва да предостави пълните изходни кодове на своите програми като част от документацията на проекта“ | IV.1, p. 11 | Disqualifier | The archive holds the complete source of the submitted build. | Repository; `tool/noit_archive.sh` | Build the APK from the archive and compare | E-02, E-32 | In progress (source public; `tool/noit_archive.sh 221` built the archive on 2026-12-08 with `src/`, `tests/` and a git bundle; the release APK is not in it yet) |
| R-DQ-03 | „Достъп до онлайн проекти – … наличен в интернет на указаните от учениците в документацията адреси, по всяко време на проверка … (поне една седмица преди началото на областния кръг и поне един месец след завършване на финалния кръг на Олимпиадата)“ | IV.1, p. 11 | Disqualifier, if there is an online part | Every address in `docs/online-addresses.md` answers a signed-out request during the window (Q-03). | `docs/online-addresses.md` | `curl` without cookies to each address | E-15 | Verified 2026-12-14 for the listed addresses (GitHub repository, Releases and the promo page answer 200 signed out); app has no online part yet. The listed promo page must stay up for the whole checking window (`docs/DECISIONS.md`, 2026-12-14) |
| R-DQ-04 | „Тестови акаунти при наличие на потребителски роли – … тестови акаунти за всички потребителски и администраторски роли…“ | IV.1, p. 11 | Disqualifier, if there are roles | From C2: learner, reviewer and admin accounts that work on the live project. | `docs/online-addresses.md` | Sign in with each account | E-15 | Not applicable until C2 (no accounts or roles in the app) |
| R-DQ-05 | „Лиценз на проекта – всеки проект се предоставя с лиценз в съответствие с изискванията на … GNU General Public License version 3“ | IV.1, p. 11 | Disqualifier | Unmodified GPL-3.0 text in `LICENSE`; no dependency or asset whose licence forbids GPL-3.0 distribution. | `LICENSE`; inventory | `diff` against https://www.gnu.org/licenses/gpl-3.0.txt; licence column of the inventory | E-01, E-08, E-35 | `LICENSE` Verified 2026-12-08 (identical); compatibility In progress with R-DQ-01; in-app notice Implemented 2026-12-14 (E-35) |
| R-DQ-06 | „Еднократно участие на национален кръг на НОИТ – проект, който е участвал на национален кръг, независимо в коя категория, не се допуска за повторно участие“ | IV.1, p. 11 | Disqualifier | Stufe has never been in a national round. | – | Authors' statement | E-20 | Implemented (first participation; authors' statement) |
| R-DQ-07 | „Да попълни декларация за използване на ИИ както е указано в Приложение 5 … Ако се установи използване на ИИ без изискуемото подробно описание, при съществена непълнота, възпрепятстваща проверката, или при неверни сведения проектът се декласира.“ | IV.1, p. 12; Приложение 5, pp. 25–28 | Disqualifier | AI was used for code and docs (git history has `Co-Authored-By: Claude`), so sections А, Б and В are required. See R-AI rows. | `docs/noit/ai-declaration.md`, `docs/noit/ai/` | Rows R-AI-01 to R-AI-08 | E-09, E-16 | In progress (sections А, Б and В written, merged 2026-12-08 in #57; open author questions at the top of the file; unsigned) |

## 3. The AI declaration (Приложение 5, pp. 25–28)

| ID | Requirement | Exact source | Mandatory? | Interpretation | Project component | Verification method | Evidence | Status |
|---|---|---|---|---|---|---|---|---|
| R-AI-01 | „Използвал съм средства с ИИ за:“ with „Да“ / „Не“ for „Разработване на проекта — идеи, код, данни, визуални и други материали“, „Документация, презентация и материали за представяне“ and „ИИ като част от функционалността на проекта“ | Прил. 5, p. 25 | Disqualifier (via R-DQ-07) | Every area gets an answer. Development: Да. Documentation: Да. Functionality: Не today (no AI in the app); Да once the planned AI tutor ships. | Declaration | Compare with git history and `lib/` | E-09, E-16 | In progress |
| R-AI-02 | „Подписват всички участници“ | Прил. 5, p. 25 | Yes | Yavor and Viktor both sign. | Declaration | Signed copy | – | Needs Yavor |
| R-AI-03 | „Попълва се отделна карта за всеки инструмент или различна използвана конфигурация. Картите се означават А01, А02 и т.н.“ | Прил. 5, Раздел А, pp. 25–26 | Disqualifier (via R-DQ-07) | Card fields: tool and provider, model and version, address, mode of use, period, users, role, goals, linked Б records, settings, environment, access, service changes; for AI in the product also the integration module and how to start it without personal keys. One card per tool and configuration (Claude Code, Gemini/Antigravity, Greptile, local FLUX, TTS models, …). | `docs/noit/ai-declaration.md` | Every tool in `docs/noit/ai/` and the commit trailers has a card | E-09 | In progress (cards written in #57, merged 2026-12-08; not re-checked against every tool here) |
| R-AI-04 | „Копира се за всяка задача или свързана последователност от взаимодействия. Записите се означават Б01, Б02 и т.н. Пълните разговори и големите файлове се прилагат отделно с препратки към тях.“ | Прил. 5, Раздел Б, pp. 26–27 | Disqualifier (via R-DQ-07) | Each record: task, prompts (exact text or path), context, result, where used (file, commit), own work, how checked, steps to reproduce. One record per task; the Stop hook exports every Claude Code session to `docs/noit/ai/`. | `docs/noit/ai/`, declaration | Each Б record points to existing files | E-09, E-16 | In progress |
| R-AI-05 | „Всеки запис от приложение Б сочи към съответните файлове от този опис. Посочвайте относителни пътища в предадения архив.“ and „3 Проверка преди предаване“ (six checkboxes) | Прил. 5, Раздел В, pp. 27–28 | Disqualifier (via R-DQ-07) | An inventory of evidence files with relative archive paths, each linked to its Б record, plus the six-item pre-submission check. The archive keeps `docs/noit/ai/` and the inventory lists it. | Declaration; archive | Every path in В exists in the archive | E-09, E-16 | In progress |
| R-AI-06 | „За многократна еднотипна помощ … може да се попълни общ запис Б. Посочват се периодът, всички засегнати файлове … Само избрани примерни заявки не доказват пълния обхват.“ | Прил. 5, В т. 2, p. 27 | Yes | Code completion and repeated edits need the period, all files and the change history (git log), not samples. | Declaration | Read the shared records | E-09 | In progress |
| R-AI-07 | „Не включвайте пароли, API ключове или данни за лични профили.“ and „При заличаване на лични данни или тайни се използват ясни заместители, например [API_KEY]. Отбелязват се видът и причината за заличаването…“ | Прил. 5, p. 26; В т. 2, p. 27 | Yes | `redact()` in `tool/ai_log/export.py` strips secrets on export. | `tool/ai_log/` | Secret scan over `docs/noit/ai/` | E-16 | Implemented (scanner in the export; not re-run 2026-12-08) |
| R-AI-08 | „При разрешена нова версия на проекта декларацията и приложенията се актуализират и се предават в съответния срок.“ | Прил. 5, В т. 2, p. 27 | Yes | Every resubmitted version carries an updated declaration. | Release checklist | Declaration date ≥ release date | – | Not started (no submission yet) |

## 4. Documentation and the archive (Приложение 1, pp. 18–19)

| ID | Requirement | Exact source | Mandatory? | Interpretation | Project component | Verification method | Evidence | Status |
|---|---|---|---|---|---|---|---|---|
| R-DOC-01 | „Документацията на проекта е файл във формат pdf с име на файла, съвпадащо с регистрационния номер на проекта. В него се прави детайлно представяне на проекта с илюстрации от потребителския интерфейс.“ | Прил. 1, p. 18 | Yes | `221.pdf`, made from `docs/noit/documentation.md`, with real screenshots. | `docs/noit/documentation.md` | PDF exists, name `221.pdf`, screenshots from the submitted build | E-10 | In progress (draft; PDF not made) |
| R-DOC-02 | „1. ТЕМА: 2. АВТОРИ (за всеки се посочват: трите имена, ЕГН, телефон, имейл, училище, клас): 3. РЪКОВОДИТЕЛ (трите имена, телефон, имейл, длъжност): 4. РЕЗЮМЕ:“ with „4.1. Цели“ … „4.7. Заключение“ | Прил. 1, p. 18 | Yes | All headings present in that order. Personal data goes only into the PDF, never into git (the repository is public). | `docs/noit/documentation.md` | Compare headings with the list | E-10 | In progress |
| R-DOC-03 | „…формат А4, размер на символите 12, междуредие 1.5 реда, шрифт – Times New Roman.“ | Прил. 1, p. 18 | Yes | Check the PDF's page size and fonts. | PDF build | `pdffonts`, `pdfinfo` on `221.pdf` | – | Not started |
| R-DOC-04 | „Цялата предавана информация трябва да бъде групирана в архив с име – номера на проекта от регистрацията…“ | Прил. 1, p. 18 | Yes | Archive `221.zip`. | `tool/noit_archive.sh` | Run the script; list the archive | E-32 | Implemented: `bash tool/noit_archive.sh 221 HEAD` builds `build/noit/221.zip` (run 2026-12-08); it reports the missing files of R-DOC-05 |
| R-DOC-05 | „Минимална задължителна структура“: `README.md`, `LICENSE`, `CHANGELOG.md`, `src/`, `tests/`, `assets/`, `docs/noit/1234.pdf`, `docs/installation.md`, `docs/user-guide.pdf`, `docs/architecture.md`, `docs/testing.md`, `docs/security.md`, `docs/online-addresses.md`, `docs/third-party-resources.md`, `presentation/presentation.pptx`, `presentation/presentation.pdf`, `demo/demo-video.mp4` | Прил. 1, pp. 18–19 | Yes („Минимална задължителна структура“) | Flutter needs `lib/` and `test/`; the archive script maps them to `src/` and `tests/` (Q-04). | Repository and archive | Check each path | E-03, E-06, E-07, E-11, E-15, E-32 | In progress: the archive script (E-32, run 2026-12-08) found README, LICENSE, CHANGELOG, `src/`, `tests/`, `assets/` and the six `docs/*.md`; missing: `docs/noit/221.pdf`, `docs/user-guide.pdf`, `presentation/presentation.pptx` and `.pdf`, `demo/demo-video.mp4`, the release APK |
| R-DOC-06 | „Най-важното е всяка папка от архива да съдържа действително необходимите файлове, а тези които не се използват могат да бъдат изпуснати.“ | Прил. 1, p. 19 | Yes | No empty or filler folders; leave out folders that do not apply. | Archive | List the archive | – | In progress |

## 5. Registration, rounds and deadlines (II.2, schedule pp. 14–17)

| ID | Requirement | Exact source | Mandatory? | Interpretation | Project component | Verification method | Evidence | Status |
|---|---|---|---|---|---|---|---|---|
| R-REG-01 | „…всеки ученик трябва да има валиден адрес на електронна поща и персонална регистрация на сайта … Регистрацията трябва да бъде на български език и да включва актуални данни за ученика…“ | II.2.1, p. 2 | Yes | Both authors have their own edusoft profile. | edusoft profiles | Authors confirm | E-20 | Needs Yavor (Yavor's done; Viktor's profile not confirmed in the record) |
| R-REG-02 | „Регистрацията на проект задължително е на български език и включва: име на проекта, ръководител на проекта, анотация, възрастова група и направление, в което участва.“ „Анотацията включва анализ на потребностите, цел, задачи, потребители, основни очаквани характеристики, съществуващи решения и план за реализация.“ Schedule: „До 12.12.2026 г. … Регистриране на идеен проект на сайта на олимпиадата.“ | II.2.2, pp. 2–3; schedule p. 14 | Yes | Done as no. 221. | `docs/noit/registration.md` | Read the record | E-20 | Implemented 2026-12-07 (recorded by Yavor) |
| R-REG-03 | „Учениците защитават идейния си проект пред училищната комисия и демонстрират регистрацията си на сайта на олимпиадата.“ Schedule: „До 15.12.2026 г. … Представят разпечатка от регистрираната на сайта анотация на проекта. Отговарят на поставени от комисията въпроси.“ and „Отстраняват пропуските в регистрациите на проектите в съответствие с препоръките на училищната комисия.“ | II.2.2, p. 3; schedule p. 14 | Yes | School round, defended with a printout of the annotation. School round. | Authors | Commission protocol | – | Needs Yavor (due 2026-12-15) |
| R-REG-04 | „…ученикът, в случай че има навършени 16 години, или съответно родителят/настойникът/попечителят, носещ родителска отговорност за ученика, предварително подава до директора на училището, в което се обучава, декларация за информираност и съгласие…“ | II.2.1, p. 2; Прил. 2–3, pp. 20–23 | Yes | Приложение 2 (parent) or Приложение 3 (student aged 16 or more). Personal forms; never stored in git. | Authors | Authors confirm | – | Needs Yavor |
| R-REG-05 | Regional round: „със същия проект … който вече трябва да има завършен вид“. | II.2.3, p. 3 | Yes | The submitted build is complete (R-DEF-02). | Whole project | See R-DEF-02 | – | In progress |
| R-REG-06 | „до 25.02.2027 г. … Предават на училищна комисия документацията – приложение 1, и декларация – приложения 2, 3 и 4, на хартиен носител.“ | Schedule p. 15 | Yes | Print and sign. | Authors | – | – | Not started (due 2027-02-25) |
| R-REG-07 | „Всеки участник преди областния кръг е длъжен да качи цялата информация, свързана с проекта (изходни кодове; изпълними кодове; документация; презентация; указания за инсталация и изпълнение и други необходими файлове; адрес, на който е публикуван проектът – за интернет базирани проекти)…“ Schedule: „до 1.03.2027 г. Качват на edusoft.fmi.uni-sofia.bg по дадени там указания изходни и изпълними кодове, документация и всички други документи, свързани с проектите.“ | Schedule p. 16; II.2.1, p. 2 | Yes | Upload the archive (R-DOC-04) and the APK. | Archive | Upload receipt | – | Not started (due 2027-03-01) |
| R-REG-08 | „При самата регистрация в областния кръг всеки участник предава на електронен или хартиен носител попълнена и подписана декларация (Приложение 4).“ and „В актуализирания архив се предоставя … сканирано копие на декларацията (Приложение 4).“ | II.2.1, p. 2; Прил. 4, p. 24 | Yes | List licensed tools, trial versions, „Програмният код е мое дело“, and the origin of resources; grants GPL use in Bulgarian education. | `docs/noit/declaration-appendix-4.md` | Signed copy | E-33 | In progress (draft merged 2026-12-08 in #55; unsigned) |
| R-REG-09 | Schedule: „Защитават публично проектите пред областните комисии и всички други ученици, учители и гости чрез презентация и демонстрация на проекта.“ II.2.3: „При защитата на проекти се оценява представянето на проекта с акцентиране на най-важните елементи, спазването на регламента за време, начина на изказване, контакта с публиката, точността при отговарянето на въпроси, адекватната реакция при задаване на въпроси, подходящото поведение при технически проблем.“ | II.2.3, p. 3; schedule p. 16 | Yes | Defences by 2027-03-06. Rehearse with the 20-minute national limit in mind; have an offline fallback demo. | `presentation/`, `demo/` | Timed rehearsal | – | Not started |
| R-REG-10 | „Националният кръг се провежда в два етапа … 1. Етап: „Тест по информационни технологии“; 2. Етап: „Защита на разработените проекти“.“ „Защитата на всеки проект е в рамките на 20 минути, включително и времето за задаване на въпроси.“ IV.3: „Теглото на теста в крайната оценка на всеки един участник е 50%…“ | I.2.4, pp. 3–4; IV.3, p. 12; schedule pp. 16–17 | Yes, if admitted | National round on 2027-05-08; one-hour individual test. The test syllabus is published by 21.12.2026 (p. 15). | Authors | – | – | Not started |
| R-REG-11 | „Актуализация с окончателна версия на проект е възможна в периода от обявяване на допуснатите проекти до началото на националния кръг. В актуализирания архив се предоставя гореописаната документация, свързана с проекта, и сканирано копие на декларацията (Приложение 4).“ | II.2.1, p. 2 | Optional | If used, the AI declaration is updated too (R-AI-08). | Archive | – | – | Not started |

## Recommendations in the regulation (not rules)

| ID | Recommendation | Exact source | Status |
|---|---|---|---|
| REC-01 | „Добра практика е приложенията за мобилни устройства да са публикувани в съответните официални магазини.“ | II.2, p. 5 | Not started (Play listing planned, `docs/installation.md`) |
| REC-02 | The direction's example „Самоучител – самообучаваща програма, която предоставя материал за изучаване, усвояване и неговата проверка чрез различни медийни формати и набор от инструменти.“ Describes the kind of product, not a rule. | II.2, p. 6 | Implemented (text, audio, speech, exercises; README "What it does") |

Rules for the other directions (II.2, pp. 4–10) and their protocols
(Приложения 6а, 6б, 6г–6ж) do not apply to Stufe. Приложение 7 and the
commission duties in III are for the commissions, not the authors.

## Our engineering suggestions (not in the regulation)

| ID | Suggestion | Why |
|---|---|---|
| ENG-01 | Recheck the PDF's SHA-256 whenever a new regulation file appears. | A changed regulation must not go unnoticed. |
| ENG-02 | Run the `noit-grader` skill at each gate and before each deadline; keep its report next to the commit it graded. | The score is only meaningful against a known version. |
| ENG-03 | Keep personal data (ЕГН, phones, emails) only in the PDF for upload, never in git. | The repository is public; Приложение 1 still requires the data. |
| ENG-04 | Have a recorded demo and an offline build ready for each defence. | II.2.3 judges the reaction to technical problems. |

## Open questions for Yavor

| ID | Question | Sources | Our default until decided |
|---|---|---|---|
| Q-01 | IV.2 counts „автоматични тестове, използване на система за контрол на версиите (предоставен акаунт за достъп)“ among the 35 implementation points, but the 6в protocol (p. 31) has no such bullets (6д, 6е and 6ж do). Is access to the repository expected? | IV.2, p. 12; Прил. 6в, p. 31 | Treat both as scored. The repository has been public since 2026-12-07, so no account is needed; say so in `docs/online-addresses.md`. |
| Q-02 | 6в scores „Спазени са книжовно-езиковите норми“. Stufe's UI is English until the Bulgarian interface ships (BRIEF §1.4, amended 2026-12-12; `docs/BULGARIAN_PLAN.md`). Will the jury expect Bulgarian in the interface? | Прил. 6в, p. 31; BRIEF §1.4 | Bulgarian documentation follows Bulgarian norms; the English UI and German content must be correct in their own languages. Decide whether to say this in the defence. |
| Q-03 | When does the online window start? IV.1 says one week before the regional round starts; II.2 says from the registration for the regional round to the end of the national round. | IV.1, p. 11; II.2, p. 5; schedule pp. 15–17 | From 2027-01-30 (submissions open) to at least 2027-06-11 (one month after results on 2027-05-11). |
| Q-04 | Приложение 1 shows `src/` and `tests/`; Flutter needs `lib/` and `test/`. | Прил. 1, p. 18 | `tool/noit_archive.sh` maps `lib/` → `src/` and `test/` → `tests/` (seen in the 2026-12-08 run); the repository keeps Flutter's layout. |
| Q-05 | Does `docs/user-guide.pdf` have to be a PDF, or is the Markdown enough? | Прил. 1, p. 18 | Make the PDF from `docs/user-guide.md` for the archive. |
