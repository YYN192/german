// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';

/// Every colour, spacing, radius and duration the app uses. No hex
/// literals exist outside `core/theme/`.
@immutable
class StufeTokens extends ThemeExtension<StufeTokens> {
  const StufeTokens({
    required this.der,
    required this.derContainer,
    required this.die,
    required this.dieContainer,
    required this.das,
    required this.dasContainer,
    required this.plural,
    required this.pluralContainer,
    required this.ending,
    required this.endingTint,
    required this.vowelChange,
    required this.vowelChangeTint,
    required this.correct,
    required this.correctContainer,
    required this.almost,
    required this.almostContainer,
    required this.wrong,
    required this.wrongContainer,
    required this.paper,
    required this.paperRaised,
    required this.ink,
    required this.inkMuted,
    required this.rule,
    required this.paperShade,
    required this.accent,
    required this.accentContainer,
    required this.genderColorsEnabled,
  });

  final Color der;
  final Color derContainer;
  final Color die;
  final Color dieContainer;
  final Color das;
  final Color dasContainer;
  final Color plural;
  final Color pluralContainer;
  final Color ending;
  final Color endingTint;
  final Color vowelChange;
  final Color vowelChangeTint;
  final Color correct;
  final Color correctContainer;
  final Color almost;
  final Color almostContainer;
  final Color wrong;
  final Color wrongContainer;

  /// Page background ("paper").
  final Color paper;

  /// Cards sitting on the paper.
  final Color paperRaised;
  final Color ink;
  final Color inkMuted;

  /// Hairlines, like the ruled lines of a notebook.
  final Color rule;

  /// Cards and panels: a few percent darker than the paper, so they stand
  /// apart without a border.
  final Color paperShade;

  /// The one accent (saffron): the streak, XP, the selected tab. About 10%
  /// of the screen; ink and paper do the rest.
  final Color accent;
  final Color accentContainer;

  /// When false, gender badges render in neutral ink (the badge shapes and
  /// article text always remain).
  final bool genderColorsEnabled;

  // Spacing scale.
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Between sections (lessons on Learn): more space around a group than
  /// inside it (Refactoring UI, docs/research RUI-22).
  static const double xxxl = 48;

  // Radii.
  static const double radiusSm = 6;
  static const double radiusMd = 12;
  static const double radiusLg = 24;
  static const double radiusXl = 32;

  /// The primary action's height.
  static const double buttonHeight = 56;

