import 'package:stufe/core/result/result.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';
import 'package:stufe/features/srs/domain/services/facet_unlocker.dart';
import 'package:stufe/features/srs/domain/services/spaced_repetition_scheduler.dart';

/// Due, unsuspended cards, earliest first (§4.5 step 1).
final class GetDueCards {
  const GetDueCards(this._repo, this._clock);
  final StudyRepository _repo;
  final Clock _clock;

  Future<Result<List<StudyCard>>> call({int? limit}) =>
      _repo.dueCards(_clock.nowUtc(), limit: limit);
}

final class ReviewOutcome {
  const ReviewOutcome({required this.card, required this.becameLeech});
  final StudyCard card;

  /// True on the lapse that makes this card a leech for the first time
  /// (show the one-off "Make it stick" sheet, §4.7).
  final bool becameLeech;
}

/// Rates a card with FSRS and logs the attempt in one transaction.
final class RecordReview {
  const RecordReview(this._repo, this._scheduler, this._clock);
  final StudyRepository _repo;
  final SpacedRepetitionScheduler _scheduler;
  final Clock _clock;

  Future<Result<ReviewOutcome>> call({
    required StudyCard card,
    required Rating rating,
    required AttemptLog attempt,
  }) async {
    final now = _clock.nowUtc();
    final reviewed = _scheduler.review(card, rating, now);
    final updated = reviewed.card.copyWith(
      lastExerciseType: attempt.exerciseType,
    );
    final log = AttemptLog(
      itemId: card.itemId,
      cardId: card.id,
      rating: rating,
      exerciseType: attempt.exerciseType,
      verdict: attempt.verdict,
      responseMs: attempt.responseMs,
      reviewedAt: now,
      sessionId: attempt.sessionId,
      stateBefore: card.state,
    );
    final saved = await _repo.saveReview(updated, log);
    return switch (saved) {
      Err(:final failure) => Err(failure),
      Ok() => Ok(
        ReviewOutcome(
          card: updated,
          becameLeech:
              !card.isLeech &&
              updated.isLeech &&
              updated.leechPromptedAt == null,
        ),
      ),
    };
  }
}

/// Interval previews for the self-grading buttons, formatted (§4.8).
final class PreviewIntervals {
  const PreviewIntervals(this._scheduler, this._clock);
  final SpacedRepetitionScheduler _scheduler;
  final Clock _clock;

  Map<Rating, String> call(StudyCard card) => {
    for (final e in _scheduler.previewIntervals(card, _clock.nowUtc()).entries)
      e.key: formatInterval(e.value),
  };
}

/// Creates cards for every facet that the §4.2 rules unlock and that does
/// not exist yet. Unlocked facets never count against the new-item cap.
final class UnlockFacets {
  const UnlockFacets(this._repo, this._scheduler, this._unlocker, this._clock);
  final StudyRepository _repo;
  final SpacedRepetitionScheduler _scheduler;
  final FacetUnlocker _unlocker;
  final Clock _clock;

  Future<Result<List<StudyCard>>> call(
    Curriculum curriculum, {
    String? activeTopicId,
    Iterable<ContentItem>? only,
  }) async {
    final cardsR = await _repo.allCards();
    final introR = await _repo.introducedItemIds();
    final guidesR = await _repo.openedGuideTopicIds();
    if (cardsR case Err(:final failure)) {
      return Err(failure);
    }
    if (introR case Err(:final failure)) {
      return Err(failure);
    }
    if (guidesR case Err(:final failure)) {
      return Err(failure);
    }
    final cards = cardsR.requireValue;
    final ctx = UnlockContext(
      introducedItemIds: introR.requireValue,
      openedGuideTopicIds: guidesR.requireValue,
      activeTopicId: activeTopicId,
      cardStates: {for (final c in cards) c.id: c.state},
    );
    final now = _clock.nowUtc();
    final created = <StudyCard>[];
    for (final item in only ?? curriculum.schedulableItems) {
      for (final facet in _unlocker.unlockedFacets(item, ctx)) {
        if (!ctx.exists(item.id, facet)) {
          created.add(_scheduler.newCard(item.id, facet, now));
        }
      }
    }
    if (created.isEmpty) {
      return const Ok([]);
    }
    final saved = await _repo.saveCards(created);
    return switch (saved) {
      Err(:final failure) => Err(failure),
      Ok() => Ok(created),
    };
  }
}

/// Marks items as introduced (they have been shown on an intro card) and
/// creates their first cards.
final class IntroduceItems {
  const IntroduceItems(this._repo, this._unlock, this._clock);
  final StudyRepository _repo;
  final UnlockFacets _unlock;
  final Clock _clock;

  Future<Result<List<StudyCard>>> call(
    Curriculum curriculum,
    List<ContentItem> items, {
    String? activeTopicId,
  }) async {
    final now = _clock.nowUtc();
    for (final item in items) {
      final r = await _repo.markIntroduced(item.id, now);
      if (r case Err(:final failure)) {
        return Err(failure);
      }
    }
    return _unlock(curriculum, activeTopicId: activeTopicId, only: items);
  }
}

/// Cards with ≥ 4 lapses, worst first (§4.7).
final class GetLeeches {
  const GetLeeches(this._repo);
  final StudyRepository _repo;

  Future<Result<List<StudyCard>>> call() async {
    final r = await _repo.allCards();
    return switch (r) {
      Err(:final failure) => Err(failure),
      Ok(:final value) => Ok(
        value.where((c) => c.isLeech).toList()
          ..sort((a, b) => b.lapses.compareTo(a.lapses)),
      ),
    };
  }
}

final class SuspendCard {
  const SuspendCard(this._repo);
  final StudyRepository _repo;

  Future<Result<void>> call(String cardId, {required bool suspended}) =>
      _repo.setSuspended(cardId, suspended: suspended);
}

/// Brings a card forward so it is asked soon (e.g. the gender card after an
/// article error in production, §4.6).
final class MakeCardDueNow {
  const MakeCardDueNow(this._repo, this._clock);
  final StudyRepository _repo;
  final Clock _clock;

  Future<Result<bool>> call(String itemId, Facet facet) async {
    final r = await _repo.cardsForItem(itemId);
    if (r case Err(:final failure)) {
      return Err(failure);
    }
    final card = r.requireValue.where((c) => c.facet == facet).firstOrNull;
    if (card == null || card.suspended) {
      return const Ok(false);
    }
    final now = _clock.nowUtc();
    if (!card.due.isAfter(now)) {
      return const Ok(true);
    }
    final saved = await _repo.saveCards([card.copyWith(due: now)]);
    return switch (saved) {
      Err(:final failure) => Err(failure),
      Ok() => const Ok(true),
    };
  }
}
