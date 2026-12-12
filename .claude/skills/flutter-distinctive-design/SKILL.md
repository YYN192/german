---
name: flutter-distinctive-design
description: >-
  Visual design standard for Flutter UI in this project — use whenever styling,
  theming, or building the look of a screen, widget, or component, and whenever a
  request risks producing generic "AI slop" Material defaults. Enforces
  intentional typography (Google Fonts pairings beyond Inter/Roboto), a committed
  color/theme system via ThemeData + design tokens (ThemeExtension) instead of
  scattered hex, and purposeful motion. Pair with `flutter-bloc` (which owns
  architecture + responsive layout); this skill owns how it looks.
---

> **In Stufe:** fonts are bundled assets (Source Serif 4 and Stufe Sans in `assets/fonts/`); never add
> `google_fonts` or fetch fonts at runtime (BRIEF §1.2). Where this skill shows `GoogleFonts.*`, use
> the bundled families through the theme in `lib/core/theme/` instead. The project docs win over
> this skill wherever they disagree. Fraunces and the current palette are not final: VISION §7
> (2026-12-07) asks for a new bundled font that covers German and Cyrillic, a paper look and a
> new logo, each in its own issue.

# Flutter Distinctive Design (anti-"AI slop")

Default Material output looks generic because the statistically-average choice is
the generic one. This skill forces intentional choices. `flutter-bloc` owns
*structure*; this owns *appearance*.

## The slop tells — do NOT ship these

- Bare `ThemeData()` / default `ColorScheme` (the stock indigo/purple seed).
- `Inter` or `Roboto` for everything, at default weights.
- A flat gray 1px border around every `Card`.
- Raw hex scattered through widgets (`Color(0xFF6200EE)` inline).
- Everything `mainAxisAlignment.center`, timid, evenly-spaced, no hierarchy.
- Zero motion — every state change is an instant hard cut.
- Default `elevation` drop shadows everywhere.

## 1. Commit to a theme system — never inline hex

Define the palette **once** via `ColorScheme.fromSeed`, then reference roles
(`colorScheme.primary`, `.surface`, `.onSurface`) — never raw `Color(0x...)` in a
widget. Choose a real seed color with intent, not the default.

```dart
// core/theme/app_theme.dart
final ColorScheme _scheme = ColorScheme.fromSeed(
  seedColor: const Color(0xFF0B6E4F),   // deliberate — a deep emerald, not stock indigo
  brightness: Brightness.light,
);

ThemeData buildTheme() => ThemeData(
  useMaterial3: true,
  colorScheme: _scheme,
  textTheme: _textTheme,                 // see §2
  extensions: [AppTokens.light],         // see §3
);
```

**Color discipline (60/30/10):** one dominant color ≈60%, one neutral ≈30%, one
sharp accent ≈10%. Extend each with tints/shades — don't introduce new hues. Keep
semantic colors (success/warning/error/info) separate from brand hues. Always
define **both** `Brightness.light` and `.dark` schemes.

## 2. Typography — one rule, roles, no ad-hoc styles

**In Stufe the pairing is fixed** (`docs/research/TYPOGRAPHY.md`): every
German string is set in Source Serif 4 (`StufeSerifText` up to 27sp,
`StufeSerifDisplay` from 28sp); everything else is Stufe Sans, a renamed
Source Sans 3. No `google_fonts`, no other family, no runtime fetching. Do
not pick a new pairing for a screen.

- **Roles, not values.** Use `Theme.of(context).textTheme` for English and
  `context.stufeText` (hero, headword, word, lemma, body, small, ipa) for
  German. Render German with `GermanText`, never a plain `Text`
  (`test/core/german_rule_test.dart`).
- **No literals.** No `fontSize:`, `fontFamily:` or `FontWeight.w700` outside
  `lib/core/theme/` (`test/core/no_stray_type_test.dart`). Sizes come from
  the nine steps in `StufeScale`; weights are 400 and 600.
- **Eyebrows** are `labelSmall` (real small caps from the font), never
  `toUpperCase()`. Sentence case everywhere. No justified text.
