/// Pure statistics over attempts and cards (§3.5). Response time is only
/// ever used for estimates and "slowest items", never to penalise (§4.9).
library;

import 'package:stufe/core/time/clock.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

/// Default seconds per item before there is any history (§3.1).
const defaultSecondsPerItem = 8;

/// Median response time of first attempts, in milliseconds.
int medianResponseMs(Iterable<AttemptLog> logs) {
  final ms = [
    for (final l in logs)
      if (l.firstAttempt && l.responseMs > 0 && l.responseMs < 120000)
        l.responseMs,
  ]..sort();
  if (ms.isEmpty) {
    return defaultSecondsPerItem * 1000;
  }
  final mid = ms.length ~/ 2;
  return ms.length.isOdd ? ms[mid] : ((ms[mid - 1] + ms[mid]) / 2).round();
}

/// Attempts per local day for the last [days] days, oldest first.
List<({DateTime day, int count})> dailyCounts(
  Iterable<AttemptLog> logs, {
  required DateTime nowUtc,
  required int days,
}) {
  final today = localDay(nowUtc);
  final counts = <DateTime, int>{};
  for (final l in logs) {
    final d = localDay(l.reviewedAt);
    counts[d] = (counts[d] ?? 0) + 1;
  }
  return [
    for (var i = days - 1; i >= 0; i--)
      () {
        final d = DateTime(today.year, today.month, today.day - i);
        return (day: d, count: counts[d] ?? 0);
      }(),
  ];
}

/// True retention: the share of first attempts on cards that were in
/// Review that were answered correctly (§3.5).
({int total, int correct, double rate}) trueRetention(
  Iterable<AttemptLog> logs,
) {
  var total = 0;
  var correct = 0;
  for (final l in logs) {
    if (!l.firstAttempt ||
        l.rating == null ||
        l.stateBefore != CardState.review) {
      continue;
    }
    total++;
    if (l.rating != Rating.again) {
      correct++;
    }
  }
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
List<({String itemId, int medianMs, int attempts})> slowestItems(
  Iterable<AttemptLog> logs, {
  int limit = 10,
  int minAttempts = 2,
}) {
  final byItem = <String, List<int>>{};
  for (final l in logs) {
    if (l.firstAttempt && l.responseMs > 0 && l.responseMs < 120000) {
      (byItem[l.itemId] ??= []).add(l.responseMs);
    }
  }
  final rows = [
    for (final e in byItem.entries)
      if (e.value.length >= minAttempts)
        (
          itemId: e.key,
          medianMs: medianResponseMs([
            for (final ms in e.value)
              AttemptLog(
                itemId: e.key,
                exerciseType: '',
                verdict: Verdict.correct,
                responseMs: ms,
                reviewedAt: DateTime.utc(2000),
              ),
          ]),
          attempts: e.value.length,
        ),
  ]..sort((a, b) => b.medianMs.compareTo(a.medianMs));
  return rows.take(limit).toList();
}
