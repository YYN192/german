import 'package:equatable/equatable.dart';

import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/practice/domain/entities/exercise_type.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

/// Where a card is on the ladder (§4.4).
enum CardStage {
  /// Never reviewed: learning step 1.
  first,

  /// Learning step 2+ or relearning.
  learning,

  /// Review, stability < 21 days.
  young,

  /// Review, stability ≥ 21 days.
  mature;

  static CardStage of(StudyCard card) {
    if (card.reps == 0) {
      return CardStage.first;
    }
    if (card.state != CardState.review) {
      return CardStage.learning;
    }
    return card.stabilityDays < 21 ? CardStage.young : CardStage.mature;
  }
}

/// A chosen exercise type plus its variant.
final class ExercisePlan extends Equatable {
  const ExercisePlan(
    this.type, {
    this.reverse = false,
    this.choice = false,
    this.audioOnly = false,
    this.sprint = false,
    this.sentence = false,
  });

  final ExerciseType type;

  /// Sentence dictation instead of a single word (mature E08).
  final bool sentence;

  /// EN → DE multiple choice (E02 reverse).
  final bool reverse;

  /// Multiple-choice stepping stone of a typed exercise (E05, E09, E10).
  final bool choice;

  /// Audio-only prompt (E08 audio → meaning).
  final bool audioOnly;

  /// Article sprint (mature gender cards).
  final bool sprint;

  @override
  List<Object?> get props => [
    type,
    reverse,
    choice,
    audioOnly,
    sprint,
    sentence,
  ];
}

const _meaningFirst = [ExercisePlan(ExerciseType.meaningChoice)];
const _meaningLearning = [ExercisePlan(ExerciseType.flashcard)];
const _meaningYoung = [
  ExercisePlan(ExerciseType.flashcard),
  ExercisePlan(ExerciseType.meaningChoice, audioOnly: true),
];
const _reverseChoice = [
  ExercisePlan(ExerciseType.meaningChoice, reverse: true),
];

/// The ladder (§4.4): which exercise types fit a card at its stage.
final class ExercisePicker {
  const ExercisePicker(this._c);

  final Curriculum _c;

  /// Candidates in preference order (before rotation).
  List<ExercisePlan> candidates(StudyCard card, ContentItem item) {
    final stage = CardStage.of(card);
    final facet = card.facet;
    return switch (item) {
      Noun() => _noun(item, facet, stage),
      Verb() => _verb(item, facet, stage),
      Word() => switch (facet) {
        MeaningFacet() => _meaning(stage),
        _ =>
          stage == CardStage.first
              ? _reverseChoice
              : const [ExercisePlan(ExerciseType.typedProduction)],
      },
      Letter() => switch (stage) {
        CardStage.first => const [
          ExercisePlan(ExerciseType.letterName, choice: true),
        ],
        CardStage.learning || CardStage.young => const [
          ExercisePlan(ExerciseType.letterName),
          ExercisePlan(ExerciseType.letterName, choice: true),
        ],
        CardStage.mature => const [
          ExercisePlan(ExerciseType.letterName),
          ExercisePlan(ExerciseType.spellingDictation),
        ],
      },
      SoundRule() => [
        const ExercisePlan(ExerciseType.soundRule),
        if (stage != CardStage.first && item.length != null)
          const ExercisePlan(ExerciseType.vowelLength),
      ],
      MinimalPair() => const [ExercisePlan(ExerciseType.minimalPair)],
      GenderRule() => switch (item.id) {
        'rule-capitalisation' => const [
          ExercisePlan(ExerciseType.capitalisation),
        ],
        'rule-das-nominalised' => const [
          ExercisePlan(ExerciseType.nominalise),
          ExercisePlan(ExerciseType.genderRule),
        ],
        _ => const [ExercisePlan(ExerciseType.genderRule)],
      },
      PronounItem() when facet is AccusativeFacet => switch (stage) {
        CardStage.first => const [
          ExercisePlan(ExerciseType.accusative, choice: true),
        ],
        _ => const [
          ExercisePlan(ExerciseType.accusative),
          ExercisePlan(ExerciseType.accusative, choice: true),
        ],
      },
      PronounItem() =>
        stage == CardStage.first
            ? const [
                ExercisePlan(ExerciseType.pronounSwap),
                ExercisePlan(ExerciseType.typedProduction),
              ]
            : const [
                ExercisePlan(ExerciseType.pronounSwap),
                ExercisePlan(ExerciseType.whoCouldItBe),
                // Situations (E19a) exist only for du, ihr and Sie.
                ExercisePlan(ExerciseType.register),
                ExercisePlan(ExerciseType.typedProduction),
              ],
      Phrase() => switch (stage) {
        CardStage.first => _reverseChoice,
        CardStage.learning => const [
          ExercisePlan(ExerciseType.typedProduction),
        ],
        _ => const [
          ExercisePlan(ExerciseType.register),
          ExercisePlan(ExerciseType.typedProduction),
        ],
      },
      Chunk() =>
        stage == CardStage.first
            ? _reverseChoice
            : const [ExercisePlan(ExerciseType.countryChunk)],
      SequenceSet() => const [ExercisePlan(ExerciseType.sequence)],
      FreeCard() => const [ExercisePlan(ExerciseType.flashcard)],
    };
  }

  List<ExercisePlan> _meaning(CardStage stage) => switch (stage) {
    CardStage.first => _meaningFirst,
    CardStage.learning => _meaningLearning,
    CardStage.young => _meaningYoung,
    CardStage.mature => _meaningLearning,
  };

