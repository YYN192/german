# Задължителни изисквания — the disqualification gate

Source: Регламент НОИТ 2026–2027, section **IV.1**, pages 11–12.

> Проекти, за които не е спазено дори и едно от задължителните изисквания, не се допускат до
> участие в олимпиадата и се **декласират**.

Evaluate all seven **before** scoring any points. One failure ⇒ verdict `ДЕКЛАСИРАН`.

---

## 1. Зачитане на авторски права

> никъде в текст или ресурси, използвани в проекта, не трябва да се нарушават някакви авторски права

**Check**: a third-party inventory exists and is complete — every runtime and dev dependency, font,
icon, image, screenshot, code excerpt, documentation excerpt, dataset and generated asset, each with
source, author, licence and redistribution status. Any distributed item with a blank licence field
is a failure. Fonts and vendor documentation excerpts are the usual offenders.

**Note**: a GPLv3 licence on original code does **not** grant permission to redistribute
incompatible third-party assets.

**Fails if**: no inventory; any distributed asset with unknown provenance; vendor documentation
copied wholesale; unlicensed icons or fonts.

---

## 2. Предоставяне на изходни кодове

> всеки ученик трябва да предостави пълните изходни кодове на своите програми като част от
> документацията на проекта

**Check**: complete source in the submitted archive, matching the deployed release commit exactly.

**Fails if**: source is partial; the archive does not match the deployed build; generated artifacts
are submitted in place of source.

---

## 3. Достъп до онлайн проекти

> всеки проект, свързан с присъствие в интернет, трябва да бъде наличен в интернет на указаните от
> учениците в документацията адреси, по всяко време на проверка на проектите (поне една седмица
> преди началото на областния кръг и поне един месец след завършване на финалния кръг)

**Check**: the documented URL responds to a **signed-out** request and lands on the application —
not on a login wall belonging to the hosting provider. Verify with an actual unauthenticated
request, not a browser session that may carry cookies.

**Fails if**: the URL 302s to a provider SSO page; the deployment is protected; the address in the
documentation differs from the live one; the site is down during the required window.

> Specific to Stufe: from phase C2 the Supabase project and Stufe Studio count as "online". A paused
> free Supabase project or a Studio URL behind a login wall of the host during the window is a
> **disqualification**, not an inconvenience (`docs/CLOUD_DECISION.md` → НОИТ).

---

## 4. Тестови акаунти при наличие на потребителски роли

> учениците да предоставят в документацията тестови акаунти за всички потребителски и
> административни роли, чрез които комисията да може да провери функционирането на проекта за
> всяка една от тях

**Check**: credentials for **every** role are present in the documentation and actually work against
the live deployment. For Stufe that means a learner, a reviewer and an admin account
(`docs/CLOUD_DECISION.md` → Roles), each checked against the live Supabase project.

**Fails if**: any role lacks working credentials; the accounts exist only locally; the credentials
in the documentation are stale.

---

## 5. Лиценз на проекта

> всеки проект се предоставя с лиценз в съответствие с изискванията на общото право на обществено
> ползване ГНУ (GNU General Public License version 3)

**Check**: a complete, unmodified GPLv3 text at `LICENSE`, plus appropriate source notices. Also
requires the Приложение 4 declaration, in which the author states which licensed development tools
were used, that the program code is their own work, and the provenance of every resource.

**Fails if**: no `LICENSE`; a different licence; a truncated or paraphrased GPL text; a dependency
whose licence is incompatible with GPLv3 redistribution.

---

## 6. Еднократно участие на национален кръг

> проект, който е участвал на национален кръг, независимо в коя категория, не се допуска за
> повторно участие

**Check**: the project has never reached a НОИТ national round before. A different project by the
same author is fine.

**Fails if**: this project competed nationally in any previous year, in any category.

---

## 7. Декларация за използване на ИИ (new in 2026–2027)

> Да попълни декларация за използване на ИИ както е указано в Приложение 5. Ако се установи
> използване на ИИ без изискуемото подробно описание, при съществена непълнота, възпрепятстваща
> проверката, или при неверни сведения проектът се декласира.

**Check**: Приложение 5 (regulation pages 25–28) is filled in for every author. Stufe uses AI in all
three areas (code, documentation, and the docs' research), so every row is „Да" and sections А, Б, В
are required:
- **А** — one card per AI tool or configuration (A01, A02 …): tool, provider, model and version,
  how it was used, period, who used it, role, settings, environment, access requirements.
- **Б** — one record per task or related sequence (Б01 …): task, prompts (exact text or a path to
  the full record), context given, result, where it is used (file, commit), own changes, how it was
  checked, steps to reproduce. Repeated similar help (code completion) may share one record, but it
  must name the period, every affected file and the change history; sample prompts alone do not
  prove the full scope.
- **В** — an inventory of the evidence files in the archive with relative paths (e.g.
  `AI/requests/Б01.txt`, `AI/outputs/Б01.txt`), each linked to its Б record, plus the six-item
  pre-submission checklist.
- No passwords, keys or personal data in the records; redactions use placeholders like `[API_KEY]`.
- Updated and resubmitted with every new project version.

**Fails if**: no declaration; AI used but А/Б/В missing or too thin to verify; the declared use is
contradicted by the repository (for example `Co-Authored-By: Claude` commits while the form says
„Не"); a Б record points to evidence that is not in the archive.

---

## Reporting format for this gate

```
ДИСКВАЛИФИКАЦИОННА ПРОВЕРКА
1. Авторски права ................ PASS | FAIL | CANNOT-VERIFY-YET  — <evidence or reason>
2. Изходни кодове ................ …
3. Онлайн достъп ................. …
4. Тестови акаунти ............... …
5. GPLv3 лиценз .................. …
6. Еднократно участие ............ …
7. Декларация за ИИ .............. …

ВЕРДИКТ: ДОПУСНАТ | ДЕКЛАСИРАН | ОЩЕ НЕ Е ПРИЛОЖИМО
```

`CANNOT-VERIFY-YET` is legitimate before submission exists (there is no deployment to check at
Gate 1). It is **not** a pass. Track it as an open disqualification risk with an owner and a
deadline, and state plainly that it will become a `FAIL` if unresolved at submission.
