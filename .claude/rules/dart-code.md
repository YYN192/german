---
paths:
  - "lib/**/*.dart"
---

# Dart code in lib/

- Load the `flutter-bloc` skill before writing Dart, and
  `flutter-distinctive-design` before changing how a screen looks.
- Layers: `domain/` (entities, repository interfaces, services, use
  cases; pure Dart, no Flutter, no drift), `data/` (drift, JSON, platform),
  `presentation/` (pages, widgets, cubits/blocs). Wire new classes in
  `lib/app/di.dart` (get_it).
- Repositories return `Result<T>` (`Ok` / `Err` with a `Failure`) and never
  throw across the boundary.
- States are sealed classes with `Equatable`; no `freezed`. Code
  generation is drift only.
- UI strings live in `lib/core/l10n/`: English in `strings.dart` until the
  ARB files land, then English and Bulgarian ARB. German comes
  from content, never from Dart literals.
- Colours, spacing and type come from the theme tokens in
  `lib/core/theme/` (`context.tokens`, `StufeTokens`), never inline hex.
- Pages pushed over the tabs with their own scroll padding need
  `.withBottomInset(context)` (edge to edge).
- A new tab page needs the `ReloadWhenShown` wrapper in `router.dart`.
- Time comes from `Clock` and randomness from `Rng`
  (`lib/core/time`, `lib/core/random`), so tests can control both.
- Lints are strict (`analysis_options.yaml`): trailing commas, final
  locals, single quotes, no `print`, no unawaited futures.
- Comments say why, in the same density as the surrounding file.
