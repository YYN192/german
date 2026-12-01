part of 'session_bloc.dart';

enum SessionPhase { answering, feedback }

sealed class SessionState extends Equatable {
  const SessionState();

  @override
  List<Object?> get props => [];
}

final class SessionLoading extends SessionState {
  const SessionLoading();
}

final class SessionFailed extends SessionState {
  const SessionFailed(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

/// The "Make it stick" prompt for a card that just became a leech (§4.7).
final class LeechPrompt extends Equatable {
  const LeechPrompt({
    required this.itemId,
    required this.cardId,
    required this.display,
    this.ruleText,
    this.relatedPair,
    this.mnemonic,
  });

  final String itemId;
  final String cardId;
  final String display;
  final String? ruleText;

  /// A minimal pair related to the item's sound, if any.
  final String? relatedPair;
  final String? mnemonic;

  @override
  List<Object?> get props => [itemId, cardId, display, ruleText, relatedPair];
}

final class SessionRunning extends SessionState {
  const SessionRunning({
    required this.sessionId,
    required this.kind,
    required this.done,
    required this.remaining,
    this.topicId,
    this.intro,
    this.introMnemonic,
    this.exercise,
    this.isRetry = false,
    this.phase = SessionPhase.answering,
    this.pending,
    this.previews = const {},
    this.leech,
    this.notice,
    this.entryKey = 0,
    this.xp = 0,
  });

  final String sessionId;
  final SessionKind kind;
  final String? topicId;

  /// Exercises answered so far (progress bar).
  final int done;

  /// Entries left, including the current one.
  final int remaining;

  /// Set while an introduction card is shown.
  final ContentItem? intro;
  final String? introMnemonic;

  /// Set while an exercise is shown.
  final Exercise? exercise;
  final bool isRetry;
  final SessionPhase phase;

  /// The graded but not yet saved answer (feedback phase).
  final PendingAttempt? pending;

  /// Interval previews for the self-grading buttons (E01).
  final Map<Rating, String> previews;
  final LeechPrompt? leech;

  /// One-off message, e.g. "Today's new items are done".
  final String? notice;

  /// Changes with every new screen, so widgets reset their input.
  final int entryKey;

  /// XP earned so far in this session (`xpFor`).
  final int xp;

  double get progress {
    final total = done + remaining;
    return total == 0 ? 1 : done / total;
  }

  /// "I knew it" is offered once, for a wrong objective first attempt.
  bool get canOverride {
    final p = pending;
    return p != null &&
        p.isWrong &&
        p.firstAttempt &&
        exercise is! FlashcardExercise;
  }

  SessionRunning copyWith({
    SessionPhase? phase,
    PendingAttempt? Function()? pending,
    LeechPrompt? Function()? leech,
    String? Function()? notice,
  }) => SessionRunning(
    sessionId: sessionId,
    kind: kind,
    topicId: topicId,
    done: done,
    remaining: remaining,
    intro: intro,
    introMnemonic: introMnemonic,
    exercise: exercise,
    isRetry: isRetry,
    phase: phase ?? this.phase,
    pending: pending != null ? pending() : this.pending,
    previews: previews,
    leech: leech != null ? leech() : this.leech,
    notice: notice != null ? notice() : this.notice,
    entryKey: entryKey,
    xp: xp,
  );

  @override
  List<Object?> get props => [
    sessionId,
    done,
    remaining,
    intro?.id,
    exercise,
    isRetry,
    phase,
    pending?.evaluation,
    pending?.overridden,
    previews,
    leech,
    notice,
    entryKey,
    xp,
  ];
}

/// End-of-session summary (§3.3). No confetti.
final class SessionSummary extends Equatable {
  const SessionSummary({
    required this.itemsDone,
    required this.firstAttempts,
    required this.correctFirstTry,
    required this.elapsed,
    required this.newLearned,
    required this.toWatch,
    this.sprintMedianMs,
    this.xpEarned = 0,
    this.streakDays,
    this.milestones = const [],
  });

  final int itemsDone;
  final int firstAttempts;
  final int correctFirstTry;
  final Duration elapsed;
  final List<String> newLearned;

  /// Items whose first attempt failed; the summary links each to its word
  /// page, where a memory hook can be added.
  final List<({String id, String display})> toWatch;

  /// Median response time of article-sprint answers, if any (§5 E04).
  final int? sprintMedianMs;
  final int xpEarned;

  /// The streak after this session; null when nothing was answered.
  final int? streakDays;

  /// What this session achieved, most important first (`milestones`).
  final List<Milestone> milestones;

  double get accuracy =>
      firstAttempts == 0 ? 0 : correctFirstTry / firstAttempts;

  @override
  List<Object?> get props => [
    itemsDone,
    firstAttempts,
    correctFirstTry,
    elapsed,
    newLearned,
    toWatch,
    sprintMedianMs,
    xpEarned,
    streakDays,
    milestones,
  ];
}

final class SessionDone extends SessionState {
  const SessionDone(this.summary, {this.emptyReason});
  final SessionSummary summary;

  /// Set when there was nothing to study.
  final String? emptyReason;

  @override
  List<Object?> get props => [summary, emptyReason];
}
