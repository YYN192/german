import 'dart:io';

// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/theme/app_theme.dart';
import 'package:stufe/core/widgets/gender_badge.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';

/// Layout with the real text font: the default test font gives every
/// glyph a 1 em square, so widths would be meaningless.
Future<void> _loadSans() async {
  final loader = FontLoader('StufeSans');
  for (final style in ['Regular', 'Italic', 'SemiBold']) {
    final bytes = File('assets/fonts/StufeSans-$style.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

/// Pumps [badge] at [scale] and returns its own size and the list slot
/// width at that scale.
Future<(Size, double)> _measure(
  WidgetTester tester,
  GenderBadge badge,
  double scale,
) async {
  late double slot;
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(genderColors: true),
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Scaffold(
          body: Center(
            child: Builder(
              builder: (context) {
                slot = GenderBadge.slotWidth(context);
                return SizedBox(
                  width: slot,
                  child: FittedBox(fit: BoxFit.scaleDown, child: badge),
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
  return (tester.getSize(find.byWidget(badge)), slot);
}

void main() {
  setUpAll(_loadSans);

  for (final scale in [1.0, 1.3, 1.6, 2.0]) {
    testWidgets('Given ${scale}x text, then der, die and das fit the list '
        'slot at full size, on one line and at the same height', (
      tester,
    ) async {
      final heights = <double>{};
      for (final g in Gender.values) {
        final (size, slot) = await _measure(
          tester,
          GenderBadge(gender: g),
          scale,
        );
        expect(size.width, lessThanOrEqualTo(slot), reason: g.article);
        heights.add(size.height);
      }
      // One height for all three: nothing wrapped onto a second line, and
      // the das triangle is not shorter than the square and the circle.
      expect(heights, hasLength(1));
    });
  }

  testWidgets('Given 2x text, then "die (pl.)" stays on one line in the '
      'list slot (scaled down, not wrapped)', (tester) async {
    final (der, _) = await _measure(
      tester,
      const GenderBadge(gender: Gender.masculine),
      2,
    );
    final (plural, slot) = await _measure(
      tester,
      const GenderBadge(gender: null, plural: true),
      2,
    );
    expect(plural.height, der.height);
    expect(plural.width, greaterThan(slot));
    expect(tester.takeException(), isNull);
  });
}
