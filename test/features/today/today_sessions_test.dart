import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/practice/domain/entities/session_entry.dart';
import 'package:stufe/features/practice/domain/usecases/session_usecases.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';
import 'package:stufe/features/srs/domain/services/spaced_repetition_scheduler.dart';

import '../../helpers/fakes.dart';

final _now = DateTime.utc(2026, 10, 16, 16);

/// A Review card last reviewed [daysAgo] days ago with [stability] days:
/// the larger stability / elapsed, the higher its retrievability.
StudyCard _card(String item, {required double stability, int daysAgo = 10}) =>
    StudyCard(
      itemId: item,
      facet: const MeaningFacet(),
      state: CardState.review,
      due: _now.subtract(const Duration(days: 1)),
      createdAt: _now.subtract(const Duration(days: 60)),
      lastReview: _now.subtract(Duration(days: daysAgo)),
      stability: stability,
      difficulty: 5,
      reps: 4,
    );

void main() {
  late List<String> items;

  Future<SessionPlan> build(
    SessionKind kind, {
    int? limit,
    List<String> itemIds = const [],
  }) async {
    final r = await sl<BuildSession>()(
      curriculum: sl<CurriculumStore>().current,
      settings: const Settings(),
      kind: kind,
      rng: Rng(3),
      sessionId: 's-${kind.name}',
      limit: limit,
      itemIds: itemIds,
    );
    return r.requireValue;
  }

  setUp(() async {
    await setUpApp(now: _now);
    // Real nouns from the course, so every card is in the curriculum.
    items = [
      for (final i in sl<CurriculumStore>().current.items)
        if (i.id.startsWith('noun-')) i.id,
    ].take(6).toList();
    final stabilities = [1.0, 40.0, 5.0, 80.0, 2.0, 20.0];
    await sl<StudyRepository>().saveCards([
      for (var k = 0; k < items.length; k++)
        _card(items[k], stability: stabilities[k]),
    ]);
  });

  test('Given a backlog, then a catch-up session takes exactly the limit, '
      'highest retrievability first, and no new items', () async {
    final plan = await build(SessionKind.catchup, limit: 3);
    final taken = {
      for (final e in plan.queue)
        if (e is CardEntry) e.card.itemId,
    };
    // Stabilities 80, 40 and 20 days are the most likely still recalled.
    expect(taken, {items[3], items[1], items[5]});
    expect(plan.queue.whereType<IntroEntry>(), isEmpty);
    expect(plan.newCount, 0);
    expect(plan.kind, SessionKind.catchup);
  });

  test('Given the scheduler, then retrievability really orders the cards '
      'as the test assumes', () {
    final s = sl<SpacedRepetitionScheduler>();
    expect(
      s.retrievability(_card('x', stability: 80), _now),
      greaterThan(s.retrievability(_card('x', stability: 1), _now)),
    );
  });

  test('Given slipping items, then a weak session practises only them, '
      'due or not, without new items', () async {
    await sl<StudyRepository>().saveCards([
      _card(
        items[0],
        stability: 1,
      ).copyWith(due: _now.add(const Duration(days: 5))),
    ]);
    final plan = await build(SessionKind.weak, itemIds: [items[0], items[2]]);
    final practised = {
      for (final e in plan.queue)
        if (e is CardEntry) e.card.itemId,
    };
    expect(practised, {items[0], items[2]});
    expect(plan.queue.whereType<IntroEntry>(), isEmpty);
  });
}
