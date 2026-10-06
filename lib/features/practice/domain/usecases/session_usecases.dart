import 'package:stufe/core/random/rng.dart';
import 'package:stufe/core/result/result.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/practice/domain/entities/answer.dart';
import 'package:stufe/features/practice/domain/entities/evaluation.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/entities/session_entry.dart';
import 'package:stufe/features/practice/domain/evaluators/answer_evaluator.dart';
import 'package:stufe/features/practice/domain/generators/exercise_factory.dart';
import 'package:stufe/features/practice/domain/generators/gen_context.dart';
import 'package:stufe/features/practice/domain/services/extras_builder.dart';
import 'package:stufe/features/practice/domain/services/session_builder.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';
import 'package:stufe/features/srs/domain/services/spaced_repetition_scheduler.dart';
import 'package:stufe/features/srs/domain/usecases/srs_usecases.dart';

/// A built session, ready to run.
final class SessionPlan {
  const SessionPlan({
    required this.id,
    required this.kind,
    required this.queue,
    required this.newCount,
    required this.dueCount,
    required this.context,
    this.topicId,
    this.newCapReached = false,
  });

  final String id;
  final SessionKind kind;
  final String? topicId;
  final List<SessionEntry> queue;
  final int newCount;
  final int dueCount;

  /// Generation context (seen items, mnemonics) for this session.
  final GenContext context;

  /// True when new items exist but today's cap is used up.
  final bool newCapReached;
}

/// Start of the learner's local day, in UTC.
DateTime startOfLocalDayUtc(DateTime nowUtc) => localDay(nowUtc).toUtc();

/// §4.5: due cards + new intro items, interleaved (general) or blocked
/// (topic practice).
final class BuildSession {
  const BuildSession({
    required this._repo,
    required this._unlock,
    required this._factory,
    required this._clock,
    required this._scheduler,
    this._builder = const SessionBuilder(),
    this._extras = const ExtrasBuilder(),
  });

  final StudyRepository _repo;
  final UnlockFacets _unlock;
  final ExerciseFactory _factory;
  final Clock _clock;
  final SpacedRepetitionScheduler _scheduler;
  final SessionBuilder _builder;
  final ExtrasBuilder _extras;

  Future<Result<SessionPlan>> call({
    required Curriculum curriculum,
    required Settings settings,
    required SessionKind kind,
    required Rng rng,
    required String sessionId,
    String? topicId,
    int? limit,
    List<String> itemIds = const [],
  }) async {
    final now = _clock.nowUtc();
    final unlocked = await _unlock(curriculum, activeTopicId: topicId);
    if (unlocked case Err(:final failure)) {
      return Err(failure);
    }
    final dueR = await _repo.dueCards(now);
    final introR = await _repo.introducedItemIds();
    final todayR = await _repo.introducedSince(startOfLocalDayUtc(now));
    final notesR = await _repo.mnemonics();
    for (final r in [dueR, introR, todayR, notesR]) {
      if (r case Err(:final failure)) {
        return Err(failure);
      }
    }
    final introduced = introR.requireValue;
    final ctx = GenContext(
      curriculum: curriculum,
      rng: rng,
      settings: settings,
      seenItemIds: introduced,
      mnemonics: notesR.requireValue,
      hour: now.toLocal().hour,
    );

    final topicItems = topicId == null
        ? null
        : curriculum.itemsInTopic(topicId).map((i) => i.id).toSet();
    var due = [
      for (final card in dueR.requireValue)
        if (curriculum.contains(card.itemId) &&
            (topicItems == null || topicItems.contains(card.itemId)))
          card,
    ];
    if (kind == SessionKind.catchup) {
      // After a break: the cards still most likely recalled first
      // (TODAY_DECISION.md → Re-entry). Ties: earlier due, then id.
      final r = {for (final c in due) c.id: _scheduler.retrievability(c, now)};
      due.sort((a, b) {
        final byR = r[b.id]!.compareTo(r[a.id]!);
        if (byR != 0) {
          return byR;
        }
        final byDue = a.due.compareTo(b.due);
        return byDue != 0 ? byDue : a.id.compareTo(b.id);
      });
    } else if (kind == SessionKind.weak) {
      // The chosen items' cards, due or not: practising what keeps slipping.
      final allR = await _repo.allCards();
      if (allR case Err(:final failure)) {
        return Err(failure);
      }
      final wanted = itemIds.toSet();
      due = [
        for (final c in allR.requireValue)
          if (!c.suspended &&
              wanted.contains(c.itemId) &&
              curriculum.contains(c.itemId))
            c,
      ];
    }
    final entries = [
      for (final card in due) _entry(card, curriculum, ctx, topicId),
    ];

    var newItems = <ContentItem>[];
    var capReached = false;
    if (kind == SessionKind.general || kind == SessionKind.topic) {
      final remaining = settings.newItemsPerDay - todayR.requireValue;
      final wanted = selectNewItems(
        curriculum,
        introduced: introduced,
        count: remaining > 0 ? remaining : 0,
        topicId: topicId,
      );
      newItems = wanted;
      capReached =
          remaining <= 0 &&
          selectNewItems(
            curriculum,
            introduced: introduced,
            count: 1,
            topicId: topicId,
          ).isNotEmpty;
    }

    final maxReviews = kind == SessionKind.weak
        ? due.length
        : limit ?? settings.maxReviewsPerSession;
    var extras = const <SessionEntry>[];
    if (topicId != null) {
      final allCards = await _repo.allCards();
      if (allCards case Err(:final failure)) {
        return Err(failure);
      }
      final dueIds = due.map((c) => c.id).toSet();
      final notDue = [
        for (final c in allCards.requireValue)
          if (!c.suspended &&
              !dueIds.contains(c.id) &&
              topicItems!.contains(c.itemId))
            c,
      ];
      extras = _extras.topicExtras(
        topicId: topicId,
        curriculum: curriculum,
        ctx: ctx,
        factory: _factory,
        queueSize: entries.length + newItems.length * 2,
        notDueCards: notDue,
      );
    }

    final queue = _builder.build(
      due: entries,
      newItemIds: [for (final i in newItems) i.id],
      maxReviews: maxReviews,
      rng: rng,
      blocked: topicId != null,
      extras: extras,
    );

    final saved = await _repo.startSession(
      StudySession(id: sessionId, kind: kind, startedAt: now),
    );
    if (saved case Err(:final failure)) {
      return Err(failure);
    }
    return Ok(
      SessionPlan(
        id: sessionId,
        kind: kind,
        topicId: topicId,
        queue: queue,
        newCount: newItems.length,
        dueCount: due.length > maxReviews ? maxReviews : due.length,
        context: ctx,
        newCapReached: capReached,
      ),
    );
  }

