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

  group('rules', () {
    test(
      'Given the verbs, then the Partizip II rule names how it is built',
      () {
        expect(
          participleRule(verb('verb-lernen')),
          contains('ge- + stem + -t'),
        );
        expect(participleRule(verb('verb-bilden')), contains('-et'));
        expect(
          participleRule(verb('verb-sammeln')),
          contains('ge- + stem + -t'),
        );
        expect(participleRule(verb('verb-vergessen')), startsWith('No ge-'));
        expect(participleRule(verb('verb-erzaehlen')), startsWith('No ge-'));
        expect(participleRule(verb('verb-kennen')), startsWith('Mixed verb'));
        expect(participleRule(verb('verb-lesen')), startsWith('Strong verb'));
        expect(auxiliaryRule(verb('verb-kommen')), contains('sein'));
        expect(auxiliaryRule(verb('verb-sein')), 'sein takes sein itself.');
        expect(auxiliaryRule(verb('verb-lesen')), contains('haben'));
      },
    );
  });

  group('unlocking', () {
    test('Given a verb without principal parts, then it has no Perfekt '
        'facet; a verb with them has it last', () {
      expect(
        unlocker.allFacets(verb('verb-stehen')),
        isNot(contains(const PerfektFacet())),
      );
      expect(unlocker.allFacets(verb('verb-lesen')).last, const PerfektFacet());
    });

    test('Given the present table in Review, then the Perfekt waits for '
        'its guide; the topic session unlocks it straight away', () {
      final lesen = verb('verb-lesen');
      final table = {
        StudyCard.idFor(lesen.id, const ConjugationFacet()): CardState.review,
      };
      UnlockContext at({Set<String> guides = const {}, String? topic}) =>
          UnlockContext(
            introducedItemIds: {lesen.id},
            cardStates: table,
            openedGuideTopicIds: guides,
            activeTopicId: topic,
          );
      expect(
        unlocker.unlockedFacets(lesen, at()),
        isNot(contains(const PerfektFacet())),
      );
      expect(
        unlocker.unlockedFacets(lesen, at(guides: {perfektTopicId})),
        contains(const PerfektFacet()),
      );
      final fresh = UnlockContext(
        introducedItemIds: {lesen.id},
        activeTopicId: perfektTopicId,
      );
      expect(
        unlocker.unlockedFacets(lesen, fresh),
        contains(const PerfektFacet()),
      );
    });
  });

  group('generation and grading', () {
    test('Given kommen for du, then the auxiliary comes from the sein table '
        'and the choice is hast or bist', () {
      final e = exercise('verb-kommen', Person.du, choice: true);
      expect(e.type, ExerciseType.perfekt);
      expect(e.options, ['hast', 'bist']);
      expect(e.options[e.correctIndex], 'bist');
      expect(e.answerPhrase, 'du bist gekommen');
      expect(e.feedback.speak, 'du bist gekommen');
      expect(e.feedback.ruleTopicId, perfektTopicId);
    });

    test('Given both parts right, then Correct; a typo in the Partizip II '
        'is Almost', () {
      final e = exercise('verb-lesen', Person.wir);
      expect(grid(e, 'haben', 'gelesen'), isA<Correct>());
      expect(grid(e, ' Haben ', 'gelesen'), isA<Correct>());
      final typo = grid(e, 'haben', 'gelesn');
      expect(typo, isA<Almost>());
      expect(typo.parts.map((p) => p.verdict), [
        PartVerdict.correct,
        PartVerdict.almost,
      ]);
    });

    test(
      'Given the wrong auxiliary, then the reason is the auxiliary rule',
      () {
        final e = exercise('verb-fahren', Person.ich);
        final r = grid(e, 'habe', 'gefahren');
        expect(r, isA<Wrong>());
        expect(r.reason, 'fahren takes sein: movement to a place.');
        expect(r.expected, 'ich bin gefahren');
      },
    );

    test('Given a regular-looking participle for a strong verb, then the '
        'reason explains the Partizip II', () {
      final e = exercise('verb-sprechen', Person.erSieEs);
      final r = grid(e, 'hat', 'gesprecht');
      expect(r, isA<Wrong>());
      expect(r.reason, 'Strong verb: it ends in -en: gesprochen.');
    });
  });

  group('spot the error, ladder and topic session', () {
    test('Given the Perfekt card, then only Perfekt entries appear; the '
        'present-tense cards never see them', () {
      for (var s = 0; s < 30; s++) {
        final perfekt = grammar.spotError(
          _card('verb-fahren', const PerfektFacet()),
          verb('verb-fahren'),
          ctx(s),
        ) as SpotErrorExercise;
        expect(perfekt.entry.grammar, ErrorGrammar.perfekt);
        final present = grammar.spotError(
          _card('verb-fahren', const ConjugationFacet()),
          verb('verb-fahren'),
          ctx(s),
        );
        expect(
          (present as SpotErrorExercise?)?.entry.grammar,
          isNot(ErrorGrammar.perfekt),
        );
      }
    });

    test('Given a new Perfekt card, then it starts with haben or sein; a '
        'young one is typed or spot-the-error', () {
      final picker = ExercisePicker(c);
      final lesen = verb('verb-lesen');
      expect(picker.candidates(_card(lesen.id, const PerfektFacet()), lesen), [
        const ExercisePlan(ExerciseType.perfekt, choice: true),
      ]);
      final young = _card(
        lesen.id,
        const PerfektFacet(),
        reps: 4,
        state: CardState.review,
        stability: 10,
      );
      expect(picker.candidates(young, lesen).map((p) => p.type), [
        ExerciseType.perfekt,
        ExerciseType.spotError,
      ]);
    });

    test('Given the Perfekt topic, then the session adds four practice '
        'verbs, one of them with sein, two as a choice', () {
      for (var s = 0; s < 10; s++) {
        final exercises = [
          for (final e in const ExtrasBuilder().topicSpecific(
            perfektTopicId,
            c,
            ctx(s),
          ))
            (e as PracticeEntry).exercise,
        ].cast<PerfektExercise>();
        expect(exercises, hasLength(ExtrasBuilder.perfektCount));
        expect(exercises.where((e) => e.takesSein), hasLength(1));
        expect(exercises.where((e) => e.choice), hasLength(2));
      }
    });
  });
}
