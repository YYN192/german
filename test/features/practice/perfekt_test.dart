import 'package:flutter_test/flutter_test.dart' hide Evaluation;
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/content/domain/entities/banks.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/content/domain/services/perfekt_rules.dart';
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
  const unlocker = FacetUnlocker();
  const evaluator = AnswerEvaluator();
  const settings = Settings();

  setUpAll(() async {
    c = await loadRealCurriculum();
  });

  GenContext ctx([int seed = 1]) => GenContext(curriculum: c, rng: Rng(seed));
  Verb verb(String id) => c.itemOf<Verb>(id)!;

  PerfektExercise exercise(String id, Person p, {bool choice = false}) =>
      grammar.perfekt(
            _card(id, const PerfektFacet()),
            verb(id),
            ctx(),
            choice: choice,
            person: p,
          )!
          as PerfektExercise;

  Evaluation grid(PerfektExercise e, String aux, String participle) =>
      evaluator.evaluate(e, GridAnswer([aux, participle]), settings);

  group('participle rule', () {
    for (final (id, matcher) in <(String, Matcher)>[
      ('verb-lernen', contains('ge- + stem + -t')),
      ('verb-bilden', contains('-et')),
      ('verb-sammeln', contains('ge- + stem + -t')),
      ('verb-vergessen', startsWith('No ge-')),
      ('verb-erzaehlen', startsWith('No ge-')),
      ('verb-kennen', startsWith('Mixed verb')),
      ('verb-lesen', startsWith('Strong verb')),
    ]) {
      test('Given $id, then the Partizip II rule says how it is built', () {
        expect(participleRule(verb(id)), matcher);
      });
    }
  });

  group('auxiliary rule', () {
    for (final (id, matcher) in <(String, Matcher)>[
      ('verb-kommen', contains('sein')),
      ('verb-sein', equals('sein takes sein itself.')),
      ('verb-lesen', contains('haben')),
    ]) {
      test('Given $id, then the rule names its auxiliary', () {
        expect(auxiliaryRule(verb(id)), matcher);
      });
    }
  });

  group('unlocking', () {
    final table = {
      StudyCard.idFor('verb-lesen', const ConjugationFacet()): CardState.review,
    };
    UnlockContext at({Set<String> guides = const {}}) => UnlockContext(
      introducedItemIds: const {'verb-lesen'},
      cardStates: table,
      openedGuideTopicIds: guides,
    );

    test('Given a verb without principal parts, then it has no Perfekt '
        'facet', () {
      expect(
        unlocker.allFacets(verb('verb-stehen')),
        isNot(contains(const PerfektFacet())),
      );
    });

    test('Given a verb with principal parts, then Perfekt is its last '
        'facet', () {
      expect(unlocker.allFacets(verb('verb-lesen')).last, const PerfektFacet());
    });

    test('Given the present table in Review but the guide unopened, then '
        'the Perfekt waits', () {
      expect(
        unlocker.unlockedFacets(verb('verb-lesen'), at()),
        isNot(contains(const PerfektFacet())),
      );
    });

    test('Given the present table in Review and the guide opened, then the '
        'Perfekt unlocks', () {
      expect(
        unlocker.unlockedFacets(
          verb('verb-lesen'),
          at(guides: {perfektTopicId}),
        ),
        contains(const PerfektFacet()),
      );
    });

    test('Given the Perfekt topic session, then it unlocks straight away', () {
      const fresh = UnlockContext(
        introducedItemIds: {'verb-lesen'},
        activeTopicId: perfektTopicId,
      );
      expect(
        unlocker.unlockedFacets(verb('verb-lesen'), fresh),
        contains(const PerfektFacet()),
      );
    });
  });

  group('kommen for du as a choice', () {
    PerfektExercise kommen() =>
        exercise('verb-kommen', Person.du, choice: true);

    test('Given kommen, then it is a Perfekt exercise', () {
      expect(kommen().type, ExerciseType.perfekt);
    });

    test('Given kommen for du, then the choice is hast or bist', () {
      expect(kommen().options, ['hast', 'bist']);
    });

    test('Given kommen for du, then bist is right (the sein table)', () {
      final e = kommen();
      expect(e.options[e.correctIndex], 'bist');
    });

    test('Given kommen for du, then the answer phrase is "du bist '
        'gekommen"', () {
      expect(kommen().answerPhrase, 'du bist gekommen');
    });

    test('Given kommen for du, then the feedback speaks the phrase and '
        'links the Perfekt guide', () {
      final f = kommen().feedback;
      expect((f.speak, f.ruleTopicId), ('du bist gekommen', perfektTopicId));
    });
  });

  group('grading', () {
    PerfektExercise wirLesen() => exercise('verb-lesen', Person.wir);

    test('Given both parts right, then Correct', () {
      expect(grid(wirLesen(), 'haben', 'gelesen'), isA<Correct>());
    });

    test('Given the auxiliary with spaces and a capital, then Correct', () {
      expect(grid(wirLesen(), ' Haben ', 'gelesen'), isA<Correct>());
    });

    test('Given a typo in the Partizip II, then Almost', () {
      expect(grid(wirLesen(), 'haben', 'gelesn'), isA<Almost>());
    });

    test('Given a typo in the Partizip II, then only that part is almost', () {
      expect(grid(wirLesen(), 'haben', 'gelesn').parts.map((p) => p.verdict), [
        PartVerdict.correct,
        PartVerdict.almost,
      ]);
    });

    group('the wrong auxiliary', () {
      Evaluation habeGefahren() =>
          grid(exercise('verb-fahren', Person.ich), 'habe', 'gefahren');

      test('Given habe for fahren, then Wrong', () {
        expect(habeGefahren(), isA<Wrong>());
      });

      test('Given habe for fahren, then the reason is the auxiliary rule', () {
        expect(
          habeGefahren().reason,
          'fahren takes sein: movement to a place.',
        );
      });

      test('Given habe for fahren, then the expected answer is shown', () {
        expect(habeGefahren().expected, 'ich bin gefahren');
      });
    });

    group('a regular-looking participle for a strong verb', () {
      Evaluation gesprecht() =>
          grid(exercise('verb-sprechen', Person.erSieEs), 'hat', 'gesprecht');

      test('Given "gesprecht", then Wrong', () {
        expect(gesprecht(), isA<Wrong>());
      });

      test('Given "gesprecht", then the reason explains the Partizip II', () {
        expect(gesprecht().reason, 'Strong verb: it ends in -en: gesprochen.');
      });
    });
  });

  group('spot the error', () {
    test('Given the Perfekt card, then only Perfekt entries appear', () {
      for (var s = 0; s < 30; s++) {
        final e = grammar.spotError(
          _card('verb-fahren', const PerfektFacet()),
          verb('verb-fahren'),
          ctx(s),
        ) as SpotErrorExercise;
        expect(e.entry.grammar, ErrorGrammar.perfekt, reason: 'seed $s');
      }
    });

    test('Given a present-tense card, then Perfekt entries never appear', () {
      for (var s = 0; s < 30; s++) {
        final e = grammar.spotError(
          _card('verb-fahren', const ConjugationFacet()),
          verb('verb-fahren'),
          ctx(s),
        ) as SpotErrorExercise?;
        expect(
          e?.entry.grammar,
          isNot(ErrorGrammar.perfekt),
          reason: 'seed $s',
        );
      }
    });
  });

  group('ladder', () {
    test('Given a new Perfekt card, then it starts with haben or sein as a '
        'choice', () {
      final lesen = verb('verb-lesen');
      expect(
        ExercisePicker(c)
            .candidates(_card(lesen.id, const PerfektFacet()), lesen),
        [const ExercisePlan(ExerciseType.perfekt, choice: true)],
      );
    });

    test('Given a young Perfekt card, then it is typed or '
        'spot-the-error', () {
      final lesen = verb('verb-lesen');
      final young = _card(
        lesen.id,
        const PerfektFacet(),
        reps: 4,
        state: CardState.review,
        stability: 10,
      );
      expect(ExercisePicker(c).candidates(young, lesen).map((p) => p.type), [
        ExerciseType.perfekt,
        ExerciseType.spotError,
      ]);
    });
  });

  group('topic session', () {
    List<PerfektExercise> extras(int seed) => [
      for (final e in const ExtrasBuilder().topicSpecific(
        perfektTopicId,
        c,
        ctx(seed),
      ))
        (e as PracticeEntry).exercise as PerfektExercise,
    ];

    test('Given the Perfekt topic, then the session adds four practice '
        'verbs', () {
      for (var s = 0; s < 10; s++) {
        expect(extras(s), hasLength(ExtrasBuilder.perfektCount));
      }
    });

    test('Given the Perfekt topic, then one practice verb takes sein', () {
      for (var s = 0; s < 10; s++) {
        expect(extras(s).where((e) => e.takesSein), hasLength(1));
      }
    });

    test('Given the Perfekt topic, then two practice verbs are a choice', () {
      for (var s = 0; s < 10; s++) {
        expect(extras(s).where((e) => e.choice), hasLength(2));
      }
    });
  });
}