  CardEntry _entry(
    StudyCard card,
    Curriculum curriculum,
    GenContext ctx,
    String? topicId,
  ) {
    final item = curriculum.item(card.itemId)!;
    return CardEntry(
      card,
      plan: _factory.planFor(card, item, ctx),
      topicId: topicId ?? curriculum.primaryTopic(item)?.id,
    );
  }
}

/// An answer that has been graded but not yet saved. Saving happens on
/// Continue, so "I knew it" can still change it (§3.3).
final class PendingAttempt {
  const PendingAttempt({
    required this.exercise,
    required this.evaluation,
    required this.responseMs,
    required this.firstAttempt,
    required this.graded,
    this.overridden = false,
  });

  final Exercise exercise;
  final Evaluation evaluation;
  final int responseMs;

  /// False for retry-queue repeats (never re-rate FSRS).
  final bool firstAttempt;

  /// False for practice-only attempts.
  final bool graded;
  final bool overridden;

  bool get isWrong => evaluation is Wrong && !overridden;

  Rating get rating => overridden ? Rating.good : evaluation.defaultRating;

  Verdict get verdict => overridden
      ? Verdict.override
      : switch (evaluation) {
          Correct() => Verdict.correct,
          Almost() => Verdict.almost,
          Wrong() => Verdict.wrong,
        };

  PendingAttempt override() => PendingAttempt(
    exercise: exercise,
    evaluation: evaluation,
    responseMs: responseMs,
    firstAttempt: firstAttempt,
    graded: graded,
    overridden: true,
  );
}

/// Grades an answer without saving it.
final class SubmitAnswer {
  const SubmitAnswer([this._evaluator = const AnswerEvaluator()]);
  final AnswerEvaluator _evaluator;

  PendingAttempt call({
    required Exercise exercise,
    required Answer answer,
    required Settings settings,
    required int responseMs,
    required bool firstAttempt,
    bool graded = true,
  }) {
    return PendingAttempt(
      exercise: exercise,
      evaluation: _evaluator.evaluate(exercise, answer, settings),
      responseMs: responseMs,
      firstAttempt: firstAttempt,
      graded: graded && exercise.graded,
    );
  }
}

/// Saves a pending attempt: FSRS review for graded first attempts, a plain
/// log line otherwise; brings the gender card forward after an article
/// error.
final class CommitAttempt {
  const CommitAttempt({
    required this._repo,
    required this._record,
    required this._bringForward,
    required this._clock,
  });

  final StudyRepository _repo;
  final RecordReview _record;
  final MakeCardDueNow _bringForward;
  final Clock _clock;

  Future<Result<ReviewOutcome?>> call(
    PendingAttempt p, {
    required String sessionId,
  }) async {
    final card = p.exercise.card;
    final attempt = AttemptLog(
      itemId: p.exercise.itemId,
      cardId: card?.id,
      exerciseType: p.exercise.type.code,
      verdict: p.verdict,
      responseMs: p.responseMs,
      reviewedAt: _clock.nowUtc(),
      sessionId: sessionId,
      stateBefore: card?.state,
      firstAttempt: p.firstAttempt,
    );
    ReviewOutcome? outcome;
    if (card != null && p.graded && p.firstAttempt) {
      final r = await _record(card: card, rating: p.rating, attempt: attempt);
      switch (r) {
        case Err(:final failure):
          return Err(failure);
        case Ok(:final value):
          outcome = value;
      }
    } else {
      final r = await _repo.logAttempt(attempt);
      if (r case Err(:final failure)) {
        return Err(failure);
      }
    }
    if (!p.overridden && p.firstAttempt) {
      for (final facet in p.evaluation.bringForward) {
        if (facet == card?.facet) {
          continue;
        }
        final r = await _bringForward(p.exercise.itemId, facet);
        if (r case Err(:final failure)) {
          return Err(failure);
        }
      }
    }
    return Ok(outcome);
  }
}

final class FinishSession {
  const FinishSession(this._repo, this._clock);
  final StudyRepository _repo;
  final Clock _clock;

  Future<Result<void>> call(
    String id, {
    required int itemsDone,
    required int correctFirstTry,
  }) => _repo.finishSession(
    id,
    endedAt: _clock.nowUtc(),
    itemsDone: itemsDone,
    correctFirstTry: correctFirstTry,
  );
}
