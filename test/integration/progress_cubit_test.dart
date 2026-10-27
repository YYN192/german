import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/core/events/progress_changes.dart';
import 'package:stufe/features/progress/presentation/cubit/progress_cubit.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';

import '../helpers/fakes.dart';

final _now = DateTime.utc(2026, 10, 1, 8);

AttemptLog log(
  String item,
  int msAgoMinutes, {
  Rating? rating = Rating.good,
  CardState? before = CardState.review,
  int ms = 3000,
  bool first = true,
}) => AttemptLog(
  itemId: item,
  exerciseType: 'E02',
  verdict: rating == Rating.again ? Verdict.wrong : Verdict.correct,
  rating: rating,
  responseMs: ms,
  reviewedAt: _now.subtract(Duration(minutes: msAgoMinutes)),
  stateBefore: before,
  firstAttempt: first,
);

StudyCard card(String item, {DateTime? due, int lapses = 0, double? s}) =>
    StudyCard(
      itemId: item,
      facet: const MeaningFacet(),
      state: s == null ? CardState.learning : CardState.review,
      due: due ?? _now,
      createdAt: _now,
      lapses: lapses,
      stability: s,
    );

/// ProgressCubit against the whole app (real repository and curriculum).
void main() {
  group('ProgressCubit', () {
    setUp(() async => setUpApp(now: _now));

    Future<void> seed() async {
      final repo = sl<StudyRepository>();
      await repo.saveCards([
        card('noun-kind', s: 30),
        card('noun-tag', lapses: 5, s: 2),
        card('verb-lesen', due: _now.add(const Duration(days: 1))),
      ]);
      for (final l in [
        log('noun-kind', 5, ms: 2000),
        log('noun-kind', 60 * 24, ms: 2400),
        log('noun-tag', 10, rating: Rating.again, ms: 9000),
        log('noun-tag', 60 * 24 * 3, ms: 11000),
      ]) {
        await repo.logAttempt(l);
      }
    }

    test('Given some history, then the numbers match it', () async {
      await seed();
      final cubit = sl<ProgressCubit>();
      await cubit.load();
      final s = cubit.state as ProgressReady;
      expect(s.reviewsLast30, 4);
      expect(s.reviewsPerDay.last.count, 2);
      expect(s.retention.total, 4);
      expect(s.retention.correct, 3);
      expect(s.forecast[0].count, 2);
      expect(s.forecast[1].count, 1);
      expect(s.slowest.first.itemId, 'noun-tag');
      expect(s.leeches.single.display, 'der Tag');
      expect(s.matureCards, 1);
      expect(s.mastery.map((m) => m.topicId), contains('alphabet_words'));
      await cubit.close();
    });

    test('Given a progress change, then the cubit reloads', () async {
      final cubit = sl<ProgressCubit>();
      await cubit.load();
      expect((cubit.state as ProgressReady).cards, 0);
      await seed();
      sl<ProgressChanges>().notify();
      await cubit.stream.firstWhere((s) => s is ProgressReady && s.cards == 3);
      await cubit.close();
    });
  });
}
