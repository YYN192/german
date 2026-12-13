import 'package:equatable/equatable.dart';

import 'package:stufe/features/tutor/domain/entities/learner_profile.dart';

enum UiLanguage { en, bg }

/// The facet a learner gets wrong, as the scheduler stores it
/// (`Facet.key`), with every `form:<person>` facet sent as `form`.
enum MistakeKind {
  meaning,
  production,
  gender,
  plural,
  number,
  dictation,
  conjugation,
  // `name` clashes with Enum.name, so the letter-name facet has its own.
  letterName,
  rule,
  discriminate,
  apply,
  produce,
  order,
  recall,
  acc,
  perfekt,
  form;

  /// The value in the tutor contract.
  String get wire => this == letterName ? 'name' : name;
}

/// One of the items the learner misses most, as a course word.
final class MissedItem extends Equatable {
  const MissedItem({
    required this.itemId,
    required this.lemma,
    required this.kind,
  });

  final String itemId;

  /// The course's German text without punctuation.
  final String lemma;
  final MistakeKind kind;

  @override
  List<Object?> get props => [itemId, lemma, kind];
}

/// Everything the tutor is told about the learner: structured fields
/// only, each checked against the contract's allowlist.
final class TutorContext extends Equatable {
  const TutorContext({
    this.profile = LearnerProfile.unknown,
    this.uiLanguage,
    this.currentTopic,
    this.recentTopics = const [],
    this.missed = const [],
  });

  final LearnerProfile profile;
  final UiLanguage? uiLanguage;
  final String? currentTopic;

  /// Most recent first, at most `TutorLimits.recentTopics`.
  final List<String> recentTopics;

  /// Most missed first, at most `TutorLimits.missed`.
  final List<MissedItem> missed;

  @override
  List<Object?> get props => [
    profile,
    uiLanguage,
    currentTopic,
    recentTopics,
    missed,
  ];
}
