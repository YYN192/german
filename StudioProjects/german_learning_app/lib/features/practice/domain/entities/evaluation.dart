import 'package:equatable/equatable.dart';

import 'package:stufe/core/text/diff.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

/// The verdict on one part of a multi-part answer (a grid cell, a word of a
/// dictated sentence, an animal-family slot).
enum PartVerdict { correct, almost, wrong }

final class PartResult extends Equatable {
  const PartResult({
    required this.label,
    required this.given,
    required this.expected,
    required this.verdict,
    this.reason,
  });

  final String label;
  final String given;
  final String expected;
  final PartVerdict verdict;
  final String? reason;

  @override
  List<Object?> get props => [label, given, expected, verdict, reason];
}

/// The result of grading one answer (§4.6).
sealed class Evaluation extends Equatable {
  const Evaluation({
    this.expected = '',
    this.reason,
    this.diff = const [],
    this.parts = const [],
    this.rating,
    this.bringForward = const [],
  });

  /// The correct answer as it should be shown.
  final String expected;

  /// Why: the rule, the mistake, or what to do differently.
  final String? reason;

  /// Character- or word-level diff of the learner's answer against
  /// [expected].
  final List<DiffSegment> diff;
  final List<PartResult> parts;

  /// Overrides the default rating mapping (e.g. an article error in noun
  /// production is "Not quite" but rated Hard, §4.6).
  final Rating? rating;

  /// Facets of the same item to make due now (the gender card after an
  /// article error).
  final List<Facet> bringForward;

  /// Default FSRS mapping: wrong → again, almost → hard, correct → good.
  /// Never easy: only self-grading can produce it.
  Rating get defaultRating =>
      rating ??
      switch (this) {
        Correct() => Rating.good,
        Almost() => Rating.hard,
        Wrong() => Rating.again,
      };

  bool get isCorrect => this is Correct;

  @override
  List<Object?> get props => [
    runtimeType,
    expected,
    reason,
    diff,
    parts,
    rating,
    bringForward,
  ];
}

final class Correct extends Evaluation {
  const Correct({super.expected, super.reason, super.parts, super.rating});
}

final class Almost extends Evaluation {
  const Almost({
    required super.expected,
    required super.reason,
    required super.diff,
    super.parts,
    super.rating,
    super.bringForward,
  });
}

/// Shown as "Not quite".
final class Wrong extends Evaluation {
  const Wrong({
    required super.expected,
    required super.reason,
    required super.diff,
    super.parts,
    super.rating,
    super.bringForward,
  });
}