- **Details.** `nb()` between a number and its label, `balanceTail()` on
  headlines, curly quotes. Display and hero roles stop at 1.3x text scale.
- **A new style** is a new role in `stufe_type.dart` plus an entry in
  `TYPOGRAPHY.md`, not a `copyWith` on a screen.

General guidance that still holds: set `letterSpacing`/`height` deliberately
(tight on large display, 1.20-1.45 line height on body), keep a clear type scale,
and respect `MediaQuery.textScalerOf`.

## 3. Design tokens via `ThemeExtension` — one source of truth

Instead of magic numbers (`EdgeInsets.all(16)`, `Radius.circular(12)`) scattered
around, define tokens once as a `ThemeExtension` and read them from context. This
is the mechanism that keeps spacing/radius/motion consistent and swappable.

```dart
// core/theme/app_tokens.dart
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.spaceSm, required this.spaceMd, required this.spaceLg,
    required this.radius, required this.motionFast,
  });
  final double spaceSm, spaceMd, spaceLg, radius;
  final Duration motionFast;

  static const light = AppTokens(
    spaceSm: 8, spaceMd: 16, spaceLg: 24, radius: 14,
    motionFast: Duration(milliseconds: 180),
  );

  @override
  AppTokens copyWith({double? spaceSm, double? spaceMd, double? spaceLg,
      double? radius, Duration? motionFast}) => AppTokens(
        spaceSm: spaceSm ?? this.spaceSm, spaceMd: spaceMd ?? this.spaceMd,
        spaceLg: spaceLg ?? this.spaceLg, radius: radius ?? this.radius,
        motionFast: motionFast ?? this.motionFast);

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) {
    if (other is! AppTokens) return this;
    return AppTokens(
      spaceSm: lerpDouble(spaceSm, other.spaceSm, t)!,
      spaceMd: lerpDouble(spaceMd, other.spaceMd, t)!,
      spaceLg: lerpDouble(spaceLg, other.spaceLg, t)!,
      radius: lerpDouble(radius, other.radius, t)!,
      motionFast: lerpDuration(motionFast, other.motionFast, t),
    );
  }
}

// usage in a widget:
final t = Theme.of(context).extension<AppTokens>()!;
Padding(padding: EdgeInsets.all(t.spaceMd), child: ...);
```

## 4. Separate content without the gray box

The #1 slop tell is a gray 1px border around every card. Separate content by, in
order: **(1) whitespace**, then **(2) a 3–5% background-lightness shift**
(`colorScheme.surfaceContainerHighest`), then **(3) soft elevation / tint**. Add a
border only if all three fail — and never a flat mid-gray line.

## 5. Purposeful motion — not static, not gratuitous

Animate state transitions so the UI feels alive; keep it fast (≈150–250ms) and on
GPU-cheap properties (opacity, transform, color) — avoid animating layout every
frame.

- `AnimatedContainer` / `AnimatedOpacity` / `AnimatedSwitcher` — implicit
  transitions between two states (use the token duration).
- `Hero(tag: ...)` — shared-element transition between routes (list → detail).
- Staggered reveals — sequence list items in with a small per-index delay on first
  build (via `AnimationController` + `Interval`, or `flutter_animate`).
- `PageTransitionsTheme` — replace the default platform route transition with a
  chosen one for a consistent feel.

```dart
final t = Theme.of(context).extension<AppTokens>()!;
AnimatedSwitcher(
  duration: t.motionFast,
  transitionBuilder: (child, anim) =>
      FadeTransition(opacity: anim, child: child),
  child: loaded
      ? _Content(key: const ValueKey('content'))
      : const _Skeleton(key: ValueKey('skeleton')),
);
```

## Definition of done for any styled screen

- No inline hex, no magic spacing/radius numbers — everything via `colorScheme`,
  `textTheme`, or `AppTokens`.
- A non-default font pairing applied through `textTheme`.
- A deliberate seed color; both light and dark schemes defined.
- Cards separated by space/tint, not a gray border.
- At least one purposeful transition on the main state change.
- Verified against `flutter-bloc` for architecture + responsive layout.
