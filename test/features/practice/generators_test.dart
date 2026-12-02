import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/practice/domain/entities/answer.dart';
import 'package:stufe/features/practice/domain/entities/evaluation.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/entities/exercise_type.dart';
import 'package:stufe/features/practice/domain/evaluators/answer_evaluator.dart';
import 'package:stufe/features/practice/domain/generators/exercise_factory.dart';
import 'package:stufe/features/practice/domain/generators/gen_context.dart';
import 'package:stufe/features/practice/domain/services/distractor_service.dart';
import 'package:stufe/features/practice/domain/services/exercise_picker.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/services/facet_unlocker.dart';

import '../../helpers/content_fixture.dart';

final _t0 = DateTime.utc(2026, 10, 1);

StudyCard card(String item, Facet facet, {int reps = 0, double? stability}) =>
    StudyCard(
      itemId: item,
      facet: facet,
      state: reps == 0 ? CardState.learning : CardState.review,
      due: _t0,
      createdAt: _t0,
      reps: reps,
      stability: stability,
    );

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

  group('determinism', () {
    test('Given the same seed, then the same exercise is generated', () {
      final a = build(
        const ExercisePlan(ExerciseType.meaningChoice),
        'noun-kind',
        const MeaningFacet(),
        42,
      );
      final b = build(
        const ExercisePlan(ExerciseType.meaningChoice),
        'noun-kind',
        const MeaningFacet(),
        42,
      );
      expect(a, b);
    });
  });

  group('E02 multiple choice', () {
    test('Given every course noun, verb and word, then options are 4 '
        'distinct, include the answer once and share no English with it', () {
      final items = c.schedulableItems.where(
        (i) => (i is Noun && !i.genderOnly) || i is Verb || i is Word,
      );
      for (final item in items) {
        final e = build(
          const ExercisePlan(ExerciseType.meaningChoice),
          item.id,
          const MeaningFacet(),
        ) as MeaningChoiceExercise;
        final texts = e.options.map((o) => o.text).toList();
        expect(texts.toSet().length, texts.length, reason: item.id);
        expect(texts.length, 4, reason: item.id);
        expect(texts[e.correctIndex], item.english, reason: item.id);
        for (var i = 0; i < texts.length; i++) {
          if (i == e.correctIndex) {
            continue;
          }
          final other = c.items.firstWhere(
            (x) => x.english == texts[i] && x.runtimeType == item.runtimeType,
          );
          expect(englishOverlaps(other, item), isFalse, reason: item.id);
        }
      }
    });

    test('Given reverse mode for a noun, then options carry articles and '
        'include the noun with a wrong article', () {
      final e = build(
        const ExercisePlan(ExerciseType.meaningChoice, reverse: true),
        'noun-kind',
        const ProductionFacet(),
      ) as MeaningChoiceExercise;
      final texts = e.options.map((o) => o.text).toList();
      expect(texts[e.correctIndex], 'das Kind');
      expect(texts.where((t) => t.endsWith(' Kind')).length, 2);
      expect(texts, contains('die Kinder'));
      expect(
        texts.every((t) => RegExp(r'^(der|die|das) ').hasMatch(t)),
        isTrue,
      );
    });

    test('Given the right option, then correct; otherwise not quite', () {
      final e = build(
        const ExercisePlan(ExerciseType.meaningChoice),
        'noun-kind',
        const MeaningFacet(),
      ) as MeaningChoiceExercise;
      expect(
        evaluator.evaluate(e, ChoiceAnswer(e.correctIndex), settings),
        isA<Correct>(),
      );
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

  group('E05 plural', () {
    test('Given the choice variant, then distractors are other patterns and '
        'never a real form', () {
      for (final noun in c.itemsOfType<Noun>().where(
        (n) => n.hasPractisedPlural,
      )) {
        final e = build(
          const ExercisePlan(ExerciseType.plural, choice: true),
          noun.id,
          const PluralFacet(),
        ) as PluralExercise;
        if (!e.isChoice) {
          continue;
        }
        expect(e.options[e.correctIndex], noun.plural);
        for (var i = 0; i < e.options.length; i++) {
          if (i != e.correctIndex) {
            expect(
              noun.allPlurals,
              isNot(contains(e.options[i])),
              reason: noun.id,
            );
          }
        }
        expect(e.options.toSet().length, e.options.length, reason: noun.id);
      }
    });

    test('Given the plural feedback, then it names the pattern and related '
        'nouns', () {
      final e = build(
        const ExercisePlan(ExerciseType.plural),
        'noun-buch',
        const PluralFacet(),
      ) as PluralExercise;
      expect(e.feedback.note, contains('¨-er'));
      expect(e.feedback.related, isNotEmpty);
    });
  });

  group('E07 cloze', () {
    test('Given every noun with cloze gaps, then the gap is a nominative '
        'phrase at the sentence start or the bare noun', () {
      for (final noun in c.itemsOfType<Noun>()) {
        if (noun.examples.every((e) => e.clozeGaps.isEmpty)) {
          expect(
            factory.build(
              const ExercisePlan(ExerciseType.cloze),
              card(noun.id, const ProductionFacet()),
              noun,
              ctx(),
            ),
            isNull,
            reason: 'no unfair cloze for ${noun.id}',
          );
          continue;
        }
        for (var seed = 0; seed < 4; seed++) {
          final e = build(
            const ExercisePlan(ExerciseType.cloze),
            noun.id,
            const ProductionFacet(),
            seed,
          ) as ClozeExercise;
          expect(e.fullSentence, contains(e.answer));
          if (e.shape == ClozeShape.nounPhrase) {
            expect(e.before, isEmpty, reason: 'sentence-initial ${noun.id}');
            expect(
              RegExp('^(Der|Die|Das) ').hasMatch(e.answer),
              isTrue,
              reason: e.answer,
            );
          }
          expect(
            evaluator.evaluate(e, TextAnswer(e.answer), settings),
            isA<Correct>(),
          );
        }
      }
    });

    test('Given a form facet, then the verb cloze gaps that person', () {
      final e = build(
        const ExercisePlan(ExerciseType.cloze),
        'verb-lesen',
        const FormFacet(Person.du),
      ) as ClozeExercise;
      expect(e.person, Person.du);
      expect(e.answer.toLowerCase(), 'liest');
      expect(e.hint, '(lesen)');
    });
  });

  group('E03 typed production', () {
    test('Given a noun, then the answer is article + noun and the hint mask '
        'shows first letters', () {
      final e = build(
        const ExercisePlan(ExerciseType.typedProduction),
        'noun-kind',
        const ProductionFacet(),
      ) as TypedProductionExercise;
      expect(e.accepted, ['das Kind']);
      expect(e.hintMask, 'd__ K___');
      final r = evaluator.evaluate(
        e,
        const TextAnswer('das Kind', hintsUsed: 1),
        settings,
      );
      expect(r, isA<Correct>());
      expect(r.defaultRating, Rating.hard);
    });
  });

  group('ladder', () {
    test('Given every schedulable card at every stage, then an exercise can '
        'always be generated', () {
      const unlocker = FacetUnlocker();
      final stages = [
        (reps: 0, stability: null),
        (reps: 1, stability: 2.0),
        (reps: 5, stability: 10.0),
        (reps: 9, stability: 40.0),
      ];
      for (final item in c.schedulableItems) {
        for (final facet in unlocker.allFacets(item)) {
          for (final s in stages) {
            final cd = card(
              item.id,
              facet,
              reps: s.reps,
              stability: s.stability,
            );
            final e = factory.forCard(cd, item, ctx());
            expect(e.itemId, item.id);
          }
        }
      }
    });

    test(
      'Given a new noun meaning card, then E02; at learning step 2, E01',
      () {
        final picker = ExercisePicker(c);
        final noun = c.item('noun-kind')!;
        expect(
          picker
              .candidates(card(noun.id, const MeaningFacet()), noun)
              .first
              .type,
          ExerciseType.meaningChoice,
        );
        final learning = card(
          noun.id,
          const MeaningFacet(),
          reps: 1,
        ).copyWith(state: CardState.learning);
        expect(
          picker.candidates(learning, noun).first.type,
          ExerciseType.flashcard,
        );
      },
    );
  });
}
