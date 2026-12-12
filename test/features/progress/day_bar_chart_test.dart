import 'dart:io';

import 'package:fl_chart/fl_chart.dart';
// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/theme/app_theme.dart';
import 'package:stufe/features/progress/presentation/widgets/day_bar_chart.dart';

Future<void> _pumpChart(
  WidgetTester tester,
  List<int> counts, {
  double textScale = 1,
}) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light(genderColors: true),
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: Scaffold(
        body: DayBarChart(
          days: [
            for (final (i, c) in counts.indexed)
              (day: DateTime(2026, 10, 1 + i), count: c),
          ],
          semanticLabel: 'chart',
        ),
      ),
    ),
  ),
);

/// The real text font: the test font's lines are exactly the font size
/// tall, so 2x labels would fit by coincidence.
Future<void> _loadSans() async {
  final loader = FontLoader('StufeSans');
  for (final style in ['Regular', 'Italic', 'SemiBold']) {
    final bytes = File('assets/fonts/StufeSans-$style.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

void main() {
  setUpAll(_loadSans);

  testWidgets('Given a peak of 3, then the y-axis labels 0, 1, 2 and 3 once '
      'each (the axis top, 3.45, gets no second "3")', (tester) async {
    await _pumpChart(tester, [3, 0, 1, 0, 2, 0, 0]);
    for (final label in ['0', '1', '2', '3']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
  });

  testWidgets('Given a peak of 10, then no label above the interval steps '
      'appears (the axis top, 11.5, is not labelled "11")', (tester) async {
    await _pumpChart(tester, [10, 4, 0, 0, 0, 0, 0]);
    for (final label in ['0', '3', '6', '9']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.text('11'), findsNothing);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('Given ${scale}x text, then the date labels are not clipped: '
        'the space reserved for them grows with the text', (tester) async {
      await _pumpChart(tester, [3, 0, 1, 0, 2, 0, 0], textScale: scale);
      final label = tester.renderObject<RenderParagraph>(find.text('10/7'));
      final needed = label.getMaxIntrinsicHeight(double.infinity);
      expect(label.size.height, greaterThanOrEqualTo(needed - 0.5));
    });
  }

  testWidgets('Given a bar, when it is touched, then its tooltip names the '
      'day and the count (datatip)', (tester) async {
    await _pumpChart(tester, [3, 0, 1]);
    final data = tester.widget<BarChart>(find.byType(BarChart)).data;
    expect(data.barTouchData.enabled, isTrue);
    final group = data.barGroups.first;
    final item = data.barTouchData.touchTooltipData.getTooltipItem(
      group,
      0,
      group.barRods.first,
      0,
    );
    expect(item!.text, '10/1 · 3');
  });
}
