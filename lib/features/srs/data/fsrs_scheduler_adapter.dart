// The ONLY file that imports package:fsrs (§6.2).
import 'package:fsrs/fsrs.dart' as fsrs;

import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/services/spaced_repetition_scheduler.dart';

/// FSRS (package `fsrs` 2.x) behind [SpacedRepetitionScheduler] (§4.8).
///
/// Learning steps 1 min / 10 min, relearning 10 min, maximum interval 365
/// days, fuzzing on. The package works in UTC only.
final class FsrsSchedulerAdapter implements SpacedRepetitionScheduler {
  FsrsSchedulerAdapter({
    double desiredRetention = 0.9,
    bool enableFuzzing = true,
  }) : _scheduler = _build(desiredRetention, enableFuzzing: enableFuzzing),
       // Previews use the unfuzzed interval so the buttons are stable.
       _preview = _build(desiredRetention, enableFuzzing: false);

  static const learningSteps = [Duration(minutes: 1), Duration(minutes: 10)];
  static const relearningSteps = [Duration(minutes: 10)];
  static const maximumIntervalDays = 365;

  final fsrs.Scheduler _scheduler;
  final fsrs.Scheduler _preview;

  double get desiredRetention => _scheduler.desiredRetention;

  static fsrs.Scheduler _build(
    double desiredRetention, {
    required bool enableFuzzing,
  }) => fsrs.Scheduler(
    desiredRetention: desiredRetention,
    learningSteps: learningSteps,
    relearningSteps: relearningSteps,
    maximumInterval: maximumIntervalDays,
    enableFuzzing: enableFuzzing,
  );

  @override
  StudyCard newCard(String itemId, Facet facet, DateTime nowUtc) {
    final now = nowUtc.toUtc();
    return StudyCard(
      itemId: itemId,
      facet: facet,
      state: CardState.learning,
      step: 0,
      due: now,
      createdAt: now,
    );
  }

  @override
  ({StudyCard card, ReviewRecord record}) review(
    StudyCard card,
    Rating rating,
    DateTime nowUtc,
  ) {
    final now = nowUtc.toUtc();
    final result = _scheduler.reviewCard(
      toFsrs(card),
      _rating(rating),
      reviewDateTime: now,
    );
    final lapsed = rating == Rating.again && card.state == CardState.review;
    final updated = fromFsrs(
      result.card,
      card,
    ).copyWith(reps: card.reps + 1, lapses: card.lapses + (lapsed ? 1 : 0));
    return (
      card: updated,
      record: ReviewRecord(
        cardId: card.id,
        rating: rating,
        reviewedAt: now,
        stateBefore: card.state,
      ),
    );
  }

  @override
  Map<Rating, Duration> previewIntervals(StudyCard card, DateTime nowUtc) {
    final now = nowUtc.toUtc();
    return {
      for (final rating in Rating.values)
        rating: _preview
            .reviewCard(toFsrs(card), _rating(rating), reviewDateTime: now)
            .card
            .due
            .difference(now),
    };
  }

  @override
  double retrievability(StudyCard card, DateTime nowUtc) => _scheduler
      .getCardRetrievability(toFsrs(card), currentDateTime: nowUtc.toUtc());

  /// Domain card → package card (the package's int id is unused).
  static fsrs.Card toFsrs(StudyCard card) => fsrs.Card(
    cardId: 0,
    state: switch (card.state) {
      CardState.learning => fsrs.State.learning,
      CardState.review => fsrs.State.review,
      CardState.relearning => fsrs.State.relearning,
    },
    step: card.state == CardState.review ? null : (card.step ?? 0),
    stability: card.stability,
    difficulty: card.difficulty,
    due: card.due.toUtc(),
    lastReview: card.lastReview?.toUtc(),
  );

  /// Package card → domain card, keeping the domain-only fields of [base].
  static StudyCard fromFsrs(fsrs.Card c, StudyCard base) => StudyCard(
    itemId: base.itemId,
    facet: base.facet,
    state: switch (c.state) {
      fsrs.State.learning => CardState.learning,
      fsrs.State.review => CardState.review,
      fsrs.State.relearning => CardState.relearning,
    },
    due: c.due.toUtc(),
    createdAt: base.createdAt,
    stability: c.stability,
    difficulty: c.difficulty,
    step: c.step,
    lastReview: c.lastReview?.toUtc(),
    lapses: base.lapses,
    reps: base.reps,
    suspended: base.suspended,
    lastExerciseType: base.lastExerciseType,
    leechPromptedAt: base.leechPromptedAt,
  );

  static fsrs.Rating _rating(Rating r) => switch (r) {
    Rating.again => fsrs.Rating.again,
    Rating.hard => fsrs.Rating.hard,
    Rating.good => fsrs.Rating.good,
    Rating.easy => fsrs.Rating.easy,
  };
}
