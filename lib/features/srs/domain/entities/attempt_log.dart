import 'package:equatable/equatable.dart';

import 'package:stufe/features/srs/domain/entities/study_card.dart';

/// An item's median first-attempt response time over [attempts] answers.
typedef ItemPace = ({String itemId, int medianMs, int attempts});

/// How an attempt was judged (§6.4 `review_logs.evaluation`).
enum Verdict { correct, almost, wrong, override }

/// One logged attempt, graded into FSRS or not (§4.1 Attempt).
final class AttemptLog extends Equatable {
  const AttemptLog({
    required this.itemId,
    required this.exerciseType,
    required this.verdict,
    required this.responseMs,
    required this.reviewedAt,
    this.id,
    this.cardId,
    this.rating,
    this.sessionId,
    this.stateBefore,
    this.firstAttempt = true,
  });

  final int? id;

  /// Null for practice-only attempts (Sound lab, transfer items).
  final String? cardId;
  final String itemId;

  /// Null when the attempt did not rate FSRS (retry repeats, bonus reviews).
  final Rating? rating;
  final String exerciseType;
  final Verdict verdict;

  /// From the exercise becoming visible to Check (§4.9).
  final int responseMs;
  final DateTime reviewedAt;
  final String? sessionId;

  /// The card's state before this attempt (true retention needs it).
  final CardState? stateBefore;

  /// False for retry-queue repeats.
  final bool firstAttempt;

  bool get isCorrect =>
      verdict == Verdict.correct || verdict == Verdict.override;

  AttemptLog copyWith({Verdict? verdict, Rating? rating}) => AttemptLog(
    id: id,
    itemId: itemId,
    exerciseType: exerciseType,
    verdict: verdict ?? this.verdict,
    responseMs: responseMs,
    reviewedAt: reviewedAt,
    cardId: cardId,
    rating: rating ?? this.rating,
    sessionId: sessionId,
    stateBefore: stateBefore,
    firstAttempt: firstAttempt,
  );

  @override
  List<Object?> get props => [
    id,
    itemId,
    exerciseType,
    verdict,
    responseMs,
    reviewedAt,
    cardId,
    rating,
    sessionId,
    stateBefore,
    firstAttempt,
  ];
}

/// Stored by name in the database and in backups: add values, never
/// rename. `catchup` is a paced review-only session after a break,
/// highest retrievability first; `weak` practises chosen (leech) items.
enum SessionKind { general, topic, quick, soundlab, catchup, weak }

/// A finished or running study session.
final class StudySession extends Equatable {
  const StudySession({
    required this.id,
    required this.kind,
    required this.startedAt,
    this.endedAt,
    this.itemsDone = 0,
    this.correctFirstTry = 0,
  });

  final String id;
  final SessionKind kind;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int itemsDone;
  final int correctFirstTry;

  @override
  List<Object?> get props => [
    id,
    kind,
    startedAt,
    endedAt,
    itemsDone,
    correctFirstTry,
  ];
}

/// XP for one answer: only first attempts earn it, weighted by the
/// result, so repeats and retries can't farm it. A wrong first attempt
/// still earns a little: the retrieval attempt itself helps (R1). "I knew
/// it" (override) scores like wrong: it fixes the schedule, not the XP,
/// so pressing it never pays.
int xpFor(Verdict verdict, {required bool firstAttempt}) {
  if (!firstAttempt) return 0;
  return switch (verdict) {
    Verdict.correct => 10,
    Verdict.almost => 5,
    Verdict.wrong || Verdict.override => 2,
  };
}
