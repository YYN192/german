import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/theme/app_theme.dart';
import 'package:stufe/features/progress/presentation/widgets/day_bar_chart.dart';

Future<void> _pumpChart(WidgetTester tester, List<int> counts) =>
    tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(genderColors: true),
        home: Scaffold(
          body: DayBarChart(
            days: [
              for (final (i, c) in counts.indexed)
                (day: DateTime(2026, 10, 1 + i), count: c),
            ],
            semanticLabel: 'chart',
          ),
        ),
      ),
    );

void main() {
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
}
