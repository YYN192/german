// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';

import 'package:stufe/core/theme/stufe_tokens.dart';

/// Bundled font families (see pubspec.yaml; no runtime fetching).
///
/// Two design families, three Flutter names: Source Serif 4 is cut twice
/// (optical size 18 for text, 60 for display) and Source Sans 3 is bundled
/// as "Stufe Sans" (its licence reserves the name "Source").
abstract final class StufeFonts {
  /// English, interface, figures and IPA.
  static const sans = 'StufeSans';

  /// All German text up to 27sp (optical size 18).
  static const serifText = 'StufeSerifText';

  /// German text from 28sp up (optical size 60).
  static const serifDisplay = 'StufeSerifDisplay';
}

/// The nine type sizes (sp). Nothing else is used; the eyebrow is the one
/// 14sp exception. Every role below picks from this list.
abstract final class StufeScale {
  static const double s13 = 13;
  static const double s15 = 15;
  static const double s17 = 17;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s28 = 28;
  static const double s34 = 34;
  static const double s44 = 44;
  static const double s56 = 56;
  static const double eyebrow = 14;

  static final sizes = {s13, s15, s17, s20, s24, s28, s34, s44, s56};
}

TextStyle _style(
  String family,
  double size,
  double lineHeight,
  FontWeight weight,
  double tracking,
  Color color, {
  bool even = false,
  List<FontFeature>? features,
}) => TextStyle(
  fontFamily: family,
  fontSize: size,
  height: lineHeight / size,
  fontWeight: weight,
  letterSpacing: tracking,
  color: color,
  fontFeatures: features,
  leadingDistribution: even
      ? TextLeadingDistribution.even
      : TextLeadingDistribution.proportional,
);

/// Real small caps from the font (never upper-cased text).
const smallCaps = [FontFeature.enable('smcp'), FontFeature.enable('c2sc')];

/// The 15 Material roles, set explicitly (family, size, height, weight,
/// tracking); nothing is left to Material's defaults. See
/// docs/research/TYPOGRAPHY.md.
abstract final class StufeTypeScale {
  static TextTheme textTheme(StufeTokens t, Brightness brightness) {
    final ink = t.ink;
    // Light text on a dark ground reads tighter: a little more air.
    final dark = brightness == Brightness.dark;
    final bodyHeight = dark ? 0.02 : 0.0;
    final bodyTracking = dark ? 0.1 : 0.0;
    TextStyle body(double size, double lh, double tracking) => _style(
      StufeFonts.sans,
      size,
      lh,
      FontWeight.w400,
      tracking + bodyTracking,
      ink,
    ).copyWith(height: lh / size + bodyHeight);
    const sans = StufeFonts.sans;
    const display = StufeFonts.serifDisplay;
    return TextTheme(
      displayLarge: _style(
        display,
        56,
        60,
        FontWeight.w500,
        -0.5,
        ink,
        even: true,
      ),
      displayMedium: _style(
        display,
        44,
        50,
        FontWeight.w500,
        -0.4,
        ink,
        even: true,
      ),
      displaySmall: _style(
        display,
        34,
        40,
        FontWeight.w500,
        -0.2,
        ink,
        even: true,
      ),
      headlineLarge: _style(
        sans,
        34,
        40,
        FontWeight.w600,
        -0.3,
        ink,
        even: true,
      ),
      headlineMedium: _style(
        sans,
        28,
        34,
        FontWeight.w600,
        -0.2,
        ink,
        even: true,
      ),
      headlineSmall: _style(sans, 24, 30, FontWeight.w600, 0, ink, even: true),
      titleLarge: _style(sans, 20, 26, FontWeight.w600, 0, ink),
      titleMedium: _style(sans, 17, 24, FontWeight.w600, 0, ink),
      titleSmall: _style(sans, 15, 20, FontWeight.w600, 0, ink),
      bodyLarge: body(17, 24, 0),
      bodyMedium: body(15, 21, 0),
      bodySmall: body(13, 18, 0.1),
      labelLarge: _style(sans, 15, 20, FontWeight.w600, 0.1, ink),
      labelMedium: _style(sans, 13, 16, FontWeight.w600, 0.2, ink),
      labelSmall: _style(
        sans,
        StufeScale.eyebrow,
        16,
        FontWeight.w600,
        0.8,
        t.inkMuted,
        features: smallCaps,
      ),
    );
  }
}

