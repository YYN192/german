import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

/// Persistence of the learner's progress: cards, attempts, introductions,
/// notes, opened guides and sessions.
abstract interface class StudyRepository {
  Future<Result<List<StudyCard>>> allCards();

  Future<Result<List<StudyCard>>> cardsForItem(String itemId);

  /// Unsuspended cards with `due <= now`, earliest first.
  Future<Result<List<StudyCard>>> dueCards(DateTime nowUtc, {int? limit});

  /// Inserts or replaces.
  Future<Result<void>> saveCards(List<StudyCard> cards);

  /// Saves the reviewed card and its attempt in one transaction.
  Future<Result<void>> saveReview(StudyCard card, AttemptLog log);

  Future<Result<void>> logAttempt(AttemptLog log);

  Future<Result<List<AttemptLog>>> attemptsSince(DateTime utc);

  Future<Result<List<AttemptLog>>> attemptsForItem(String itemId);

  Future<Result<Set<String>>> introducedItemIds();

  /// How many items were introduced at or after [utc].
  Future<Result<int>> introducedSince(DateTime utc);

  Future<Result<void>> markIntroduced(String itemId, DateTime atUtc);

  Future<Result<Set<String>>> openedGuideTopicIds();

  Future<Result<void>> markGuideOpened(String topicId, DateTime atUtc);

  Future<Result<Map<String, String>>> mnemonics();

  /// Empty [text] removes the note.
  Future<Result<void>> setMnemonic(String itemId, String text, DateTime atUtc);

  Future<Result<void>> setSuspended(String cardId, {required bool suspended});

  /// Suspends cards whose item no longer exists; returns their ids.
  Future<Result<List<String>>> suspendOrphans(Set<String> validItemIds);

  Future<Result<void>> startSession(StudySession session);

  Future<Result<void>> finishSession(
    String id, {
    required DateTime endedAt,
    required int itemsDone,
    required int correctFirstTry,
  });

  Future<Result<List<StudySession>>> sessions();

  /// A "Say it" result: statistics only, never fed into FSRS (§5 E12).
  Future<Result<void>> logSpeechAttempt({
    required String itemId,
    required String transcript,
    required bool matched,
    required DateTime atUtc,
  });

  /// (attempts, matched) counts of speaking practice.
  Future<Result<({int attempts, int matched})>> speechStats();

  /// Deletes all progress (Settings → Reset progress).
  Future<Result<void>> resetAll();
}
