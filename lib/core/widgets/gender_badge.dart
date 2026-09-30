import 'package:flutter/material.dart';

import 'package:stufe/core/theme/stufe_tokens.dart';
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

  static String semanticLabel(Gender? gender, {bool plural = false}) {
    if (plural || gender == null) {
      return 'plural, die';
    }
    return switch (gender) {
      Gender.masculine => 'masculine, der',
      Gender.feminine => 'feminine, die',
      Gender.neuter => 'neuter, das',
    };
  }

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
    final fontSize = switch (size) {
      GenderBadgeSize.small => 12.0,
      GenderBadgeSize.medium => 15.0,
      GenderBadgeSize.large => 20.0,
    };
    final pad = switch (size) {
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
    final ShapeBorder shape = switch (isPlural ? null : gender) {
      Gender.masculine => RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
        side: BorderSide(color: fg, width: 1.5),
      ),
      Gender.feminine => StadiumBorder(side: BorderSide(color: fg, width: 1.5)),
      Gender.neuter => _TriangleChipBorder(color: fg),
      null => StadiumBorder(
        side: BorderSide(color: fg, width: 1.5, strokeAlign: -1),
      ),
    };
    final extraLeft = !isPlural && gender == Gender.neuter
        ? fontSize * 0.7
        : 0.0;
    return Semantics(
      label: semanticLabel(gender, plural: plural),
      excludeSemantics: true,
      child: Container(
        padding: pad.copyWith(left: pad.left + extraLeft),
        decoration: ShapeDecoration(color: bg, shape: shape),
        child: Text(
          label,
          locale: const Locale('de'),
          style: TextStyle(
            color: fg,
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            height: 1.1,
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

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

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
      _path(rect.deflate(0.75)),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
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
    this.badgeSize = GenderBadgeSize.medium,
    super.key,
  });

  final String lemma;
  final Gender? gender;
  final bool plural;
  final TextStyle? style;
  final GenderBadgeSize badgeSize;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        GenderBadge(gender: gender, plural: plural, size: badgeSize),
        Text(lemma, locale: const Locale('de'), style: style),
      ],
    );
  }
}