/// The German roles: every German string is set in the serif. Reach it with
/// `context.stufeText`; `GermanText(role: ...)` applies it.
@immutable
class StufeText extends ThemeExtension<StufeText> {
  const StufeText({
    required this.hero,
    required this.headword,
    required this.word,
    required this.lemma,
    required this.body,
    required this.small,
    required this.ipa,
  });

  factory StufeText.build(StufeTokens t, Brightness brightness) {
    const text = StufeFonts.serifText;
    const display = StufeFonts.serifDisplay;
    final ink = t.ink;
    final dark = brightness == Brightness.dark;
    final lh = dark ? 0.02 : 0.0;
    TextStyle serif(double size, double h) => _style(
      text,
      size,
      h,
      FontWeight.w400,
      0,
      ink,
    ).copyWith(height: h / size + lh);
    return StufeText(
      hero: _style(display, 56, 60, FontWeight.w500, -0.5, ink, even: true),
      headword: _style(display, 44, 50, FontWeight.w500, -0.4, ink, even: true),
      word: _style(display, 28, 34, FontWeight.w500, 0, ink, even: true),
      lemma: _style(text, 20, 26, FontWeight.w400, 0, ink),
      body: serif(18, 26),
      small: serif(15, 21),
      ipa: _style(StufeFonts.sans, 15, 20, FontWeight.w400, 0, t.inkMuted),
    );
  }

  /// The prompt word in a session, the intro card hero (56 / 60).
  final TextStyle hero;

  /// The word-detail headword, the guide's lead word (44 / 50).
  final TextStyle headword;

  /// The correct answer in feedback, big list heads (28 / 34).
  final TextStyle word;

  /// Library and Topic rows, option buttons (20 / 26).
  final TextStyle lemma;

  /// Example sentences (18 / 26).
  final TextStyle body;

  /// Related forms (15 / 21).
  final TextStyle small;

  /// Pronunciation, set inside square brackets (15 / 20, muted).
  final TextStyle ipa;

  @override
  StufeText copyWith({
    TextStyle? hero,
    TextStyle? headword,
    TextStyle? word,
    TextStyle? lemma,
    TextStyle? body,
    TextStyle? small,
    TextStyle? ipa,
  }) => StufeText(
    hero: hero ?? this.hero,
    headword: headword ?? this.headword,
    word: word ?? this.word,
    lemma: lemma ?? this.lemma,
    body: body ?? this.body,
    small: small ?? this.small,
    ipa: ipa ?? this.ipa,
  );

  @override
  StufeText lerp(ThemeExtension<StufeText>? other, double t) {
    if (other is! StufeText) return this;
    return StufeText(
      hero: TextStyle.lerp(hero, other.hero, t)!,
      headword: TextStyle.lerp(headword, other.headword, t)!,
      word: TextStyle.lerp(word, other.word, t)!,
      lemma: TextStyle.lerp(lemma, other.lemma, t)!,
      body: TextStyle.lerp(body, other.body, t)!,
      small: TextStyle.lerp(small, other.small, t)!,
      ipa: TextStyle.lerp(ipa, other.ipa, t)!,
    );
  }

  static final fallback = StufeText.build(StufeTokens.light, Brightness.light);
}

extension StufeTextX on BuildContext {
  StufeText get stufeText =>
      Theme.of(this).extension<StufeText>() ?? StufeText.fallback;
}
