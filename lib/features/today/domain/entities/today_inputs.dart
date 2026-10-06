import 'package:equatable/equatable.dart';

/// One finished session's wall time against the screens it showed
/// (answers plus intro cards), for the minute estimate.
final class PaceSample extends Equatable {
  const PaceSample({
    required this.seconds,
    required this.answers,
    required this.intros,
  });

  final int seconds;
  final int answers;
  final int intros;

  int get screens => answers + intros;

  @override
  List<Object?> get props => [seconds, answers, intros];
}

/// What the learner did today, from the attempt and session logs.
final class TodayTotals extends Equatable {
  const TodayTotals({
    this.answers = 0,
    this.firstAttempts = 0,
    this.firstTryCorrect = 0,
    this.catchUpFirstAttempts = 0,
    this.minutes = 0,
  });

  /// Every graded answer today, re-asks included.
  final int answers;

  /// Items answered today (re-asks excluded).
  final int firstAttempts;
  final int firstTryCorrect;

  /// First attempts in `catchup` sessions today.
  final int catchUpFirstAttempts;

  /// Minutes spent in sessions that ended today.
  final int minutes;

  @override
  List<Object?> get props => [
    answers,
    firstAttempts,
    firstTryCorrect,
    catchUpFirstAttempts,
    minutes,
  ];
}

/// The next new items: how many, from which topic, and what they are
/// called ("letters", "words").
final class NewItemsInfo extends Equatable {
  const NewItemsInfo({
    required this.count,
    this.topicId,
    this.topicTitle,
    this.nounOne = 'item',
    this.nounOther = 'items',
  });

  final int count;
  final String? topicId;
  final String? topicTitle;
  final String nounOne;
  final String nounOther;

  String noun(int n) => n == 1 ? nounOne : nounOther;

  @override
  List<Object?> get props => [count, topicId, topicTitle, nounOne, nounOther];
}

/// Everything the Today planner needs. All of it is plain data so the
/// planner stays a pure function (`planToday`).
final class TodayInputs extends Equatable {
  const TodayInputs({
    required this.nowUtc,
    required this.newItemsPerDay,
    required this.maxReviewsPerSession,
    required this.dueCount,
    required this.newToday,
    required this.anyNewLeft,
    required this.introducedTotal,
    required this.introducedToday,
    required this.hasHistory,
    this.today = const TodayTotals(),
    this.studiedDays = const {},
    this.pace = const [],
    this.firstAttempts30 = 0,
    this.wrongFirstAttempts30 = 0,
    this.medianResponseMs,
    this.dueSoon7 = 0,
    this.tomorrowDue = 0,
    this.nextDue,
    this.leechItemIds = const [],
    this.nextGuideTopicId,
    this.nextGuideTopicTitle,
    this.stepTopicId,
    this.stepTopicTitle,
    this.stepMastery = 1,
    this.meanRecall,
    this.reviewCards = 0,
  });

  final DateTime nowUtc;
  final int newItemsPerDay;
  final int maxReviewsPerSession;

  /// Unsuspended curriculum cards due now.
  final int dueCount;

  /// New items a general session would introduce now (cap applied).
  final NewItemsInfo newToday;

  /// Whether any item is still to be introduced (ignoring today's cap).
  final bool anyNewLeft;
  final int introducedTotal;
  final int introducedToday;

  /// Any attempt ever (a fresh install has none).
  final bool hasHistory;
  final TodayTotals today;

  /// Every local date (midnight) that counts as studied, with its number
  /// of answers.
  final Map<DateTime, int> studiedDays;
  final List<PaceSample> pace;
  final int firstAttempts30;
  final int wrongFirstAttempts30;
  final int? medianResponseMs;

  /// Cards that fall due within the next 7 days (not due now).
  final int dueSoon7;

  /// Cards that fall due before the end of tomorrow (not due now).
  final int tomorrowDue;

  /// The earliest future due date, when nothing is due tomorrow.
  final DateTime? nextDue;
  final List<String> leechItemIds;

  /// The topic of the next new item, when its guide is unopened.
  final String? nextGuideTopicId;
  final String? nextGuideTopicTitle;

  /// The learner's current step (topic) and its mastery (0–1).
  final String? stepTopicId;
  final String? stepTopicTitle;
  final double stepMastery;

  /// Mean FSRS retrievability over Review cards (only needed in catch-up).
  final double? meanRecall;
  final int reviewCards;

  @override
  List<Object?> get props => [
    nowUtc,
    newItemsPerDay,
    maxReviewsPerSession,
    dueCount,
    newToday,
    anyNewLeft,
    introducedTotal,
    introducedToday,
    hasHistory,
    today,
    studiedDays,
    pace,
    firstAttempts30,
    wrongFirstAttempts30,
    medianResponseMs,
    dueSoon7,
    tomorrowDue,
    nextDue,
    leechItemIds,
    nextGuideTopicId,
    nextGuideTopicTitle,
    stepTopicId,
    stepTopicTitle,
    stepMastery,
    meanRecall,
    reviewCards,
  ];
}
