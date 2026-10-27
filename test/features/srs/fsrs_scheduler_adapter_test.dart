import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/features/srs/data/fsrs_scheduler_adapter.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/services/spaced_repetition_scheduler.dart';

void main() {
  final t0 = DateTime.utc(2026, 10, 1, 9);
  final t1 = t0.add(const Duration(minutes: 10));
  late FsrsSchedulerAdapter scheduler;

  setUp(() {
    scheduler = FsrsSchedulerAdapter(enableFuzzing: false);
  });

  StudyCard fresh() => scheduler.newCard('x', const MeaningFacet(), t0);

  /// A card rated Easy once: in Review straight away.
  StudyCard inReview() => scheduler.review(fresh(), Rating.easy, t0).card;

  group('newCard', () {
    test('Given an item and facet, then the id joins them', () {
      final card = scheduler.newCard('noun-kind', const GenderFacet(), t0);
      expect(card.id, 'noun-kind|gender');
    });

    test('Given a new card, then it is learning at step 0, due now', () {
      final card = fresh();
      expect((card.state, card.step, card.due), (CardState.learning, 0, t0));
    });

    test('Given a new card, then it counts as new', () {
      expect(fresh().isNew, isTrue);
    });

    test('Given a local time, then the due date is UTC', () {
      final card = scheduler.newCard('x', const MeaningFacet(), t0.toLocal());
      expect(card.due.isUtc, isTrue);
    });
  });

  group('review', () {
    test('Given a new card rated good, then it stays learning, due in 10 '
        'minutes', () {
      final card = scheduler.review(fresh(), Rating.good, t0).card;
      expect(
        (card.state, card.due.difference(t0)),
        (CardState.learning, const Duration(minutes: 10)),
      );
    });

    test('Given a learning card rated good again 10 minutes later, then it '
        'graduates to Review due at least a day away', () {
      final once = scheduler.review(fresh(), Rating.good, t0).card;

      final card = scheduler.review(once, Rating.good, t1).card;

      expect(card.state, CardState.review);
      expect(card.due.difference(t1).inDays, greaterThanOrEqualTo(1));
    });

    test('Given two good reviews, then reps is 2 and lapses 0', () {
      final once = scheduler.review(fresh(), Rating.good, t0).card;

      final card = scheduler.review(once, Rating.good, t1).card;

      expect((card.reps, card.lapses), (2, 0));
    });

    test('Given a Review card rated again, then it lapses into '
        'relearning', () {
      final card = inReview();

      final r = scheduler.review(card, Rating.again, card.due);

      expect((r.card.state, r.card.lapses), (CardState.relearning, 1));
    });

    test('Given a Review card rated again, then the record keeps the state '
        'before and the rating', () {
      final card = inReview();

      final r = scheduler.review(card, Rating.again, card.due);

      expect(
        (r.record.stateBefore, r.record.rating),
        (CardState.review, Rating.again),
      );
    });

    test('Given a learning card rated again, then it is not a lapse', () {
      final r = scheduler.review(fresh(), Rating.again, t0);
      expect(r.card.lapses, 0);
    });

    test('Given a learning card rated again, then it is due in a minute', () {
      final r = scheduler.review(fresh(), Rating.again, t0);
      expect(r.card.due.difference(t0), const Duration(minutes: 1));
    });

    test('Given a local review time, then due and last review are UTC', () {
      final r = scheduler.review(fresh(), Rating.good, t0.toLocal());
      expect((r.card.due.isUtc, r.card.lastReview!.isUtc), (true, true));
    });

    test('Given each rating, then a higher rating is due later', () {
      final dues = [
        for (final rating in Rating.values)
          scheduler.review(fresh(), rating, t0).card.due,
      ];
      for (var i = 1; i < dues.length; i++) {
        expect(dues[i].isAfter(dues[i - 1]), isTrue, reason: 'rating $i');
      }
    });
  });

  group('previewIntervals', () {
    test('Given a new card, then again is 1 minute and good 10 minutes', () {
      final p = scheduler.previewIntervals(fresh(), t0);
      expect(
        (p[Rating.again], p[Rating.good]),
        (const Duration(minutes: 1), const Duration(minutes: 10)),
      );
    });

    test('Given a new card, then hard is shorter than good', () {
      final p = scheduler.previewIntervals(fresh(), t0);
      expect(p[Rating.hard]! < p[Rating.good]!, isTrue);
    });

    test('Given a new card, then easy is more than a day', () {
      final p = scheduler.previewIntervals(fresh(), t0);
      expect(p[Rating.easy]! > const Duration(days: 1), isTrue);
    });

    test('Given a preview, then the card itself is unchanged', () {
      final card = fresh();

      scheduler.previewIntervals(card, t0);

      expect(card, fresh());
    });
  });

  group('formatInterval', () {
    for (final (duration, text) in [
      (const Duration(seconds: 20), '1m'),
      (const Duration(minutes: 10), '10m'),
      (const Duration(hours: 5), '5h'),
      (const Duration(days: 1), '1d'),
      (const Duration(days: 3), '3d'),
      (const Duration(days: 14), '2w'),
      (const Duration(days: 90), '3mo'),
    ]) {
      test('Given $duration, then "$text"', () {
        expect(formatInterval(duration), text);
      });
    }
  });

  group('retrievability', () {
    test('Given a reviewed card, then retrievability falls over time', () {
      final card = inReview();
      final soon = scheduler.retrievability(
        card,
        t0.add(const Duration(days: 1)),
      );
      final late = scheduler.retrievability(
        card,
        t0.add(const Duration(days: 60)),
      );
      expect(soon, greaterThan(late));
    });

    test('Given a reviewed card, then retrievability is at most 1', () {
      final r = scheduler.retrievability(
        inReview(),
        t0.add(const Duration(days: 1)),
      );
      expect(r, lessThanOrEqualTo(1));
    });
  });
}
