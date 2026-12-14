import 'package:equatable/equatable.dart';

import 'package:stufe/features/tutor/domain/entities/learner_profile.dart';

enum UiLanguage { en, bg }

/// The facet a learner gets wrong, as the scheduler stores it
/// (`Facet.key`), with every `form:<person>` facet sent as `form`. Only
/// facets of items that have a German word: sound rules, minimal pairs,
/// gender rules, sequences and own cards are not sent.
enum MistakeKind {
  meaning,
  production,
  gender,
  plural,
  number,
  dictation,
  conjugation,
  form,
  perfekt,
  acc,
  produce,
  // `name` clashes with Enum.name, so the letter-name facet has its own.
  letterName;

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

  /// The item's German text with everything but letters, spaces and
  /// hyphens removed (`docs/contracts/tutor-chat.md` names the source).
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
