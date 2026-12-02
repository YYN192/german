import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/db/app_database.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/srs/data/fsrs_scheduler_adapter.dart';
import 'package:stufe/features/srs/data/study_repository_impl.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

/// StudyRepositoryImpl on an in-memory database: the SQL is the unit.
void main() {
  final now = DateTime.utc(2026, 10, 1, 8);
  final scheduler = FsrsSchedulerAdapter(enableFuzzing: false);
  late AppDatabase db;
  late StudyRepositoryImpl repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = StudyRepositoryImpl(db);
  });

  tearDown(() => db.close());

  StudyCard card(String item, [Facet facet = const MeaningFacet()]) =>
      scheduler.newCard(item, facet, now);

  group('cards', () {
    test('Given a reviewed card, when stored and read back, then it is '
        'equal', () async {
      var c = card('verb-lesen', const FormFacet(Person.du));
      c = scheduler.review(c, Rating.good, now).card;
      c = scheduler
          .review(c, Rating.good, now.add(const Duration(minutes: 10)))
          .card
          .copyWith(lastExerciseType: 'E14');
      await repo.saveCards([c]);

      final back = (await repo.allCards()).requireValue.single;

      expect(back, c);
    });

    test('Given due, future and suspended cards, then due cards come back '
        'earliest first without the others', () async {
      await repo.saveCards([
        card('a').copyWith(due: now.subtract(const Duration(hours: 1))),
        card('b').copyWith(due: now.subtract(const Duration(hours: 2))),
        card('s').copyWith(suspended: true),
        card('f').copyWith(due: now.add(const Duration(days: 1))),
      ]);

      final due = (await repo.dueCards(now)).requireValue;

      expect(due.map((c) => c.itemId), ['b', 'a']);
    });
  });

  group('orphans', () {
    setUp(() async {
      await repo.saveCards([
        card('noun-kind'),
        card('noun-gone'),
        card('noun-gone', const GenderFacet()),
        card('noun-old').copyWith(suspended: true),
      ]);
    });

    test('Given an item gone from the course, then each of its active cards '
        'is reported', () async {
      final orphans = await repo.suspendOrphans({'noun-kind'});

      expect(
        orphans.requireValue,
        unorderedEquals(['noun-gone|meaning', 'noun-gone|gender']),
      );
    });

    test('Given orphans, then they are suspended, not deleted', () async {
      await repo.suspendOrphans({'noun-kind'});

      final all = (await repo.allCards()).requireValue;
      expect((all.length, all.where((c) => c.suspended).length), (4, 3));
    });

    test('Given orphans, then cards still in the course stay active', () async {
      await repo.suspendOrphans({'noun-kind'});

      final kind = (await repo.cardsForItem('noun-kind')).requireValue.single;
      expect(kind.suspended, isFalse);
    });

    test('Given a second scan, then nothing new is found', () async {
      await repo.suspendOrphans({'noun-kind'});

      final again = await repo.suspendOrphans({'noun-kind'});

      expect(again.requireValue, isEmpty);
    });
  });

  group('reviews and introductions', () {
    test('Given an item introduced now, then it counts as introduced '
        'today', () async {
      await repo.markIntroduced('noun-kind', now);

      final today = await repo.introducedSince(localDay(now).toUtc());

      expect(today.requireValue, 1);
    });

    test('Given an item introduced, then its id is listed', () async {
      await repo.markIntroduced('noun-kind', now);

      expect((await repo.introducedItemIds()).requireValue, {'noun-kind'});
    });

    test(
      'Given a saved review, then its attempt is logged for the item',
      () async {
        final c = card('noun-kind');
        final log = AttemptLog(
          itemId: 'noun-kind',
          cardId: c.id,
          exerciseType: 'E02',
          verdict: Verdict.correct,
          rating: Rating.good,
          responseMs: 2000,
          reviewedAt: now,
          stateBefore: CardState.learning,
        );

        await repo.saveReview(c, log);

        final logs = (await repo.attemptsForItem('noun-kind')).requireValue;
        expect(
          (logs.single.rating, logs.single.stateBefore),
          (Rating.good, CardState.learning),
        );
      },
    );

    test('Given a guide opened, then its topic is listed', () async {
      await repo.markGuideOpened('gender_die', now);

      expect((await repo.openedGuideTopicIds()).requireValue, {'gender_die'});
    });
  });

  group('mnemonics', () {
    test(
      'Given a hook with spaces around it, then it is stored trimmed',
      () async {
        await repo.setMnemonic('noun-kind', ' a kid in a das-triangle ', now);

        expect((await repo.mnemonics()).requireValue, {
          'noun-kind': 'a kid in a das-triangle',
        });
      },
    );

    test(
      'Given a new hook for the same word, then it replaces the old',
      () async {
        await repo.setMnemonic('noun-kind', 'old', now);

        await repo.setMnemonic('noun-kind', 'new', now);

        expect((await repo.mnemonics()).requireValue, {'noun-kind': 'new'});
      },
    );

    test('Given an empty hook, then the stored one is removed', () async {
      await repo.setMnemonic('noun-kind', 'a kid', now);

      await repo.setMnemonic('noun-kind', '', now);

      expect((await repo.mnemonics()).requireValue, isEmpty);
    });
  });

  group('speech stats', () {
    test('Given no speaking yet, then the stats are zero', () async {
      expect((await repo.speechStats()).requireValue, (
        attempts: 0,
        matched: 0,
      ));
    });

    test(
      'Given three attempts with two matches, then they count (3, 2)',
      () async {
        for (final matched in [true, false, true]) {
          await repo.logSpeechAttempt(
            itemId: 'noun-kind',
            transcript: 'das Kind',
            matched: matched,
            atUtc: now,
          );
        }

        expect((await repo.speechStats()).requireValue, (
          attempts: 3,
          matched: 2,
        ));
      },
    );
  });
}
