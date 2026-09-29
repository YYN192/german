import 'package:equatable/equatable.dart';

import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';

/// The explanation cards that open a topic (§3.2, §9.8).
final class Guide extends Equatable {
  const Guide({required this.topicId, required this.cards});

  final String topicId;
  final List<GuideCard> cards;

  @override
  List<Object?> get props => [topicId, cards];
}

sealed class GuideCard extends Equatable {
  const GuideCard();
}

/// A question asked before the rule is explained (R11).
final class TryFirstCard extends GuideCard {
  const TryFirstCard({
    required this.prompt,
    required this.options,
    required this.answer,
    required this.explanation,
    this.audio,
    this.revealAudio,
  });

  final String prompt;
  final List<String> options;
  final int answer;
  final String explanation;

  /// German text played as part of the question.
  final String? audio;

  /// German text played after the answer is revealed.
  final String? revealAudio;

  @override
  List<Object?> get props => [
    prompt,
    options,
    answer,
    explanation,
    audio,
    revealAudio,
  ];
}

final class TextCard extends GuideCard {
  const TextCard({
    required this.title,
    required this.body,
    this.examples = const [],
  });

  final String title;

  /// Light markup: `**bold**` and `*italic*`.
  final String body;
  final List<ExampleSentence> examples;

  @override
  List<Object?> get props => [title, body, examples];
}

final class TableCard extends GuideCard {
  const TableCard({
    required this.title,
    required this.columns,
    required this.rows,
    this.audioColumns = const [],
    this.note,
  });

  final String title;
  final List<String> columns;
  final List<List<String>> rows;

  /// Columns whose cells are German and can be tapped to hear.
  final List<int> audioColumns;
  final String? note;

  @override
  List<Object?> get props => [title, columns, rows, audioColumns, note];
}

enum ReferenceKind { letters, soundRules, genderRules, verbList }

/// A card rendered from content items (letter table, rule list …).
final class ReferenceCard extends GuideCard {
  const ReferenceCard({
    required this.kind,
    required this.title,
    this.body,
    this.ids = const [],
    this.gender,
  });

  final ReferenceKind kind;
  final String title;
  final String? body;
  final List<String> ids;
  final Gender? gender;

  @override
  List<Object?> get props => [kind, title, body, ids, gender];
}

/// Conjugation tables of the given verbs, endings highlighted.
final class VerbTableCard extends GuideCard {
  const VerbTableCard({
    required this.title,
    required this.verbIds,
    this.body,
    this.note,
  });

  final String title;
  final List<String> verbIds;
  final String? body;
  final String? note;

  @override
  List<Object?> get props => [title, verbIds, body, note];
}

/// The closing "What you'll practise" card.
final class PractiseCard extends GuideCard {
  const PractiseCard({required this.exerciseCodes});

  /// Exercise codes such as `E04`.
  final List<String> exerciseCodes;

  @override
  List<Object?> get props => [exerciseCodes];
}
