import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/features/progress/domain/services/study_stats.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

final _now = DateTime.utc(2026, 10, 1, 8);

StudyCard _card(String item, DateTime due) => StudyCard(
  itemId: item,
  facet: const MeaningFacet(),
  state: CardState.learning,
  due: due,
  createdAt: _now,
);

void main() {
  group('trueRetention', () {
    test('Given 2 correct of 3, then the rate is two thirds', () {
      final r = trueRetention((total: 3, correct: 2));
      expect(r.rate, closeTo(2 / 3, 1e-9));
    });

    test('Given no review answers, then the rate is 0, not NaN', () {
      expect(trueRetention((total: 0, correct: 0)).rate, 0);
    });
  });

  group('dueForecast', () {
    List<int> counts(List<StudyCard> cards) => [
      for (final d in dueForecast(cards, nowUtc: _now, days: 14)) d.count,
    ];

    test('Given 14 days, then there is one entry per day', () {
      expect(dueForecast(const [], nowUtc: _now, days: 14), hasLength(14));
    });

    test('Given an overdue card, then it is counted on day 0', () {
      final c = _card('a', _now.subtract(const Duration(days: 3)));
      expect(counts([c])[0], 1);
    });

    test('Given a card due in two days, then it is counted on day 2', () {
      final c = _card('b', _now.add(const Duration(days: 2)));
      expect(counts([c])[2], 1);
    });

    test('Given a card due after the window, then it is not counted', () {
      final c = _card('c', _now.add(const Duration(days: 40)));
      expect(counts([c]).fold(0, (a, n) => a + n), 0);
    });

    test('Given a suspended card, then it is not counted', () {
      final c = _card('d', _now).copyWith(suspended: true);
      expect(counts([c]).fold(0, (a, n) => a + n), 0);
    });
  });

  group('dailyCounts', () {
    final today = localDay(_now);
    final twoDaysAgo = DateTime(today.year, today.month, today.day - 2);
    final days = dailyCounts({today: 2, twoDaysAgo: 1}, nowUtc: _now, days: 30);

    test('Given 30 days, then there is one entry per day', () {
      expect(days, hasLength(30));
    });

    test('Given answers today, then the last entry is today', () {
      expect((days.last.day, days.last.count), (today, 2));
    });

    test('Given answers two days ago, then they are third from the end', () {
      expect(days[days.length - 3].count, 1);
    });

    test('Given a day without answers, then it counts 0', () {
      expect(days[days.length - 2].count, 0);
    });
  });

  group('slowestItems', () {
    final pace = [
      (itemId: 'a', medianMs: 3000, attempts: 2),
      (itemId: 'b', medianMs: 8000, attempts: 2),
      (itemId: 'c', medianMs: 20000, attempts: 1),
    ];

    test('Given two items, then the slowest comes first', () {
      expect(slowestItems(pace).map((x) => x.itemId), ['b', 'a']);
    });

    test('Given an item answered once, then it is left out', () {
      expect(slowestItems(pace).map((x) => x.itemId), isNot(contains('c')));
    });

    test('Given a limit, then no more items than the limit', () {
      expect(slowestItems(pace, limit: 1), hasLength(1));
    });
  });
}
