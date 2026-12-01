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

  // Statistics are aggregated in SQL: after a year there are tens of
  // thousands of attempts, and turning each into a Dart object costs
  // frames. "Pace" below means first attempts with a plausible response
  // time (more than 0, less than two minutes).

  /// Attempts per local calendar day (midnight keys) since [utc].
  Future<Result<Map<DateTime, int>>> attemptsPerLocalDaySince(DateTime utc);

  /// True retention since [utc]: first attempts on cards that were in
  /// Review, and how many of them were not rated Again (§3.5).
  Future<Result<({int total, int correct})>> retentionSince(DateTime utc);

  /// Median pace since [utc] in milliseconds, or `null` without attempts.
  Future<Result<int?>> medianResponseMsSince(DateTime utc);

  /// Median pace per item since [utc].
  Future<Result<List<ItemPace>>> itemPaceSince(DateTime utc);

  Future<Result<List<AttemptLog>>> attemptsForItem(String itemId);

  /// Every local day up to [nowUtc]'s that counts as studied
  /// (TODAY_DECISION.md): at least 10 answers, or a finished session (not
  /// Sound lab) with at least one answer ending that day. Value: the day's
  /// answers.
  Future<Result<Map<DateTime, int>>> studiedDays(DateTime nowUtc);

  /// XP earned in total and since [nowUtc]'s local midnight, weighted as
  /// `xpFor` in `progress/domain/services/streak.dart`.
  Future<Result<({int total, int today})>> xpTotals(DateTime nowUtc);

  /// Practice since [utc]: answers (re-asks included), first attempts,
  /// first attempts not wrong, first attempts in catch-up sessions, and
  /// minutes in sessions that ended since then.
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
  totalsSince(DateTime utc);

  /// The last [limit] finished sessions since [utc] with at least 5
  /// answers (Sound lab excluded), newest first: wall seconds, answers,
  /// and items introduced during the session (intro cards).
  Future<Result<List<({int seconds, int answers, int intros})>>> sessionPace(
    DateTime utc, {
    int limit = 10,
  });

  /// First attempts since [utc] and how many of them were wrong.
  Future<Result<({int total, int wrong})>> firstAttemptsSince(DateTime utc);

  /// Today's single-row numbers in one round trip (the Today screen):
  /// [totalsSince]'s practice since [dayStartUtc], first attempts and wrong
  /// ones since [monthAgoUtc], unsuspended cards due in (now, [weekEndUtc]]
  /// and in (now, [tomorrowEndUtc]], and the next due date after now.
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
  });

  /// Unsuspended cards with `fromUtc < due <= toUtc`.
  Future<Result<int>> dueCountBetween(DateTime fromUtc, DateTime toUtc);

  /// The earliest due date after [utc] of an unsuspended card, or null.
  Future<Result<DateTime?>> nextDueAfter(DateTime utc);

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
