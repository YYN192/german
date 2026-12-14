# Online addresses

Every address where a part of Stufe can be reached, and the test
accounts for each role. The НОИТ regulation requires online parts to be
reachable at the addresses in this file, signed out, during the whole
checking period, and test accounts for every role (Регламент 2026–2027,
IV.1 and II.2 „Софтуерни приложения").

## Status on 2026-12-14

The app has **no online part yet**; only the promo page is online. The
app works fully offline, the release APK does not request `INTERNET`,
and there are no accounts, so there are no test accounts to give.
Accounts, sync, Stufe Studio and a web version are planned
(`docs/CLOUD_DECISION.md`, `docs/WORKPLAN.md` phases C2–C7).

| Part | Address | Signed-out check | Status |
|---|---|---|---|
| Source code (GitHub) | https://github.com/YYN192/german | – | **Public** since 2026-12-07 (GPL-3.0); the jury can read it without an account |
| Releases with the APK | https://github.com/YYN192/german/releases | – | Public, like the repository |
| Google Play listing | none | – | Not published |
| App Store listing | none | – | Not published; a native iOS app is planned by 01.03.2027 (`docs/VISION.md` §4) |
| Supabase project (sync, sign-in) | none | – | Planned, phase C2 |
| Stufe Studio (content management) | none | – | Planned, phase C5 |
| Web version of the app | none | – | Planned, phase C6 |
| Promo page | https://stufe-app.vercel.app | 2026-12-14: `curl -s -o /dev/null -w '%{http_code}' https://stufe-app.vercel.app` gave 200 | Live: a static page from `site/`. Vercel project `stufe-app` on Yavor's account (`yyn192`), connected to this repository with Root Directory `site`; a push to `main` deploys it (checked in Vercel on 2026-12-14). We might buy our own domain; none is bought or chosen yet (`docs/VISION.md` §4). Stays listed and online (`docs/DECISIONS.md`, 2026-12-14) |

## Test accounts

| Role | What it can do | Login | Status |
|---|---|---|---|
| Learner | Sync its own progress | – | Not created: accounts do not exist yet |
| Learner with Stufe Plus | Everything a learner can do, plus the AI tutor | – | Not created: the tutor is not built yet. The jury gets this account (`docs/VISION.md` §3) |
| Reviewer | Read drafts in Studio, comment, approve or reject | – | Not created |
| Admin | Everything in Studio: write, publish, retire, manage roles | – | Not created |

Roles are defined in `docs/CLOUD_DECISION.md` → Roles. The accounts
must be created on the live project and checked from a signed-out
browser before the upload. Use passwords made only for the jury and
never reused anywhere else.

## The required availability window

From the regulation, both conditions apply:

- IV.1: online parts reachable "поне една седмица преди началото на
  областния кръг и поне един месец след завършване на финалния кръг".
- II.2 („Софтуерни приложения"): internet applications reachable "на
  практика от регистрацията за областния кръг до завършването на
  националния кръг".

On the 2026–2027 schedule, electronic submission for the regional round
opens on 2027-01-30, regional defences end by 2027-03-06, and the
national round is on 2027-05-08. The safe window is therefore
**2027-01-30 to at least 2027-06-08**, at any time of day. A free
Supabase project pauses after a week without activity
(`docs/CLOUD_DECISION.md` → Hosting), so the keep-alive job and an
uptime check must cover the whole window.

## To fill in before the upload (by 2027-03-01)

For each live part: the exact address, the date it was last checked
signed out, and the result. For each role: the login and the date it
was last checked against the live project.
