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

import '../helpers/content_fixture.dart';

/// A month of study through the real use cases, repository and FSRS: checks
/// that the pieces together keep the load sensible.
void main() {
  late Curriculum c;
  late AppDatabase db;

  setUpAll(() async {
    c = await loadRealCurriculum();
  });

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('Simulate 30 days: 10 new items a day, an 85%-correct learner. '
      'Then due counts stay sensible and cards mature', () async {
    final repo = StudyRepositoryImpl(db);
    final clock = FakeClock(DateTime.utc(2026, 10, 1, 8));
    final scheduler = FsrsSchedulerAdapter(enableFuzzing: false);
    const unlocker = FacetUnlocker(
      genderRuleTopicIds: {'gender_der', 'gender_die', 'gender_das'},
    );
    final unlock = UnlockFacets(repo, scheduler, unlocker, clock);
    final introduce = IntroduceItems(repo, unlock, clock);
    final record = RecordReview(repo, scheduler, clock);
    AttemptLog attempt() => AttemptLog(
      itemId: '',
      exerciseType: 'E01',
      verdict: Verdict.correct,
      responseMs: 4000,
      reviewedAt: clock.nowUtc(),
    );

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
          await record(card: card, rating: rating, attempt: attempt());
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
