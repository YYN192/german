import 'dart:math' as math;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/db/app_database.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/srs/data/fsrs_scheduler_adapter.dart';
import 'package:stufe/features/srs/data/study_repository_impl.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/services/facet_unlocker.dart';
import 'package:stufe/features/srs/domain/usecases/srs_usecases.dart';

import '../../helpers/content_fixture.dart';

void main() {
  late Curriculum c;
  late AppDatabase db;
  late StudyRepositoryImpl repo;
  late FakeClock clock;
  late FsrsSchedulerAdapter scheduler;
  late UnlockFacets unlock;
  late IntroduceItems introduce;
  late RecordReview record;
  const unlocker = FacetUnlocker(
    genderRuleTopicIds: {'gender_der', 'gender_die', 'gender_das'},
  );

  setUpAll(() async {
    c = await loadRealCurriculum();
  });

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = StudyRepositoryImpl(db);
    clock = FakeClock(DateTime.utc(2026, 10, 1, 8));
    scheduler = FsrsSchedulerAdapter(enableFuzzing: false);
    unlock = UnlockFacets(repo, scheduler, unlocker, clock);
    introduce = IntroduceItems(repo, unlock, clock);
    record = RecordReview(repo, scheduler, clock);
  });

  tearDown(() => db.close());

  AttemptLog attempt(String type) => AttemptLog(
    itemId: '',
    exerciseType: type,
    verdict: Verdict.correct,
    responseMs: 4000,
    reviewedAt: clock.nowUtc(),
  );

  test('Given an introduced noun, then its meaning card is created and '
      'counted as introduced today', () async {
    final kind = c.item('noun-kind')!;
    final created = (await introduce(c, [kind])).requireValue;
    expect(created.map((c) => c.id), ['noun-kind|meaning']);
    final today = localDay(clock.nowUtc()).toUtc();
    expect((await repo.introducedSince(today)).requireValue, 1);
    expect((await repo.introducedItemIds()).requireValue, {'noun-kind'});
  });

  test('Given a card rated good twice, when facets are unlocked again, '
      'then the next facet appears and the attempts are logged', () async {
    final kind = c.item('noun-kind')!;
    var card = (await introduce(c, [kind])).requireValue.single;
    card = (await record(
      card: card,
      rating: Rating.good,
      attempt: attempt('E02'),
    )).requireValue.card;
    clock.advance(const Duration(minutes: 10));
    card = (await record(
      card: card,
      rating: Rating.good,
      attempt: attempt('E01'),
    )).requireValue.card;
    expect(card.state, CardState.review);
    expect(card.lastExerciseType, 'E01');
    final created = (await unlock(c)).requireValue;
    expect(created.map((c) => c.id), ['noun-kind|production']);
    final logs = (await repo.attemptsForItem('noun-kind')).requireValue;
    expect(logs.length, 2);
    expect(logs.first.stateBefore, CardState.learning);
    expect(logs.first.rating, Rating.good);
  });

  test(
    'Given a card lapsing a 4th time, then it becomes a leech once',
    () async {
      var card = scheduler.newCard(
        'noun-kind',
        const MeaningFacet(),
        clock.nowUtc(),
      );
      card = card
          .copyWith(
            lapses: 3,
            state: CardState.review,
            stability: 5,
            difficulty: 5,
          )
          .copyWith(step: () => null, lastReview: clock.nowUtc());
      await repo.saveCards([card]);
      clock.advance(const Duration(days: 5));
      final outcome = (await record(
        card: card,
        rating: Rating.again,
        attempt: attempt('E03'),
      )).requireValue;
      expect(outcome.card.lapses, 4);
      expect(outcome.becameLeech, isTrue);
      final leeches = (await GetLeeches(repo)()).requireValue;
      expect(leeches.single.id, card.id);
    },
  );

  test('Given due cards, then they come back earliest first and suspended '
      'cards are excluded', () async {
    final now = clock.nowUtc();
    final a = scheduler
        .newCard('a', const MeaningFacet(), now)
        .copyWith(due: now.subtract(const Duration(hours: 1)));
    final b = scheduler
        .newCard('b', const MeaningFacet(), now)
        .copyWith(due: now.subtract(const Duration(hours: 2)));
    final s = scheduler
        .newCard('s', const MeaningFacet(), now)
        .copyWith(suspended: true);
    final future = scheduler
        .newCard('f', const MeaningFacet(), now)
        .copyWith(due: now.add(const Duration(days: 1)));
    await repo.saveCards([a, b, s, future]);
    final due = (await GetDueCards(repo, clock)()).requireValue;
    expect(due.map((c) => c.itemId), ['b', 'a']);
  });

  test('Given a card whose item disappeared, then orphan detection suspends '
      'it without deleting', () async {
    final now = clock.nowUtc();
    await repo.saveCards([
      scheduler.newCard('noun-kind', const MeaningFacet(), now),
      scheduler.newCard('noun-gone', const MeaningFacet(), now),
    ]);
    final orphans = (await repo.suspendOrphans({'noun-kind'})).requireValue;
    expect(orphans, ['noun-gone|meaning']);
    final all = (await repo.allCards()).requireValue;
    expect(all.length, 2);
    expect(all.firstWhere((c) => c.itemId == 'noun-gone').suspended, isTrue);
  });

  test('Given an orphaned item with several cards, then every card is '
      'suspended once and a second scan finds nothing', () async {
    final now = clock.nowUtc();
    await repo.saveCards([
      scheduler.newCard('noun-kind', const MeaningFacet(), now),
      scheduler.newCard('noun-gone', const MeaningFacet(), now),
      scheduler.newCard('noun-gone', const GenderFacet(), now),
      scheduler
          .newCard('noun-old', const MeaningFacet(), now)
          .copyWith(suspended: true),
    ]);
    final orphans = (await repo.suspendOrphans({'noun-kind'})).requireValue;
    expect(orphans, unorderedEquals(['noun-gone|meaning', 'noun-gone|gender']));
    expect((await repo.suspendOrphans({'noun-kind'})).requireValue, isEmpty);
    final all = (await repo.allCards()).requireValue;
    expect(all.where((c) => c.suspended).length, 3);
    expect(all.firstWhere((c) => c.itemId == 'noun-kind').suspended, isFalse);
  });

  test(
    'Given an article error, then the gender card becomes due now',
    () async {
      final now = clock.nowUtc();
      await repo.saveCards([
        scheduler
            .newCard('noun-kind', const GenderFacet(), now)
            .copyWith(due: now.add(const Duration(days: 9))),
      ]);
      final moved = (await MakeCardDueNow(repo, clock)(
        'noun-kind',
        const GenderFacet(),
      )).requireValue;
      expect(moved, isTrue);
      final card = (await repo.cardsForItem('noun-kind')).requireValue.single;
      expect(card.due, now);
    },
  );

  test('Given a mnemonic, then it is stored, updated and removed', () async {
    await repo.setMnemonic(
      'noun-kind',
      ' a kid in a das-triangle ',
      clock.nowUtc(),
    );
    expect((await repo.mnemonics()).requireValue, {
      'noun-kind': 'a kid in a das-triangle',
    });
    await repo.setMnemonic('noun-kind', '', clock.nowUtc());
    expect((await repo.mnemonics()).requireValue, isEmpty);
  });

  test('Given no speaking yet, then speech stats are zero; given three '
      'attempts with two matches, then they count (3, 2)', () async {
    expect((await repo.speechStats()).requireValue, (attempts: 0, matched: 0));
    for (final matched in [true, false, true]) {
      await repo.logSpeechAttempt(
        itemId: 'noun-kind',
        transcript: 'das Kind',
        matched: matched,
        atUtc: clock.nowUtc(),
      );
    }
    expect((await repo.speechStats()).requireValue, (attempts: 3, matched: 2));
  });

  test('Given the gender_die guide is opened, then its rules unlock', () async {
    await repo.markGuideOpened('gender_die', clock.nowUtc());
    final created = (await unlock(c)).requireValue.map((c) => c.id).toSet();
    expect(created, contains('rule-die-suffixes|apply'));
    expect(created, isNot(contains('rule-der-time|apply')));
  });

  test('Simulate 30 days: 10 new items a day, an 85%-correct learner. '
      'Then due counts stay sensible and cards mature', () async {
    final rnd = math.Random(7);
    final queue = c.schedulableItems
        .where(FacetUnlocker.needsIntroduction)
        .toList();
    final dueCounts = <int>[];
    var introducedCount = 0;
    for (var day = 0; day < 30; day++) {
      final batch = queue.skip(introducedCount).take(10).toList();
      introducedCount += batch.length;
      await introduce(c, batch);
      await unlock(c);
      // Two passes a day (morning and 15 minutes later) so learning steps
      // can progress, like a real 15-minute session.
      for (var pass = 0; pass < 2; pass++) {
        final due = (await GetDueCards(repo, clock)()).requireValue;
        if (pass == 0) {
          dueCounts.add(due.length);
        }
        for (final card in due) {
          final rating = rnd.nextDouble() < 0.85 ? Rating.good : Rating.again;
          await record(card: card, rating: rating, attempt: attempt('E01'));
        }
        await unlock(c);
        clock.advance(const Duration(minutes: 15));
      }
      clock.set(DateTime.utc(2026, 10, 2 + day, 8));
    }
    final cards = (await repo.allCards()).requireValue;
    final mature = cards.where((c) => c.isMastered).length;
    // Printed for the handoff notes.
    // ignore: avoid_print
    print('due per day: $dueCounts; cards: ${cards.length}; mature: $mature');
    expect(introducedCount, 300);
    expect(dueCounts.reduce(math.max), lessThan(400));
    expect(mature, greaterThan(50));
    expect(
      cards.where((c) => c.facet is ProductionFacet).length,
      greaterThan(50),
    );
    expect(cards.where((c) => c.itemId.startsWith('mp-')), isNotEmpty);
    // Nothing is scheduled for transfer items.
    expect(
      cards.where((card) => c.item(card.itemId)?.isTransferOnly ?? false),
      isEmpty,
    );
    expect(cards.every((card) => c.item(card.itemId) is ContentItem), isTrue);
  });
}
