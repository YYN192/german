import 'package:equatable/equatable.dart';

import 'package:stufe/features/srs/domain/entities/study_card.dart';

/// What the learner submitted.
sealed class Answer extends Equatable {
  const Answer();
}

/// Typed text. [hintsUsed] counts hint / slow-audio presses: two or more cap
/// the rating at Hard (§4.6).
final class TextAnswer extends Answer {
  const TextAnswer(this.text, {this.hintsUsed = 0});
  final String text;
  final int hintsUsed;

  @override
  List<Object?> get props => [text, hintsUsed];
}

/// One option picked (multiple choice, article buttons, sound options).
final class ChoiceAnswer extends Answer {
  const ChoiceAnswer(this.index);
  final int index;

  @override
  List<Object?> get props => [index];
}

/// Several options picked (E18 subjects, E22 capital words).
final class MultiChoiceAnswer extends Answer {
  const MultiChoiceAnswer(this.indices);
  final Set<int> indices;

  @override
  List<Object?> get props => [indices.toList()..sort()];
}

/// The learner's own rating (E01).
final class SelfGradeAnswer extends Answer {
  const SelfGradeAnswer(this.rating);
  final Rating rating;

  @override
  List<Object?> get props => [rating];
}

/// Several typed cells (E13 grid, E24 family).
final class GridAnswer extends Answer {
  const GridAnswer(this.cells);
  final List<String> cells;

  @override
  List<Object?> get props => [cells];
}

/// An order of option indices (E20a, E26, E19c).
final class OrderAnswer extends Answer {
  const OrderAnswer(this.order);
  final List<int> order;

  @override
  List<Object?> get props => [order];
}

/// E16: a tapped word (or "All correct") plus the typed correction.
final class SpotErrorAnswer extends Answer {
  const SpotErrorAnswer({this.tokenIndex, this.correction = ''});

  /// Null means "All correct".
  final int? tokenIndex;
  final String correction;

  @override
  List<Object?> get props => [tokenIndex, correction];
}

/// E12: what the recogniser heard.
final class SpeechAnswer extends Answer {
  const SpeechAnswer(this.transcript);
  final String transcript;

  @override
  List<Object?> get props => [transcript];
}

/// E15: the chosen group plus the typed form of the cell the rule changes.
final class GroupSortAnswer extends Answer {
  const GroupSortAnswer({required this.groupIndex, required this.form});
  final int groupIndex;
  final String form;

  @override
  List<Object?> get props => [groupIndex, form];
}
