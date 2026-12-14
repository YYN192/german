// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/widgets/markup_text.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';

/// The article badge used wherever a noun appears (§10): colour **and**
/// shape **and** text, so colour is never the only cue. der = rounded
/// square, die = circle, das = triangle-ish chip, plural = neutral pill.
class GenderBadge extends StatelessWidget {
  const GenderBadge({
    required this.gender,
    this.plural = false,
    this.size = GenderBadgeSize.medium,
    super.key,
  });

  final Gender? gender;

  /// Plural-only noun (or a plural form): "die (pl.)".
  final bool plural;
  final GenderBadgeSize size;

  /// "masculine, der": the gender in English, the article in a German
  /// voice, so TalkBack says what the colour and shape show (#10).
  static AttributedString semanticLabel(Gender? gender, {bool plural = false}) {
    final (String name, String article) = plural || gender == null
        ? ('plural', 'die')
        : switch (gender) {
            Gender.masculine => ('masculine', 'der'),
            Gender.feminine => ('feminine', 'die'),
            Gender.neuter => ('neuter', 'das'),
          };
    return mixedLabel(['$name, ', De(article)]);
  }

  /// Width of a list column that holds a der, die or das badge of [size]
  /// at full size at the current text scale, so the words next to it line
  /// up. Padding, the das point and the border are fixed; only the text
  /// scales (non-linearly on Android 14+). "die (pl.)" is wider: put the
  /// badge in a `FittedBox` so it scales down instead of wrapping.
  static double slotWidth(
    BuildContext context, {
    GenderBadgeSize size = GenderBadgeSize.medium,
  }) {
    final font = _fontSize(size);
    final text = MediaQuery.textScalerOf(context).scale(font);
    // "das" is the widest article: about 1.8 em in semibold Stufe Sans.
    return _padding(size).horizontal +
        font * _pointWidth +
        2 * _borderWidth +
        text * 1.9;
  }

  static const _borderWidth = 1.5;

  /// Extra left padding of the das badge for its point, in em.
  static const _pointWidth = 0.7;

  static double _fontSize(GenderBadgeSize size) => switch (size) {
    GenderBadgeSize.small => 12.0,
    GenderBadgeSize.medium => 15.0,
    GenderBadgeSize.large => 20.0,
  };

  static EdgeInsets _padding(GenderBadgeSize size) => switch (size) {
    GenderBadgeSize.small => const EdgeInsets.symmetric(
      horizontal: 6,
      vertical: 2,
    ),
    GenderBadgeSize.medium => const EdgeInsets.symmetric(
      horizontal: 9,
      vertical: 4,
    ),
    GenderBadgeSize.large => const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 6,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final isPlural = plural || gender == null;
    final (Color fg, Color bg) = switch (isPlural ? null : gender) {
      _ when !t.genderColorsEnabled => (t.ink, t.paperRaised),
      Gender.masculine => (t.der, t.derContainer),
      Gender.feminine => (t.die, t.dieContainer),
      Gender.neuter => (t.das, t.dasContainer),
      null => (t.plural, t.pluralContainer),
    };
    final label = isPlural ? 'die (pl.)' : gender!.article;
    final fontSize = _fontSize(size);
    final pad = _padding(size);
    final ShapeBorder shape = switch (isPlural ? null : gender) {
      Gender.masculine => RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
        side: BorderSide(color: fg, width: _borderWidth),
      ),
      Gender.feminine => StadiumBorder(
        side: BorderSide(color: fg, width: _borderWidth),
      ),
      Gender.neuter => _TriangleChipBorder(color: fg),
      null => StadiumBorder(
        side: BorderSide(color: fg, width: _borderWidth, strokeAlign: -1),
      ),
    };
    final extraLeft = !isPlural && gender == Gender.neuter
        ? fontSize * _pointWidth
        : 0.0;
    return Semantics(
      attributedLabel: semanticLabel(gender, plural: plural),
      excludeSemantics: true,
      child: Container(
        padding: pad.copyWith(left: pad.left + extraLeft),
        decoration: ShapeDecoration(color: bg, shape: shape),
        // A badge is one token: it never breaks across lines.
        child: Text(
          label,
          locale: const Locale('de'),
          maxLines: 1,
          softWrap: false,
          // Explicit, so a ListTile's eyebrow style (small caps) is not inherited.
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: fg,
            fontSize: fontSize,
            height: 1.1,
            letterSpacing: 0,
            fontFeatures: const [],
          ),
        ),
      ),
    );
  }
}

enum GenderBadgeSize { small, medium, large }

/// A chip whose left side is a point: the "triangle-ish" das badge.
class _TriangleChipBorder extends ShapeBorder {
  const _TriangleChipBorder({required this.color});

  final Color color;

  /// Reserves the stroke like the der/die borders do, so all badges have
  /// the same height.
  @override
  EdgeInsetsGeometry get dimensions =>
      const EdgeInsets.all(GenderBadge._borderWidth);

  Path _path(Rect r) {
    final point = r.height * 0.55;
    return Path()
      ..moveTo(r.left, r.center.dy)
      ..lineTo(r.left + point, r.top)
      ..lineTo(r.right - 3, r.top)
      ..quadraticBezierTo(r.right, r.top, r.right, r.top + 3)
      ..lineTo(r.right, r.bottom - 3)
      ..quadraticBezierTo(r.right, r.bottom, r.right - 3, r.bottom)
      ..lineTo(r.left + point, r.bottom)
      ..close();
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    canvas.drawPath(
      _path(rect.deflate(GenderBadge._borderWidth / 2)),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = GenderBadge._borderWidth,
    );
  }

  @override
  ShapeBorder scale(double t) => this;
}

/// A noun with its badge: `[das] Kind`.
class NounLabel extends StatelessWidget {
  const NounLabel({
    required this.lemma,
    required this.gender,
    this.plural = false,
    this.style,
    this.role,
    this.badgeSize = GenderBadgeSize.medium,
    super.key,
  });

  final String lemma;
  final Gender? gender;
  final bool plural;
  final TextStyle? style;

  /// A German role; `hero` and `headword` stop growing at 1.3x text scale.
  final GermanRole? role;
  final GenderBadgeSize badgeSize;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        GenderBadge(gender: gender, plural: plural, size: badgeSize),
        GermanText(lemma, style: style, role: role),
      ],
    );
  }
}
