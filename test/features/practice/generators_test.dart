import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/practice/domain/entities/answer.dart';
import 'package:stufe/features/practice/domain/entities/evaluation.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/entities/exercise_type.dart';
import 'package:stufe/features/practice/domain/evaluators/answer_evaluator.dart';
import 'package:stufe/features/practice/domain/generators/exercise_factory.dart';
import 'package:stufe/features/practice/domain/generators/gen_context.dart';
import 'package:stufe/features/practice/domain/services/exercise_picker.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

import '../../helpers/content_fixture.dart';

final _t0 = DateTime.utc(2026, 10, 1);

StudyCard card(String item, Facet facet, {int reps = 0}) => StudyCard(
  itemId: item,
  facet: facet,
  state: reps == 0 ? CardState.learning : CardState.review,
  due: _t0,
  createdAt: _t0,
  reps: reps,
);

/// Single generators on hand-picked items. The sweeps over every item are
/// in test/content/exercise_coverage_test.dart.
void main() {
  late Curriculum c;
  late ExerciseFactory factory;
  const evaluator = AnswerEvaluator();
  const settings = Settings();

  setUpAll(() async {
    c = await loadRealCurriculum();
    factory = ExerciseFactory(ExercisePicker(c));
  });

  GenContext ctx([int seed = 1]) => GenContext(curriculum: c, rng: Rng(seed));

  Exercise build(
    ExercisePlan plan,
    String itemId,
    Facet facet, [
    int seed = 1,
  ]) {
    final item = c.item(itemId)!;
    return factory.build(plan, card(itemId, facet), item, ctx(seed))!;
  }

  test('Given the same seed, then the same exercise is generated', () {
    Exercise make() => build(
      const ExercisePlan(ExerciseType.meaningChoice),
      'noun-kind',
      const MeaningFacet(),
      42,
    );
    expect(make(), make());
  });

  group('E02 multiple choice', () {
    MeaningChoiceExercise choice() => build(
      const ExercisePlan(ExerciseType.meaningChoice),
      'noun-kind',
      const MeaningFacet(),
    ) as MeaningChoiceExercise;

    List<String> reverseOptions() {
      final e = build(
        const ExercisePlan(ExerciseType.meaningChoice, reverse: true),
        'noun-kind',
        const ProductionFacet(),
      ) as MeaningChoiceExercise;
      return [for (final o in e.options) o.text];
    }

    test('Given reverse mode for a noun, then the answer carries its '
        'article', () {
      final e = build(
        const ExercisePlan(ExerciseType.meaningChoice, reverse: true),
        'noun-kind',
        const ProductionFacet(),
      ) as MeaningChoiceExercise;
      expect(e.options[e.correctIndex].text, 'das Kind');
    });

    test('Given reverse mode, then every option starts with an article', () {
      expect(
        reverseOptions().every((t) => RegExp(r'^(der|die|das) ').hasMatch(t)),
        isTrue,
      );
    });

    test('Given reverse mode, then the noun also appears with a wrong '
        'article', () {
      expect(reverseOptions().where((t) => t.endsWith(' Kind')), hasLength(2));
    });

    test('Given reverse mode, then the plural is a distractor', () {
      expect(reverseOptions(), contains('die Kinder'));
    });

    test('Given the right option, then Correct', () {
      final e = choice();
      expect(
        evaluator.evaluate(e, ChoiceAnswer(e.correctIndex), settings),
        isA<Correct>(),
      );
    });

    test('Given another option, then Wrong', () {
      final e = choice();
      expect(
        evaluator.evaluate(e, ChoiceAnswer((e.correctIndex + 1) % 4), settings),
        isA<Wrong>(),
      );
    });
  });

  group('E09 letter names', () {
    test('Given a wrong pick, then the reason is the rule text with IPA, so '
        'the feedback panel shows the hint once', () {
      final e = build(
        const ExercisePlan(ExerciseType.letterName, choice: true),
        'letter-a',
        const LetterNameFacet(),
      ) as LetterNameExercise;
      final r = evaluator.evaluate(
        e,
        ChoiceAnswer((e.correctIndex + 1) % e.options.length),
        settings,
      );
      expect(r, isA<Wrong>());
      expect(r.reason, e.feedback.ruleText);
      expect(r.reason, contains('['));
    });
  });

  group('E05 plural feedback', () {
    PluralExercise buch() => build(
      const ExercisePlan(ExerciseType.plural),
      'noun-buch',
      const PluralFacet(),
    ) as PluralExercise;

    test('Given das Buch, then the feedback names the ¨-er pattern', () {
      expect(buch().feedback.note, contains('¨-er'));
    });

    test('Given das Buch, then the feedback lists related nouns', () {
      expect(buch().feedback.related, isNotEmpty);
    });
  });

  test('Given a form facet, then the verb cloze gaps that person with the '
      'infinitive as hint', () {
    final e = build(
      const ExercisePlan(ExerciseType.cloze),
      'verb-lesen',
      const FormFacet(Person.du),
    ) as ClozeExercise;
    expect(
      (e.person, e.answer.toLowerCase(), e.hint),
      (Person.du, 'liest', '(lesen)'),
    );
  });

  group('E03 typed production', () {
    TypedProductionExercise kind() => build(
      const ExercisePlan(ExerciseType.typedProduction),
      'noun-kind',
      const ProductionFacet(),
    ) as TypedProductionExercise;

    test('Given a noun, then the answer is article + noun', () {
      expect(kind().accepted, ['das Kind']);
    });

    test('Given a noun, then the hint mask shows first letters', () {
      expect(kind().hintMask, 'd__ K___');
    });

    test('Given a right answer after a hint, then Correct', () {
      final r = evaluator.evaluate(
        kind(),
        const TextAnswer('das Kind', hintsUsed: 1),
        settings,
      );
      expect(r, isA<Correct>());
    });

    test('Given a right answer after a hint, then it is rated Hard', () {
      final r = evaluator.evaluate(
        kind(),
        const TextAnswer('das Kind', hintsUsed: 1),
        settings,
      );
      expect(r.defaultRating, Rating.hard);
    });
  });

  group('ladder', () {
    test('Given a new noun meaning card, then it starts with E02', () {
      final noun = c.item('noun-kind')!;
      final plans = ExercisePicker(c)
          .candidates(card(noun.id, const MeaningFacet()), noun);
      expect(plans.first.type, ExerciseType.meaningChoice);
    });

    test('Given a meaning card at learning step 2, then E01', () {
      final noun = c.item('noun-kind')!;
      final learning = card(
        noun.id,
        const MeaningFacet(),
        reps: 1,
      ).copyWith(state: CardState.learning);
      expect(
        ExercisePicker(c).candidates(learning, noun).first.type,
        ExerciseType.flashcard,
      );
    });
  });
}
