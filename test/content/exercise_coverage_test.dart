import 'package:flutter_test/flutter_test.dart' hide Evaluation;
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/practice/domain/entities/answer.dart';
import 'package:stufe/features/practice/domain/entities/evaluation.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/entities/exercise_type.dart';
import 'package:stufe/features/practice/domain/entities/session_entry.dart';
import 'package:stufe/features/practice/domain/evaluators/answer_evaluator.dart';
import 'package:stufe/features/practice/domain/generators/exercise_factory.dart';
import 'package:stufe/features/practice/domain/generators/gen_context.dart';
import 'package:stufe/features/practice/domain/services/auto_answer.dart';
import 'package:stufe/features/practice/domain/services/distractor_service.dart';
import 'package:stufe/features/practice/domain/services/exercise_picker.dart';
import 'package:stufe/features/practice/domain/services/extras_builder.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/services/facet_unlocker.dart';

import '../helpers/content_fixture.dart';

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

/// Every content item through the exercise generators: run after any
/// content change. These sweep the whole course, so they live here and not
/// with the generator unit tests.
void main() {
  late Curriculum c;
  late ExerciseFactory factory;
  const evaluator = AnswerEvaluator();
  const settings = Settings();
  const stages = [
    (reps: 0, stability: null),
    (reps: 1, stability: 2.0),
    (reps: 5, stability: 10.0),
    (reps: 9, stability: 40.0),
  ];

  setUpAll(() async {
    c = await loadRealCurriculum();
    factory = ExerciseFactory(ExercisePicker(c));
  });

  GenContext ctx([int seed = 1]) => GenContext(curriculum: c, rng: Rng(seed));
  Evaluation grade(Exercise e, Answer a) => evaluator.evaluate(e, a, settings);

  Exercise build(
    ExercisePlan plan,
    String itemId,
    Facet facet, [
    int seed = 1,
  ]) {
    final item = c.item(itemId)!;
    return factory.build(plan, card(itemId, facet), item, ctx(seed))!;
  }

  test('Given every schedulable card at every stage, then an exercise can '
      'always be generated', () {
    const unlocker = FacetUnlocker();
    for (final item in c.schedulableItems) {
      for (final facet in unlocker.allFacets(item)) {
        for (final s in stages) {
          final cd = card(item.id, facet, reps: s.reps, stability: s.stability);
          final e = factory.forCard(cd, item, ctx());
          expect(e.itemId, item.id);
        }
      }
    }
  });

  test('Given every card, stage and ladder plan, then the right answer is '
      'Correct and a wrong one is not; every M5 type occurs', () {
    final unlocker = FacetUnlocker(accusativeItemIds: c.accusativeItemIds);
    final picker = ExercisePicker(c);
    final seen = <ExerciseType>{};
    var seed = 0;
    for (final item in c.schedulableItems) {
      for (final facet in unlocker.allFacets(item)) {
        for (final s in stages) {
          final cd = card(item.id, facet, reps: s.reps, stability: s.stability);
          for (final plan in picker.candidates(cd, item)) {
            final e = factory.build(plan, cd, item, ctx(seed++));
            if (e == null) {
              continue;
            }
            seen.add(e.type);
            final right = grade(e, correctAnswerFor(e));
            expect(
              right,
              isA<Correct>(),
              reason: '${e.type.code} ${item.id} ${facet.key}: $right',
            );
            final wrong = grade(e, wrongAnswerFor(e));
            expect(
              wrong,
              isNot(isA<Correct>()),
              reason: '${e.type.code} ${item.id} ${facet.key}',
            );
          }
        }
      }
    }
    expect(
      seen,
      containsAll([
        ExerciseType.genderRule,
        ExerciseType.conjugationGrid,
        ExerciseType.quickConjugate,
        ExerciseType.verbGroupSort,
        ExerciseType.spotError,
        ExerciseType.pronounSwap,
        ExerciseType.whoCouldItBe,
        ExerciseType.register,
        ExerciseType.sequence,
        ExerciseType.compass,
        ExerciseType.capitalisation,
        ExerciseType.nominalise,
        ExerciseType.animalFamily,
        ExerciseType.countryChunk,
        ExerciseType.translate,
        ExerciseType.accusative,
        ExerciseType.perfekt,
      ]),
    );
  });

  test('Given every topic, then its ungraded extras grade the right answer '
      'Correct and a wrong one not', () {
    const extras = ExtrasBuilder();
    for (final t in c.topics) {
      for (final entry in extras.topicSpecific(t.id, c, ctx(3))) {
        final e = (entry as PracticeEntry).exercise;
        expect(e.graded, isFalse);
        expect(grade(e, correctAnswerFor(e)), isA<Correct>());
        expect(grade(e, wrongAnswerFor(e)), isNot(isA<Correct>()));
      }
    }
  });

  test('Given every course noun, verb and word, then E02 options are 4 '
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

  test('Given every noun with a practised plural, then E05 choice '
      'distractors are distinct and never a real form', () {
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

  test('Given every noun, then an E07 gap is a sentence-initial nominative '
      'phrase or the bare noun, and nouns without gaps get no cloze', () {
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
}
