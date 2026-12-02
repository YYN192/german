---
name: stufe-assets
description: Make custom raster art for Stufe (empty states, onboarding, lesson and topic illustrations, store graphics) with free local FLUX.1-schnell on this Mac, in Stufe's own style so it does not look AI-made. Use when a screen needs an illustration or image, or when asked to "make art", "generate an image", "illustration for X", "store screenshot background".
allowed-tools:
  - Bash(mflux-generate *)
  - Bash(sips *)
  - Bash(mkdir -p build/art*)
---

# Stufe assets

Free and offline: FLUX.1-schnell (Apache-2.0, output usable commercially)
through `mflux` on Apple Silicon. No paid service, no API key. Higgsfield
and fal are paid; do not use them for Stufe.

If `mflux-generate` is missing, stop and ask Yavor to run
`uv tool install mflux` (a new tool needs his approval). The first run
downloads about 7 GB of model weights once.

## Before generating

1. Ask whether an image is the right answer. Icons, chips, badges and
   simple shapes are Flutter widgets or Material Symbols, not images.
2. One style for the whole app. Read `lib/core/theme/stufe_tokens.dart`
   and `docs/research/` first; the palette below is copied from the light
   tokens and must stay in sync.
3. No text in any image: FLUX garbles letters, and German belongs in
   JSON content, never baked into pixels.

## House style (paste into every prompt)

> flat paper-cut illustration, two or three flat colours, visible paper
> grain, slightly imperfect hand-cut edges, generous empty space, plain
> warm off-white background #FAF6EE, ink #1E1C19, accent #A85600, one
> supporting colour from #1F5AA6 / #2B7432 / #B3261E, no gradients, no
> text, no letters, no 3D render, no glossy lighting

Subject first, then the house style. Keep subjects concrete and
European-everyday (a tram stop, a bakery counter, a kitchen table),
not generic "student with laptop".

## Generate drafts

```bash
mkdir -p build/art
mflux-generate --model schnell --quantize 4 --steps 4 \
  --width 1024 --height 768 --seed 101 \
  --prompt "<subject>, <house style>" \
  --output build/art/<name>-s101.png
```

- Make 3 to 4 drafts with different seeds; `build/` is gitignored.
- Read every draft with the Read tool and reject it for any AI tell:
  extra or melted fingers, mushy pseudo-text, glossy 3D look, purple or
  rainbow gradients, symmetrical stock-photo framing, colours outside the
  palette, busy background.
- Show Yavor the best two; he picks. Never ship an unreviewed image.

## Ship the chosen image

1. Resize to the largest size it is drawn at (usually 2x of its logical
   size, at most 1024 px wide):
   `sips -Z 1024 build/art/<file>.png --out assets/images/<name>.png`
2. Register `assets/images/` in `pubspec.yaml` (once).
3. Add a line to `assets/images/CREDITS.md`: file, date, model
   (FLUX.1-schnell 4-bit, mflux), seed, full prompt.
4. Give every image a `semanticLabel` (English, in `strings.dart`) or
   `excludeFromSemantics: true` if it is decorative.
5. Note the APK size change in `docs/PERF_LOG.md` (measured, never
   guessed), and the first use of generated art in `docs/DECISIONS.md`.
6. Run the gates (skill `stufe-gates`).
