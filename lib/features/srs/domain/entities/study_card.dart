import 'package:equatable/equatable.dart';

import 'package:stufe/features/srs/domain/entities/facet.dart';

enum CardState { learning, review, relearning }

enum Rating { again, hard, good, easy }

/// Lapses at which a card counts as a leech (§4.7).
const leechThreshold = 4;

/// `(itemId, facet)` plus its scheduling state (§4.1). All times are UTC.
final class StudyCard extends Equatable {
  const StudyCard({
    required this.itemId,
    required this.facet,
    required this.state,
    required this.due,
    required this.createdAt,
    this.stability,
    this.difficulty,
    this.step,
    this.lastReview,
    this.lapses = 0,
    this.reps = 0,
    this.suspended = false,
    this.lastExerciseType,
    this.leechPromptedAt,
  });

  static String idFor(String itemId, Facet facet) => '$itemId|${facet.key}';

  final String itemId;
  final Facet facet;
  final CardState state;
  final DateTime due;
  final DateTime createdAt;
  final double? stability;
  final double? difficulty;
  final int? step;
  final DateTime? lastReview;
  final int lapses;
  final int reps;
  final bool suspended;

  /// The exercise type last used for this card (ladder rotation, §4.4).
  final String? lastExerciseType;
  final DateTime? leechPromptedAt;

  String get id => idFor(itemId, facet);

  bool get isNew => reps == 0;

  bool get isLeech => lapses >= leechThreshold;

  bool isDue(DateTime nowUtc) => !suspended && !due.isAfter(nowUtc);

  /// Stability in days, 0 for cards never reviewed.
  double get stabilityDays => stability ?? 0;

  /// Counts toward topic mastery (§3.2).
  bool get isMastered => state == CardState.review && stabilityDays >= 7;

  StudyCard copyWith({
    CardState? state,
    DateTime? due,
    double? stability,
    double? difficulty,
    int? Function()? step,
    DateTime? lastReview,
    int? lapses,
    int? reps,
    bool? suspended,
    String? lastExerciseType,
    DateTime? leechPromptedAt,
  }) {
    return StudyCard(
      itemId: itemId,
      facet: facet,
      state: state ?? this.state,
      due: due ?? this.due,
      createdAt: createdAt,
      stability: stability ?? this.stability,
      difficulty: difficulty ?? this.difficulty,
      step: step != null ? step() : this.step,
      lastReview: lastReview ?? this.lastReview,
      lapses: lapses ?? this.lapses,
      reps: reps ?? this.reps,
      suspended: suspended ?? this.suspended,
      lastExerciseType: lastExerciseType ?? this.lastExerciseType,
      leechPromptedAt: leechPromptedAt ?? this.leechPromptedAt,
    );
  }

  @override
  List<Object?> get props => [
    itemId,
    facet,
    state,
    due,
    createdAt,
    stability,
    difficulty,
    step,
    lastReview,
    lapses,
    reps,
    suspended,
    lastExerciseType,
    leechPromptedAt,
  ];
}

/// What one FSRS review did (the scheduler's review log).
final class ReviewRecord extends Equatable {
  const ReviewRecord({
    required this.cardId,
    required this.rating,
    required this.reviewedAt,
    required this.stateBefore,
  });

  final String cardId;
  final Rating rating;
  final DateTime reviewedAt;
  final CardState stateBefore;

  @override
  List<Object?> get props => [cardId, rating, reviewedAt, stateBefore];
}
