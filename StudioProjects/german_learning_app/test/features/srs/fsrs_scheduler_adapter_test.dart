import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/db/app_database.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/srs/data/fsrs_scheduler_adapter.dart';
import 'package:stufe/features/srs/data/study_repository_impl.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/services/spaced_repetition_scheduler.dart';

void main() {
  final t0 = DateTime.utc(2026, 10, 1, 9);
  late FsrsSchedulerAdapter scheduler;

  setUp(() {
    scheduler = FsrsSchedulerAdapter(enableFuzzing: false);
  });

  group('newCard', () {
    test(
      'Given an item and facet, then the card is learning, due now, step 0',
      () {
        final card = scheduler.newCard('noun-kind', const GenderFacet(), t0);
        expect(card.id, 'noun-kind|gender');
        expect(card.state, CardState.learning);
        expect(card.step, 0);
        expect(card.due, t0);
        expect(card.isNew, isTrue);
      },
    );
  });

  group('review', () {
    test('Given a new card, when rated good twice 10 min apart, '
        'then it graduates to Review with a due date days away', () {
      var card = scheduler.newCard('noun-kind', const MeaningFacet(), t0);
      card = scheduler.review(card, Rating.good, t0).card;
      expect(card.state, CardState.learning);
      expect(card.due.difference(t0), const Duration(minutes: 10));
      final t1 = t0.add(const Duration(minutes: 10));
      card = scheduler.review(card, Rating.good, t1).card;
      expect(card.state, CardState.review);
      expect(card.due.difference(t1).inDays, greaterThanOrEqualTo(1));
      expect(card.reps, 2);
      expect(card.lapses, 0);
    });

    test('Given a Review card, when rated again, then lapses increases '
        'and it enters relearning', () {
      var card = scheduler.newCard('noun-kind', const MeaningFacet(), t0);
      card = scheduler.review(card, Rating.easy, t0).card;
      expect(card.state, CardState.review);
      final later = card.due;
      final r = scheduler.review(card, Rating.again, later);
      expect(r.card.state, CardState.relearning);
      expect(r.card.lapses, 1);
      expect(r.record.stateBefore, CardState.review);
      expect(r.record.rating, Rating.again);
    });

    test('Given a learning card rated again, then it is not a lapse', () {
      final card = scheduler.newCard('noun-kind', const MeaningFacet(), t0);
      final r = scheduler.review(card, Rating.again, t0);
      expect(r.card.lapses, 0);
      expect(r.card.due.difference(t0), const Duration(minutes: 1));
    });

    test('Given a local time, then it is treated as UTC and stays UTC', () {
      final card = scheduler.newCard('x', const MeaningFacet(), t0.toLocal());
      expect(card.due.isUtc, isTrue);
      final r = scheduler.review(card, Rating.good, t0.toLocal());
      expect(r.card.due.isUtc, isTrue);
      expect(r.card.lastReview!.isUtc, isTrue);
    });

    test('Given each rating, then the domain rating maps to FSRS in order', () {
      final card = scheduler.newCard('x', const MeaningFacet(), t0);
      final dues = [
        for (final rating in Rating.values)
          scheduler.review(card, rating, t0).card.due,
      ];
      for (var i = 1; i < dues.length; i++) {
        expect(dues[i].isAfter(dues[i - 1]), isTrue, reason: 'rating $i');
      }
    });
  });

  group('previewIntervals', () {
    test('Given a new card, then again < hard < good < easy and the card '
        'itself is unchanged', () {
      final card = scheduler.newCard('x', const MeaningFacet(), t0);
      final p = scheduler.previewIntervals(card, t0);
      expect(p[Rating.again], const Duration(minutes: 1));
      expect(p[Rating.good], const Duration(minutes: 10));
      expect(p[Rating.hard]! < p[Rating.good]!, isTrue);
      expect(p[Rating.easy]! > const Duration(days: 1), isTrue);
      expect(card.state, CardState.learning);
      expect(card.reps, 0);
    });

    test('Given intervals, then they format as 10m · 1d · 3d · 2w · 3mo', () {
      expect(formatInterval(const Duration(minutes: 10)), '10m');
      expect(formatInterval(const Duration(seconds: 20)), '1m');
      expect(formatInterval(const Duration(hours: 5)), '5h');
      expect(formatInterval(const Duration(days: 1)), '1d');
      expect(formatInterval(const Duration(days: 3)), '3d');
      expect(formatInterval(const Duration(days: 14)), '2w');
      expect(formatInterval(const Duration(days: 90)), '3mo');
    });
  });

  group('retrievability', () {
    test('Given a reviewed card, then retrievability falls over time', () {
      var card = scheduler.newCard('x', const MeaningFacet(), t0);
      card = scheduler.review(card, Rating.easy, t0).card;
      final soon = scheduler.retrievability(
        card,
        t0.add(const Duration(days: 1)),
      );
      final late = scheduler.retrievability(
        card,
        t0.add(const Duration(days: 60)),
      );
      expect(soon, greaterThan(late));
      expect(soon, lessThanOrEqualTo(1));
    });
  });

  group('persistence', () {
    test('Given a reviewed card, when stored and read back, '
        'then card → row → card is equal', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = StudyRepositoryImpl(db);
      var card = scheduler.newCard(
        'verb-lesen',
        const FormFacet(Person.du),
        t0,
      );
      card = scheduler.review(card, Rating.good, t0).card;
      card = scheduler
          .review(card, Rating.good, t0.add(const Duration(minutes: 10)))
          .card
          .copyWith(lastExerciseType: 'E14');
      await repo.saveCards([card]);
      final back = (await repo.allCards()).requireValue.single;
      expect(back, card);
      expect(back.facet, const FormFacet(Person.du));
    });
  });
}