  List<ExercisePlan> _noun(Noun noun, Facet facet, CardStage stage) {
    switch (facet) {
      case MeaningFacet():
        return _meaning(stage);
      case ProductionFacet():
        final special = <ExercisePlan>[
          if (_inTopic(noun, 'calendar'))
            const ExercisePlan(ExerciseType.sequence),
          if (_inTopic(noun, 'compass_weather') &&
              noun.ruleIds.contains('rule-der-compass'))
            const ExercisePlan(ExerciseType.compass),
          if (_c.familyOf(noun.id) != null)
            const ExercisePlan(ExerciseType.animalFamily),
        ];
        return switch (stage) {
          CardStage.first => _reverseChoice,
          CardStage.learning => const [
            ExercisePlan(ExerciseType.typedProduction),
          ],
          CardStage.young => [
            const ExercisePlan(ExerciseType.typedProduction),
            const ExercisePlan(ExerciseType.cloze),
            ...special,
          ],
          CardStage.mature => [
            const ExercisePlan(ExerciseType.typedProduction),
            const ExercisePlan(ExerciseType.cloze),
            const ExercisePlan(ExerciseType.translate),
            ...special,
          ],
        };
      case GenderFacet():
        return switch (stage) {
          CardStage.first ||
          CardStage.learning => const [ExercisePlan(ExerciseType.article)],
          CardStage.young => const [
            ExercisePlan(ExerciseType.article),
            ExercisePlan(ExerciseType.genderRule),
            ExercisePlan(ExerciseType.spotError),
          ],
          CardStage.mature => const [
            ExercisePlan(ExerciseType.article, sprint: true),
            ExercisePlan(ExerciseType.spotError),
          ],
        };
      case PluralFacet():
        return stage == CardStage.first
            ? const [ExercisePlan(ExerciseType.plural, choice: true)]
            : const [ExercisePlan(ExerciseType.plural)];
      case NumberCheckFacet():
        return const [ExercisePlan(ExerciseType.numberCheck)];
      case AccusativeFacet():
        return switch (stage) {
          CardStage.first => const [
            ExercisePlan(ExerciseType.accusative, choice: true),
          ],
          CardStage.learning => const [
            ExercisePlan(ExerciseType.accusative),
            ExercisePlan(ExerciseType.accusative, choice: true),
          ],
          CardStage.young || CardStage.mature => const [
            ExercisePlan(ExerciseType.accusative),
            ExercisePlan(ExerciseType.spotError),
          ],
        };
      case DictationFacet():
        return stage == CardStage.mature
            ? const [
                ExercisePlan(ExerciseType.dictation, sentence: true),
                ExercisePlan(ExerciseType.dictation),
              ]
            : const [ExercisePlan(ExerciseType.dictation)];
      default:
        return const [ExercisePlan(ExerciseType.flashcard)];
    }
  }

  bool _inTopic(ContentItem item, String topic) =>
      item.topicIds.contains(topic);

  List<ExercisePlan> _verb(Verb verb, Facet facet, CardStage stage) {
    switch (facet) {
      case MeaningFacet():
        return _meaning(stage);
      case ProductionFacet():
        return stage == CardStage.first
            ? _reverseChoice
            : const [ExercisePlan(ExerciseType.typedProduction)];
      case ConjugationFacet():
        return switch (stage) {
          CardStage.first => const [ExercisePlan(ExerciseType.verbGroupSort)],
          CardStage.learning => const [
            ExercisePlan(ExerciseType.quickConjugate),
          ],
          CardStage.young => const [
            ExercisePlan(ExerciseType.conjugationGrid),
            ExercisePlan(ExerciseType.quickConjugate),
            ExercisePlan(ExerciseType.spotError),
          ],
          CardStage.mature => const [
            ExercisePlan(ExerciseType.quickConjugate),
            ExercisePlan(ExerciseType.spotError),
            ExercisePlan(ExerciseType.translate),
          ],
        };
      case PerfektFacet():
        return switch (stage) {
          CardStage.first => const [
            ExercisePlan(ExerciseType.perfekt, choice: true),
          ],
          CardStage.learning => const [
            ExercisePlan(ExerciseType.perfekt),
            ExercisePlan(ExerciseType.perfekt, choice: true),
          ],
          CardStage.young || CardStage.mature => const [
            ExercisePlan(ExerciseType.perfekt),
            ExercisePlan(ExerciseType.spotError),
          ],
        };
      case FormFacet():
        return switch (stage) {
          CardStage.first || CardStage.learning => const [
            ExercisePlan(ExerciseType.quickConjugate),
          ],
          CardStage.young => const [
            ExercisePlan(ExerciseType.quickConjugate),
            ExercisePlan(ExerciseType.spotError),
            ExercisePlan(ExerciseType.cloze),
          ],
          CardStage.mature => const [
            ExercisePlan(ExerciseType.quickConjugate),
            ExercisePlan(ExerciseType.spotError),
            ExercisePlan(ExerciseType.translate),
          ],
        };
      default:
        return const [ExercisePlan(ExerciseType.flashcard)];
    }
  }

  /// Candidates ordered for this attempt: a weighted random first choice
  /// that favours types not used last time for this card, then the rest.
  List<ExercisePlan> ordered(StudyCard card, ContentItem item, Rng rng) {
    final list = candidates(card, item);
    if (list.length < 2) {
      return list;
    }
    final weights = [
      for (final p in list) p.type.code == card.lastExerciseType ? 0.35 : 1.0,
    ];
    final first = rng.weighted(list, weights);
    return [first, ...list.where((p) => p != first)];
  }
}
