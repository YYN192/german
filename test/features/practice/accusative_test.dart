import 'package:flutter_test/flutter_test.dart' hide Evaluation;
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/content/domain/entities/banks.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/practice/domain/entities/answer.dart';
import 'package:stufe/features/practice/domain/entities/evaluation.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/entities/exercise_type.dart';
import 'package:stufe/features/practice/domain/entities/session_entry.dart';
import 'package:stufe/features/practice/domain/evaluators/answer_evaluator.dart';
import 'package:stufe/features/practice/domain/generators/gen_context.dart';
import 'package:stufe/features/practice/domain/generators/grammar_generators.dart'
    as grammar;
import 'package:stufe/features/practice/domain/services/exercise_picker.dart';
import 'package:stufe/features/practice/domain/services/extras_builder.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/services/facet_unlocker.dart';

import '../../helpers/content_fixture.dart';

StudyCard _card(
  String item,
  Facet facet, {
  int reps = 0,
  CardState state = CardState.learning,
  double stability = 2,
}) => StudyCard(
  itemId: item,
  facet: facet,
  state: state,
  due: DateTime.utc(2026),
  createdAt: DateTime.utc(2026),
  reps: reps,
  stability: stability,
);

void main() {
  late Curriculum c;
  late FacetUnlocker unlocker;
  const evaluator = AnswerEvaluator();
  const settings = Settings();

  setUpAll(() async {
    c = await loadRealCurriculum();
    unlocker = FacetUnlocker(accusativeItemIds: c.accusativeItemIds);
  });

  GenContext ctx([int seed = 1]) => GenContext(curriculum: c, rng: Rng(seed));
  Noun noun(String id) => c.itemOf<Noun>(id)!;

  AccusativeExercise exercise(
    String nounId, {
    bool choice = false,
    String? gap,
    int seed = 1,
  }) {
    for (var s = seed; s < seed + 50; s++) {
      final e = grammar.accusative(
        _card(nounId, const AccusativeFacet()),
        noun(nounId),
        ctx(s),
        choice: choice,
      ) as AccusativeExercise?;
      if (e != null && (gap == null || e.answer == gap)) {
        return e;
      }
    }
    throw StateError('no "$gap" sentence for $nounId');
  }

  Evaluation typed(Exercise e, String text, {int hints = 0}) =>
      evaluator.evaluate(e, TextAnswer(text, hintsUsed: hints), settings);

  group('article forms', () {
    for (final (kind, form) in [
      (ArticleKind.definite, 'den'),
      (ArticleKind.indefinite, 'einen'),
      (ArticleKind.negative, 'keinen'),
    ]) {
      test('Given a masculine object with $kind, then "$form"', () {
        expect(kind.accusative(Gender.masculine), form);
      });
    }

    test('Given a feminine, neuter or plural object, then the article does '
        'not change', () {
      for (final k in ArticleKind.values) {
        for (final g in <Gender?>[Gender.feminine, Gender.neuter, null]) {
          expect(k.accusative(g), k.nominative(g), reason: '$k $g');
        }
      }
    });

    test('Given a plural indefinite, then there is no article', () {
      expect(ArticleKind.indefinite.nominative(null), isNull);
    });

    test('Given a plural negative, then "keine"', () {
      expect(ArticleKind.negative.nominative(null), 'keine');
    });

    test('Given "Einen", then it is recognised as indefinite', () {
      expect(ArticleKind.ofForm('Einen'), ArticleKind.indefinite);
    });

    test('Given a dative article, then it is not recognised', () {
      expect(ArticleKind.ofForm('dem'), isNull);
    });
  });

  group('unlocking', () {
    final gender = {
      StudyCard.idFor('noun-mond', const GenderFacet()): CardState.review,
    };

    test('Given a noun without an accusative sentence, then it never gets '
        'an accusative facet', () {
      expect(
        unlocker.allFacets(noun('noun-kind')),
        isNot(contains(const AccusativeFacet())),
      );
    });

    test('Given a noun with an accusative sentence, then accusative is its '
        'last facet', () {
      expect(
        unlocker.allFacets(noun('noun-mond')).last,
        const AccusativeFacet(),
      );
    });

    test('Given the article card in Review but the guide unopened, then the '
        'accusative stays locked', () {
      final closed = UnlockContext(
        introducedItemIds: const {'noun-mond'},
        cardStates: gender,
      );
      expect(
        unlocker.unlockedFacets(noun('noun-mond'), closed),
        isNot(contains(const AccusativeFacet())),
      );
    });

    test('Given the article card in Review and the guide opened, then the '
        'accusative unlocks', () {
      final opened = UnlockContext(
        introducedItemIds: const {'noun-mond'},
        cardStates: gender,
        openedGuideTopicIds: const {accusativeTopicId},
      );
      expect(
        unlocker.unlockedFacets(noun('noun-mond'), opened),
        contains(const AccusativeFacet()),
      );
    });

    test('Given the guide opened but the article not yet in Review, then '
        'the accusative waits', () {
      const waiting = UnlockContext(
        introducedItemIds: {'noun-mond'},
        openedGuideTopicIds: {accusativeTopicId},
      );
      expect(
        unlocker.unlockedFacets(noun('noun-mond'), waiting),
        isNot(contains(const AccusativeFacet())),
      );
    });

    test('Given the topic\'s own session, then the accusative unlocks', () {
      const topic = UnlockContext(
        introducedItemIds: {'noun-mond'},
        activeTopicId: accusativeTopicId,
      );
      expect(
        unlocker.unlockedFacets(noun('noun-mond'), topic),
        contains(const AccusativeFacet()),
      );
    });
  });

  group('der Mond as a choice', () {
    AccusativeExercise mond() => exercise('noun-mond', choice: true);

    test('Given der Mond, then it is an accusative exercise', () {
      expect(mond().type, ExerciseType.accusative);
    });

    test('Given der Mond, then the options are every definite form', () {
      expect(mond().options, ['der', 'den', 'die', 'das']);
    });

    test('Given der Mond, then den is right', () {
      final e = mond();
      expect(e.options[e.correctIndex], 'den');
    });

    test('Given der Mond, then the gap is the article in the sentence', () {
      final e = mond();
      expect('${e.before}${e.answer}${e.after}', 'Ich sehe den Mond.');
    });

    test('Given der Mond, then the nominative phrase is "der Mond"', () {
      expect(mond().nominativePhrase, 'der Mond');
    });

    test('Given der Mond, then the rule says der → den and links the '
        'guide', () {
      final f = mond().feedback;
      expect(
        (f.ruleText, f.ruleTopicId),
        ('Masculine object: der → den.', accusativeTopicId),
      );
    });
  });

  group('traps', () {
    test('Given die Jacke, then the object article stays die', () {
      expect(exercise('noun-jacke').answer, 'die');
    });

    test('Given die Jacke, then the rule says die stays die', () {
      expect(
        exercise('noun-jacke').feedback.ruleText,
        'Feminine object: die stays die.',
      );
    });

    test('Given die Leute, then the nominative phrase is plural', () {
      expect(exercise('noun-leute').nominativePhrase, 'die Leute');
    });

    test('Given die Leute, then the rule says plural die stays die', () {
      expect(
        exercise('noun-leute').feedback.ruleText,
        'Plural object: die stays die.',
      );
    });
  });

  test('Given a noun without accusative sentences, then there is no E28', () {
    expect(grammar.accusative(null, noun('noun-kind'), ctx()), isNull);
  });

  group('grading', () {
    test('Given the right article alone, then Correct', () {
      final e = exercise('noun-computer', gap: 'einen');
      expect(typed(e, 'einen'), isA<Correct>());
    });

    test('Given the right article with the noun, then Correct', () {
      final e = exercise('noun-computer', gap: 'einen');
      expect(typed(e, ' Einen Computer '), isA<Correct>());
    });

    group('the subject form for a masculine object', () {
      Evaluation der() => typed(exercise('noun-mond'), 'der');

      test('Given der for den, then Wrong', () {
        expect(der(), isA<Wrong>());
      });

      test('Given der for den, then the reason names the case', () {
        expect(der().reason, 'Masculine object: der → den.');
      });

      test('Given der for den, then the expected phrase is shown', () {
        expect(der().expected, 'den Mond');
      });

      test('Given der for den, then the article card stays put', () {
        expect(der().bringForward, isEmpty);
      });
    });

    group('the masculine form on a trap', () {
      Evaluation den() => typed(exercise('noun-jacke'), 'den');

      test('Given den for die Jacke, then the reason says only masculine '
          'changes', () {
        expect(
          den().reason,
          'Only masculine changes: die Jacke stays die Jacke.',
        );
      });

      test('Given den for die Jacke, then the article card stays put', () {
        expect(den().bringForward, isEmpty);
      });
    });

    group('an article of another gender', () {
      Evaluation das() {
        final e = exercise('noun-mond', choice: true);
        return evaluator.evaluate(
          e,
          ChoiceAnswer(e.options.indexOf('das')),
          settings,
        );
      }

      test('Given das for der Mond, then Wrong', () {
        expect(das(), isA<Wrong>());
      });

      test('Given das for der Mond, then the reason starts with the right '
          'article', () {
        expect(das().reason, startsWith('der Mond.'));
      });

      test('Given das for der Mond, then the article card is brought '
          'forward', () {
        expect(das().bringForward, [const GenderFacet()]);
      });
    });

    test('Given a hint, then a right typed article is capped at Hard', () {
      expect(
        typed(exercise('noun-mond'), 'den', hints: 1).defaultRating,
        Rating.hard,
      );
    });

    test('Given no hint, then a right typed article is rated Good', () {
      expect(typed(exercise('noun-mond'), 'den').defaultRating, Rating.good);
    });
  });

  group('spot the error', () {
    test('Given the article card, then accusative entries never appear', () {
      for (var s = 0; s < 40; s++) {
        final e = grammar.spotError(
          _card('noun-mond', const GenderFacet()),
          noun('noun-mond'),
          ctx(s),
        ) as SpotErrorExercise;
        expect(e.entry.grammar, isNull, reason: 'seed $s');
      }
    });

    test('Given the accusative card, then only accusative entries '
        'appear', () {
      for (var s = 0; s < 40; s++) {
        final e = grammar.spotError(
          _card('noun-mond', const AccusativeFacet()),
          noun('noun-mond'),
          ctx(s),
        ) as SpotErrorExercise;
        expect(e.entry.grammar, ErrorGrammar.accusative, reason: 'seed $s');
      }
    });
  });

  group('ladder', () {
    test('Given a new accusative card, then it starts as a choice', () {
      final mond = noun('noun-mond');
      expect(
        ExercisePicker(c)
            .candidates(_card(mond.id, const AccusativeFacet()), mond),
        [const ExercisePlan(ExerciseType.accusative, choice: true)],
      );
    });

    test('Given a young accusative card, then it is typed or '
        'spot-the-error', () {
      final mond = noun('noun-mond');
      final young = _card(
        mond.id,
        const AccusativeFacet(),
        reps: 4,
        state: CardState.review,
        stability: 10,
      );
      expect(ExercisePicker(c).candidates(young, mond).map((p) => p.type), [
        ExerciseType.accusative,
        ExerciseType.spotError,
      ]);
    });
  });

  group('topic session', () {
    List<Exercise> extras(int seed) => [
      for (final e in const ExtrasBuilder().topicSpecific(
        accusativeTopicId,
        c,
        ctx(seed),
      ))
        (e as PracticeEntry).exercise,
    ];

    test('Given the accusative topic, then the session adds four practice '
        'sentences', () {
      for (var s = 0; s < 10; s++) {
        expect(extras(s), hasLength(ExtrasBuilder.accusativeCount));
      }
    });

    test('Given the accusative topic, then two practice nouns are '
        'masculine', () {
      for (var s = 0; s < 10; s++) {
        expect(
          extras(s)
              .whereType<AccusativeExercise>()
              .where((e) => e.noun.gender == Gender.masculine),
          hasLength(2),
        );
      }
    });

    test('Given the accusative topic, then one practice sentence is a '
        'pronoun', () {
      for (var s = 0; s < 10; s++) {
        expect(extras(s).whereType<AccusativePronounExercise>(), hasLength(1));
      }
    });

    test('Given the accusative topic, then two practice sentences are a '
        'choice', () {
      for (var s = 0; s < 10; s++) {
        expect(
          extras(s).where((e) => (e as AccusativeGap).choice),
          hasLength(2),
        );
      }
    });
  });

  group('pronouns', () {
    PronounItem pronoun(String id) => c.itemOf<PronounItem>(id)!;

    AccusativePronounExercise pron(String id, {bool choice = false}) =>
        grammar.accusative(
              _card(id, const AccusativeFacet()),
              pronoun(id),
              ctx(),
              choice: choice,
            )!
            as AccusativePronounExercise;

    test('Given a pronoun, then its accusative facet follows production', () {
      expect(unlocker.allFacets(pronoun('pron-ich')), [
        const ProduceFacet(),
        const AccusativeFacet(),
      ]);
    });

    test('Given the guide opened and production in Review, then the '
        'pronoun accusative unlocks', () {
      final ctx0 = UnlockContext(
        introducedItemIds: const {'pron-ich'},
        openedGuideTopicIds: const {accusativeTopicId},
        cardStates: {
          StudyCard.idFor('pron-ich', const ProduceFacet()): CardState.review,
        },
      );
      expect(
        unlocker.unlockedFacets(pronoun('pron-ich'), ctx0),
        contains(const AccusativeFacet()),
      );
    });

    group('ich as a choice', () {
      AccusativePronounExercise ich() => pron('pron-ich', choice: true);

      test('Given ich, then the gap is mich', () {
        expect(ich().answer, 'mich');
      });

      test('Given ich, then three options hold mich and ich', () {
        final o = ich().options;
        expect(o, allOf(hasLength(3), containsAll(['mich', 'ich'])));
      });

      test('Given ich, then the options are in alphabetical order', () {
        final o = ich().options;
        expect(
          o,
          [...o]..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase())),
        );
      });

      test('Given ich, then the gap sits in its sentence', () {
        final e = ich();
        expect('${e.before}${e.answer}${e.after}', e.sentence.de);
      });

      test('Given ich, then the hint is the subject form', () {
        expect(ich().hint, 'ich');
      });

      test('Given ich, then the rule says ich → mich', () {
        expect(ich().feedback.ruleText, 'Object pronoun: ich → mich.');
      });
    });

    test('Given "er" for ihn, then the reason is the pronoun rule', () {
      expect(typed(pron('pron-er'), 'er').reason, 'Object pronoun: er → ihn.');
    });

    test('Given "Ihn" with a capital, then Correct', () {
      expect(typed(pron('pron-er'), 'Ihn'), isA<Correct>());
    });

    test('Given es, then the rule says es stays es', () {
      expect(pron('pron-es').feedback.ruleText, 'Object pronoun: es stays es.');
    });

    group('formal Sie', () {
      test('Given sie in lower case, then Wrong', () {
        expect(typed(pron('pron-sie-formal'), 'sie'), isA<Wrong>());
      });

      test('Given sie in lower case, then the reason says why', () {
        expect(
          typed(pron('pron-sie-formal'), 'sie').reason,
          'Formal Sie keeps its capital: Sie.',
        );
      });

      test('Given Sie, then Correct', () {
        expect(typed(pron('pron-sie-formal'), 'Sie'), isA<Correct>());
      });
    });

    group('sie for she', () {
      test('Given capital Sie, then Wrong', () {
        expect(typed(pron('pron-sie-she'), 'Sie'), isA<Wrong>());
      });

      test('Given capital Sie, then the reason says Sie is the formal '
          'you', () {
        expect(
          typed(pron('pron-sie-she'), 'Sie').reason,
          'Capital Sie is the formal you; here it is sie.',
        );
      });
    });

    test('Given a pronoun accusative card, then it starts as a choice', () {
      final du = pronoun('pron-du');
      expect(
        ExercisePicker(c).candidates(_card(du.id, const AccusativeFacet()), du),
        [const ExercisePlan(ExerciseType.accusative, choice: true)],
      );
    });
  });
}
