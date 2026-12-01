import 'dart:async';

import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';

/// Delegates to a real repository, but can hold attempt writes
/// (`saveReview`, `logAttempt`) on a gate, so a test can deliver a second
/// event while the first handler is suspended mid-write. It also counts
/// [retentionReads], which only the Progress screen makes.
final class GatedStudyRepository implements StudyRepository {
  GatedStudyRepository(this._inner);

  final StudyRepository _inner;
  int retentionReads = 0;

  /// Makes [studiedDays] fail, to test Today's load-failure state.
  bool failStudiedDays = false;
  Completer<void>? _gate;
  Completer<void> _reached = Completer<void>();

  /// Makes the next attempt writes wait until [release].
  void hold() {
    _gate = Completer<void>();
    _reached = Completer<void>();
  }

  /// Completes when a write is waiting at the gate.
  Future<void> get reached => _reached.future;

  void release() => _gate?.complete();

  Future<void> _pass() async {
    final gate = _gate;
    if (gate == null) {
      return;
    }
    if (!_reached.isCompleted) {
      _reached.complete();
    }
    await gate.future;
  }

  @override
  Future<Result<void>> saveReview(StudyCard card, AttemptLog log) async {
    await _pass();
    return _inner.saveReview(card, log);
  }

  @override
  Future<Result<void>> logAttempt(AttemptLog log) async {
    await _pass();
    return _inner.logAttempt(log);
  }

  @override
  Future<Result<List<StudyCard>>> allCards() => _inner.allCards();
  @override
  Future<Result<List<StudyCard>>> cardsForItem(String itemId) =>
      _inner.cardsForItem(itemId);
  @override
  Future<Result<List<StudyCard>>> dueCards(DateTime nowUtc, {int? limit}) =>
      _inner.dueCards(nowUtc, limit: limit);
  @override
  Future<Result<void>> saveCards(List<StudyCard> cards) =>
      _inner.saveCards(cards);
  @override
  Future<Result<List<AttemptLog>>> attemptsSince(DateTime utc) =>
      _inner.attemptsSince(utc);
  @override
  Future<Result<Map<DateTime, int>>> attemptsPerLocalDaySince(DateTime utc) =>
      _inner.attemptsPerLocalDaySince(utc);
  @override
  Future<Result<({int total, int correct})>> retentionSince(DateTime utc) {
    retentionReads++;
    return _inner.retentionSince(utc);
  }

  @override
  Future<Result<int?>> medianResponseMsSince(DateTime utc) =>
      _inner.medianResponseMsSince(utc);
  @override
  Future<Result<List<ItemPace>>> itemPaceSince(DateTime utc) =>
      _inner.itemPaceSince(utc);
  @override
  Future<Result<List<AttemptLog>>> attemptsForItem(String itemId) =>
      _inner.attemptsForItem(itemId);
  @override
  Future<Result<Set<String>>> introducedItemIds() => _inner.introducedItemIds();
  @override
  Future<Result<int>> introducedSince(DateTime utc) =>
      _inner.introducedSince(utc);
  @override
  Future<Result<void>> markIntroduced(String itemId, DateTime atUtc) =>
      _inner.markIntroduced(itemId, atUtc);
  @override
  Future<Result<Set<String>>> openedGuideTopicIds() =>
      _inner.openedGuideTopicIds();
  @override
  Future<Result<void>> markGuideOpened(String topicId, DateTime atUtc) =>
      _inner.markGuideOpened(topicId, atUtc);
  @override
  Future<Result<Map<String, String>>> mnemonics() => _inner.mnemonics();
  @override
  Future<Result<void>> setMnemonic(
    String itemId,
    String text,
    DateTime atUtc,
  ) => _inner.setMnemonic(itemId, text, atUtc);
  @override
  Future<Result<void>> setSuspended(String cardId, {required bool suspended}) =>
      _inner.setSuspended(cardId, suspended: suspended);
  @override
  Future<Result<List<String>>> suspendOrphans(Set<String> validItemIds) =>
      _inner.suspendOrphans(validItemIds);
  @override
  Future<Result<void>> startSession(StudySession session) =>
      _inner.startSession(session);
  @override
  Future<Result<void>> finishSession(
    String id, {
    required DateTime endedAt,
    required int itemsDone,
    required int correctFirstTry,
  }) => _inner.finishSession(
    id,
    endedAt: endedAt,
    itemsDone: itemsDone,
    correctFirstTry: correctFirstTry,
  );
  @override
  Future<Result<List<StudySession>>> sessions() => _inner.sessions();
  @override
  Future<Result<void>> logSpeechAttempt({
    required String itemId,
    required String transcript,
    required bool matched,
    required DateTime atUtc,
  }) => _inner.logSpeechAttempt(
    itemId: itemId,
    transcript: transcript,
    matched: matched,
    atUtc: atUtc,
  );
  @override
  Future<Result<({int attempts, int matched})>> speechStats() =>
      _inner.speechStats();
  @override
  Future<Result<void>> resetAll() => _inner.resetAll();

  @override
  Future<Result<({int total, int today})>> xpTotals(DateTime nowUtc) =>
      _inner.xpTotals(nowUtc);

  @override
  Future<Result<Map<DateTime, int>>> studiedDays(DateTime nowUtc) async =>
      failStudiedDays
      ? const Err(StorageFailure('disk on fire'))
      : _inner.studiedDays(nowUtc);

  @override
  Future<
    Result<
      ({
        int answers,
        int firstAttempts,
        int firstTryCorrect,
        int catchUpFirstAttempts,
        int minutes,
      })
    >
  >
  totalsSince(DateTime utc) => _inner.totalsSince(utc);

  @override
  Future<Result<List<({int seconds, int answers, int intros})>>> sessionPace(
    DateTime utc, {
    int limit = 10,
  }) => _inner.sessionPace(utc, limit: limit);

  @override
  Future<Result<({int total, int wrong})>> firstAttemptsSince(DateTime utc) =>
      _inner.firstAttemptsSince(utc);

  @override
  Future<Result<int>> dueCountBetween(DateTime fromUtc, DateTime toUtc) =>
      _inner.dueCountBetween(fromUtc, toUtc);

  @override
  Future<Result<DateTime?>> nextDueAfter(DateTime utc) =>
      _inner.nextDueAfter(utc);

  @override
  Future<
    Result<
      ({
        int answers,
        int firstAttempts,
        int firstTryCorrect,
        int catchUpFirstAttempts,
        int minutes,
        int monthFirstAttempts,
        int monthWrong,
        int dueWeek,
        int dueTomorrow,
        DateTime? nextDue,
      })
    >
  >
  todayCounts({
    required DateTime nowUtc,
    required DateTime dayStartUtc,
    required DateTime monthAgoUtc,
    required DateTime weekEndUtc,
    required DateTime tomorrowEndUtc,
  }) => _inner.todayCounts(
    nowUtc: nowUtc,
    dayStartUtc: dayStartUtc,
    monthAgoUtc: monthAgoUtc,
    weekEndUtc: weekEndUtc,
    tomorrowEndUtc: tomorrowEndUtc,
  );
}
