# Stufe promo site

A static one-page site. Live at <https://stufe-app.vercel.app> since 2026-12-12.

```bash
python3 -m http.server 8765 -d site
```

## The page

One page, `index.html` with `site.css`, redesigned by hand on 2026-12-12.
`download.html` only redirects to it.

To change it: edit, serve locally, look at screenshots at 390 and 1440, then
open a pull request.

## Deploy

Merge to `main`. The Vercel project `stufe-app` (free plan) is connected to
GitHub and deploys this folder, because its Root Directory is set to `site`.
Without that setting it deploys the repository root and the page returns 404.

## Still open

- Settle the permission for the course material shown in the screenshots.
- Add the skills used to `docs/noit/ai-declaration.md`.
- The screenshots are from `main` (eb55a2f), 860 px wide. The download button
  gives v1.1.0, which looks older. Cut a release, or recapture from v1.1.0.

## Third-party parts

| Part | Licence |
|---|---|
| Android phone mockup from Magic UI, ported in `android-phone.js` | MIT |
| Stufe Serif and Stufe Sans (`fonts/`) | SIL OFL, `fonts/OFL-*.txt` |
