import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:stufe/core/theme/stufe_tokens.dart';

/// Bars per day with a few date labels. TalkBack reads [semanticLabel]
/// instead of the bars.
class DayBarChart extends StatelessWidget {
  const DayBarChart({
    required this.days,
    required this.semanticLabel,
    this.labelEvery = 7,
    this.highlightFirst = false,
    super.key,
  });

  final List<({DateTime day, int count})> days;
  final String semanticLabel;
  final int labelEvery;

  /// Tints the first bar (overdue + today in the forecast).
  final bool highlightFirst;

  /// The gap `SideTitleWidget` leaves between a label and the bars.
  static const _titleGap = 8.0;

  static Size _labelSize(BuildContext context, String text) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: Theme.of(context).textTheme.labelMedium,
      ),
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: Directionality.of(context),
    )..layout();
    final size = painter.size;
    painter.dispose();
    return size;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    final max = days.fold(0, (m, d) => d.count > m ? d.count : m);
    final fmt = DateFormat.Md();
    // Title space follows the labels at the user's text size; a fixed
    // size clipped the dates (by 2 px at 1x, by half at 2x).
    final dateLabel = _labelSize(context, fmt.format(days.last.day));
    final valueLabel = _labelSize(context, '$max');
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: SizedBox(
        height: 150,
        child: BarChart(
          BarChartData(
            maxY: max == 0 ? 1 : max * 1.15,
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            // Tap a bar to read its day and count (Designing Interfaces,
            // Datatips); the axis alone only gives a rough value.
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                // Today's bar is the last one; keep its tip on screen.
                fitInsideHorizontally: true,
                fitInsideVertically: true,
                getTooltipColor: (_) => t.ink,
                getTooltipItem: (group, _, rod, _) => BarTooltipItem(
                  '${fmt.format(days[group.x].day)} · ${rod.toY.toInt()}',
                  tt.labelMedium!.copyWith(color: t.paper),
                ),
              ),
            ),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: math.max(32, valueLabel.width + _titleGap),
                  interval: max <= 4 ? 1 : (max / 4).ceilToDouble(),
                  // The axis top is max × 1.15 (headroom), not a step:
                  // labelled, 3.45 would print as a second "3".
                  maxIncluded: false,
                  getTitlesWidget: (v, meta) => SideTitleWidget(
                    meta: meta,
                    child: Text(
                      '${v.toInt()}',
                      style: tt.labelMedium?.copyWith(color: t.inkMuted),
                    ),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: dateLabel.height + _titleGap,
                  getTitlesWidget: (v, meta) {
                    final i = v.toInt();
                    final show =
                        i == days.length - 1 ||
                        (days.length - 1 - i) % labelEvery == 0;
                    return SideTitleWidget(
                      meta: meta,
                      child: Text(
                        show ? fmt.format(days[i].day) : '',
                        style: tt.labelMedium?.copyWith(color: t.inkMuted),
                      ),
                    );
                  },
                ),
              ),
            ),
            barGroups: [
              for (final (i, d) in days.indexed)
                BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: d.count.toDouble(),
                      width: days.length > 20 ? 5 : 12,
                      color: highlightFirst && i == 0 ? t.almost : t.ink,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