  // Motion (150–250 ms ease-out; see §10).
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 250);
  static const Curve easeOut = Curves.easeOutCubic;

  /// Minimum tap target.
  static const double tapTarget = 48;

  /// Max width of session content on wide screens.
  static const double sessionMaxWidth = 560;

  /// Max width of text-heavy pages on tablets: about 10–12 words a line
  /// (Designing Interfaces, ch. 9), not the full screen width.
  static const double readingMaxWidth = 640;

  /// Width above which Library/Progress use two panes.
  static const double twoPaneBreakpoint = 840;

  static const light = StufeTokens(
    der: Color(0xFF1F5AA6),
    derContainer: Color(0xFFDCE7F6),
    die: Color(0xFFB3261E),
    dieContainer: Color(0xFFF8DEDA),
    das: Color(0xFF2B7432),
    dasContainer: Color(0xFFDCEEDB),
    plural: Color(0xFF5D574E),
    pluralContainer: Color(0xFFEAE4D9),
    ending: Color(0xFF6A4696),
    endingTint: Color(0xFFEDE3F7),
    vowelChange: Color(0xFF935C00),
    vowelChangeTint: Color(0xFFF8E7C6),
    correct: Color(0xFF12695E),
    correctContainer: Color(0xFFD5EEE9),
    almost: Color(0xFF8A5800),
    almostContainer: Color(0xFFF6E6C8),
    wrong: Color(0xFF9A2A55),
    wrongContainer: Color(0xFFF6DCE6),
    paper: Color(0xFFFAF6EE),
    paperRaised: Color(0xFFFFFDF8),
    ink: Color(0xFF1E1C19),
    inkMuted: Color(0xFF5F5A52),
    rule: Color(0xFFE2DBCD),
    paperShade: Color(0xFFF2ECE0),
    accent: Color(0xFFA85600),
    accentContainer: Color(0xFFFBE3C2),
    genderColorsEnabled: true,
  );

  static const dark = StufeTokens(
    der: Color(0xFF93BCF2),
    derContainer: Color(0xFF1D3350),
    die: Color(0xFFF4A79D),
    dieContainer: Color(0xFF4C231F),
    das: Color(0xFF95D59C),
    dasContainer: Color(0xFF1E3D22),
    plural: Color(0xFFCCC4B7),
    pluralContainer: Color(0xFF3A3630),
    ending: Color(0xFFCDB2F2),
    endingTint: Color(0xFF362A48),
    vowelChange: Color(0xFFF2C46B),
    vowelChangeTint: Color(0xFF3F3119),
    correct: Color(0xFF7FD6C6),
    correctContainer: Color(0xFF173B36),
    almost: Color(0xFFF0C470),
    almostContainer: Color(0xFF3E3119),
    wrong: Color(0xFFF2A3C0),
    wrongContainer: Color(0xFF47202F),
    paper: Color(0xFF181715),
    paperRaised: Color(0xFF22201D),
    ink: Color(0xFFEDE8DF),
    inkMuted: Color(0xFFB3AC9F),
    rule: Color(0xFF3A3631),
    paperShade: Color(0xFF23211E),
    accent: Color(0xFFFFB960),
    accentContainer: Color(0xFF412B10),
    genderColorsEnabled: true,
  );

  /// Seed for the Material roles the tokens don't set (containers, chips):
  /// the saffron accent, so nothing derived turns plum.
  static const Color seed = Color(0xFFA85600);

  @override
  StufeTokens copyWith({bool? genderColorsEnabled}) {
    return StufeTokens(
      der: der,
      derContainer: derContainer,
      die: die,
      dieContainer: dieContainer,
      das: das,
      dasContainer: dasContainer,
      plural: plural,
      pluralContainer: pluralContainer,
      ending: ending,
      endingTint: endingTint,
      vowelChange: vowelChange,
      vowelChangeTint: vowelChangeTint,
      correct: correct,
      correctContainer: correctContainer,
      almost: almost,
      almostContainer: almostContainer,
      wrong: wrong,
      wrongContainer: wrongContainer,
      paper: paper,
      paperRaised: paperRaised,
      ink: ink,
      inkMuted: inkMuted,
      rule: rule,
      paperShade: paperShade,
      accent: accent,
      accentContainer: accentContainer,
      genderColorsEnabled: genderColorsEnabled ?? this.genderColorsEnabled,
    );
  }

  @override
  StufeTokens lerp(covariant StufeTokens? other, double t) {
    if (other == null) {
      return this;
    }
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return StufeTokens(
      der: l(der, other.der),
      derContainer: l(derContainer, other.derContainer),
      die: l(die, other.die),
      dieContainer: l(dieContainer, other.dieContainer),
      das: l(das, other.das),
      dasContainer: l(dasContainer, other.dasContainer),
      plural: l(plural, other.plural),
      pluralContainer: l(pluralContainer, other.pluralContainer),
      ending: l(ending, other.ending),
      endingTint: l(endingTint, other.endingTint),
      vowelChange: l(vowelChange, other.vowelChange),
      vowelChangeTint: l(vowelChangeTint, other.vowelChangeTint),
      correct: l(correct, other.correct),
      correctContainer: l(correctContainer, other.correctContainer),
      almost: l(almost, other.almost),
      almostContainer: l(almostContainer, other.almostContainer),
      wrong: l(wrong, other.wrong),
      wrongContainer: l(wrongContainer, other.wrongContainer),
      paper: l(paper, other.paper),
      paperRaised: l(paperRaised, other.paperRaised),
      ink: l(ink, other.ink),
      inkMuted: l(inkMuted, other.inkMuted),
      rule: l(rule, other.rule),
      paperShade: l(paperShade, other.paperShade),
      accent: l(accent, other.accent),
      accentContainer: l(accentContainer, other.accentContainer),
      genderColorsEnabled: t < 0.5
          ? genderColorsEnabled
          : other.genderColorsEnabled,
    );
  }
}

extension StufeTokensX on BuildContext {
  StufeTokens get tokens =>
      Theme.of(this).extension<StufeTokens>() ?? StufeTokens.light;
}
