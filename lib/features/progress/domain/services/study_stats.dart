/// Pure statistics over attempts and cards (§3.5). Response time is only
/// ever used for estimates and "slowest items", never to penalise (§4.9).
library;

import 'package:stufe/core/time/clock.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

/// Default seconds per item before there is any history (§3.1).
const defaultSecondsPerItem = 8;

/// Attempts per local day for the last [days] days, oldest first, from
/// counts keyed by local midnight (days without attempts are 0).
List<({DateTime day, int count})> dailyCounts(
  Map<DateTime, int> counts, {
  required DateTime nowUtc,
  required int days,
}) {
  final today = localDay(nowUtc);
  return [
    for (var i = days - 1; i >= 0; i--)
      () {
        final d = DateTime(today.year, today.month, today.day - i);
        return (day: d, count: counts[d] ?? 0);
      }(),
  ];
}

/// True retention (§3.5) with its rate, from the counts
/// `StudyRepository.retentionSince` returns.
({int total, int correct, double rate}) trueRetention(
  ({int total, int correct}) counts,
) {
  final (:total, :correct) = counts;
  return (
    total: total,
    correct: correct,
    rate: total == 0 ? 0 : correct / total,
  );
}

/// Cards falling due on each of the next [days] local days (day 0 includes
/// everything already overdue).
List<({DateTime day, int count})> dueForecast(
  Iterable<StudyCard> cards, {
  required DateTime nowUtc,
  required int days,
}) {
  final today = localDay(nowUtc);
  final counts = List<int>.filled(days, 0);
  for (final c in cards) {
    if (c.suspended) {
      continue;
    }
    final d = localDay(c.due);
    final offset = d.difference(today).inDays;
    if (offset < days) {
      counts[offset < 0 ? 0 : offset]++;
    }
  }
  return [
    for (var i = 0; i < days; i++)
      (day: DateTime(today.year, today.month, today.day + i), count: counts[i]),
  ];
}

/// Share of a topic's facets that are mastered (Review, stability ≥ 7 d).
/// The denominator counts every facet the topic's items can have.
double topicMastery(
  Curriculum c,
  String topicId,
  Map<String, List<StudyCard>> cardsByItem,
  int Function(String itemId) facetCount,
) {
  var total = 0;
  var mastered = 0;
  for (final item in c.itemsInTopic(topicId)) {
    if (item.isTransferOnly) {
      continue;
    }
    final n = facetCount(item.id);
    total += n;
    mastered += (cardsByItem[item.id] ?? const [])
        .where((card) => card.isMastered)
        .length;
  }
  return total == 0 ? 0 : (mastered / total).clamp(0, 1).toDouble();
}

/// Median response time per item, slowest first.
List<ItemPace> slowestItems(
  Iterable<ItemPace> pace, {
  int limit = 10,
  int minAttempts = 2,
}) {
  final rows = [
    for (final p in pace)
      if (p.attempts >= minAttempts) p,
  ]..sort((a, b) => b.medianMs.compareTo(a.medianMs));
  return rows.take(limit).toList();
}
