// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' hide Evaluation;
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/content/presentation/widgets/verb_form_text.dart';
import 'package:stufe/features/practice/domain/entities/answer.dart';
import 'package:stufe/features/practice/domain/entities/evaluation.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/evaluators/answer_evaluator.dart';
import 'package:stufe/features/practice/domain/generators/gen_context.dart';
import 'package:stufe/features/practice/domain/generators/grammar_generators.dart'
    as grammar;
import 'package:stufe/features/practice/domain/services/auto_answer.dart';
import 'package:stufe/features/practice/presentation/exercises/common.dart';
import 'package:stufe/features/practice/presentation/exercises/exercise_view.dart';
import 'package:stufe/features/practice/presentation/exercises/sentence_exercises.dart';
import 'package:stufe/features/practice/presentation/exercises/vocabulary_exercises.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

import '../../helpers/content_fixture.dart';
import '../../helpers/widget_harness.dart';

StudyCard _card(String item, Facet facet) => StudyCard(
  itemId: item,
  facet: facet,
  state: CardState.learning,
  due: DateTime.utc(2026),
  createdAt: DateTime.utc(2026),
);

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump();
}

Future<void> _type(WidgetTester tester, int field, String text) async {
  final f = find.byType(TextField).at(field);
  await tester.ensureVisible(f);
  await tester.enterText(f, text);
  await tester.pump();
}

Future<void> _check(WidgetTester tester) => _tap(tester, find.text('Check'));

/// Performs the correct interaction for a grammar exercise through the UI.
Future<void> answerThroughUi(WidgetTester tester, Exercise e) async {
  final answer = correctAnswerFor(e);
  switch ((e, answer)) {
    case (GenderRuleExercise(), ChoiceAnswer(:final index)):
      await _tap(tester, find.byType(ArticleButton).at(index));
    case (final VerbGroupSortExercise x, GroupSortAnswer(:final form)):
      await _tap(tester, find.byType(ChoiceButton).at(x.correctGroup));
      await _type(tester, 0, form);
      await _check(tester);
    case (final SpotErrorExercise x, SpotErrorAnswer(:final correction)):
      if (x.wrongIndex == null) {
        await _tap(tester, find.text('All correct'));
      } else {
        await _tap(tester, find.byType(ChoiceChip).at(x.wrongIndex!));
        await _type(tester, 0, correction);
        await _check(tester);
      }
    case (final CompassExercise x, ChoiceAnswer()):
      await _tap(
        tester,
        find.bySemanticsLabel(CompassView.directions[x.target]),
      );
    case (_, ChoiceAnswer(:final index)):
      await _tap(tester, find.byType(ChoiceButton).at(index));
    case (_, TextAnswer(:final text)):
      await _type(tester, 0, text);
      await _check(tester);
    case (_, GridAnswer(:final cells)):
      for (final (i, cell) in cells.indexed) {
        await _type(tester, i, cell);
      }
      await _check(tester);
    case (_, MultiChoiceAnswer(:final indices)):
      for (final i in indices) {
        await _tap(tester, find.byType(FilterChip).at(i));
      }
      await _check(tester);
    case (final SequenceOrderExercise x, OrderAnswer()):
      // Selection sort with the ↑ buttons.
      final order = [...x.shuffled];
      for (var target = 0; target < order.length; target++) {
        var at = order.indexOf(target);
        while (at > target) {
          await _tap(tester, find.byTooltip('Move up').at(at));
          order.insert(at - 1, order.removeAt(at));
          at--;
        }
      }
      await _check(tester);
    case (SentenceBuilderExercise(), OrderAnswer(:final order)):
      for (final i in order) {
        await _tap(tester, find.byKey(ValueKey('tile-$i')));
      }
      await _check(tester);
    default:
      fail('no UI interaction for ${e.type.code} / ${answer.runtimeType}');
  }
  await tester.pumpAndSettle();
}

void main() {
  late Curriculum c;

  setUpAll(() async {
    c = await loadRealCurriculum();
  });

  GenContext ctx(int seed) => GenContext(curriculum: c, rng: Rng(seed));

  Exercise gen(
    Exercise? Function(StudyCard?, ContentItem, GenContext) f,
    String id,
    Facet facet, {
    int seed = 1,
    bool Function(Exercise e)? where,
  }) {
    for (var s = seed; s < seed + 50; s++) {
      final e = f(_card(id, facet), c.item(id)!, ctx(s));
      if (e != null && (where == null || where(e))) {
        return e;
      }
    }
    throw StateError('no exercise for $id');
  }

  final cases = <String, Exercise Function()>{
    'E06 rule': () =>
        gen(grammar.genderRule, 'rule-die-suffixes', const RuleApplyFacet()),
    'E13 grid': () =>
        gen(grammar.conjugationGrid, 'verb-lesen', const ConjugationFacet()),
    'E14 quick': () => gen(
      grammar.quickConjugate,
      'verb-sprechen',
      const FormFacet(Person.du),
    ),
    'E15 group sort': () =>
        gen(grammar.verbGroupSort, 'verb-fahren', const ConjugationFacet()),
    'E16 error': () => gen(
      grammar.spotError,
      'verb-fahren',
      const ConjugationFacet(),
      where: (e) => (e as SpotErrorExercise).wrongIndex != null,
    ),
    'E16 all correct': () => gen(
      grammar.spotError,
      'verb-reisen',
      const ConjugationFacet(),
      where: (e) => (e as SpotErrorExercise).wrongIndex == null,
    ),
    'E17 swap': () => gen(grammar.pronounSwap, 'pron-er', const ProduceFacet()),
    'E18 subjects': () => gen(
      grammar.whoCouldItBe,
      'pron-wir',
      const ProduceFacet(),
      where: (e) => !(e as WhoCouldItBeExercise).isContext,
    ),
    'E18 context': () => gen(
      grammar.whoCouldItBe,
      'pron-sie-formal',
      const ProduceFacet(),
      where: (e) => (e as WhoCouldItBeExercise).isContext,
    ),
    'E19 situation': () =>
        gen(grammar.register, 'pron-du', const ProduceFacet()),
    'E19 transform': () => gen(
      grammar.register,
      c
          .itemsOfType<Phrase>()
          .firstWhere((p) => p.german == 'Wie heißen Sie?')
          .id,
      const ProductionFacet(),
    ),
    'E28 choice': () => gen(
      (cd, item, x) => grammar.accusative(cd, item, x, choice: true),
      'noun-mond',
      const AccusativeFacet(),
    ),
    'E28 typed': () =>
        gen(grammar.accusative, 'noun-jacke', const AccusativeFacet()),
    'E28 pronoun choice': () => gen(
      (cd, item, x) => grammar.accusative(cd, item, x, choice: true),
      'pron-ich',
      const AccusativeFacet(),
    ),
    'E28 pronoun typed': () =>
        gen(grammar.accusative, 'pron-sie-formal', const AccusativeFacet()),
    'E29 choice': () => gen(
      (cd, item, x) => grammar.perfekt(cd, item, x, choice: true),
      'verb-kommen',
      const PerfektFacet(),
    ),
    'E29 typed': () => gen(grammar.perfekt, 'verb-lesen', const PerfektFacet()),
    'E20 order': () =>
        gen(grammar.sequenceOrder, 'seq-seasons', const OrderFacet()),
    'E20 next': () => gen(
      grammar.calendar,
      'noun-donnerstag',
      const ProductionFacet(),
      where: (e) => e is NextInSequenceExercise,
    ),
    'E20 time': () => gen(
      grammar.calendar,
      'noun-abend',
      const ProductionFacet(),
      where: (e) => e is TimeOfDayExercise,
    ),
    'E21 tap': () => gen(
      grammar.compass,
      'noun-suedwesten',
      const ProductionFacet(),
      where: (e) => (e as CompassExercise).tap,
    ),
    'E21 type': () => gen(
      grammar.compass,
      'noun-nordosten',
      const ProductionFacet(),
      where: (e) => !(e as CompassExercise).tap,
    ),
    'E22 capitals': () => gen(
      grammar.capitalisation,
      'rule-capitalisation',
      const RuleApplyFacet(),
    ),
    'E23 nominalise': () =>
        gen(grammar.nominalise, 'rule-das-nominalised', const RuleApplyFacet()),
    'E24 family': () =>
        gen(grammar.animalFamily, 'noun-stute', const ProductionFacet()),
    'E25 chunk': () => gen(
      grammar.countryChunk,
      c.itemsOfType<Chunk>().first.id,
      const ProductionFacet(),
    ),
    'E26 builder': () => grammar.sentenceBuilder(
      c.sentences.firstWhere((s) => s.id == 'sent-47'),
      ctx(2),
    )!,
    'E27 translate': () =>
        gen(grammar.translate, 'verb-wohnen', const ConjugationFacet()),
  };
  for (final MapEntry(key: name, value: make) in cases.entries) {
    testWidgets('Given $name, when answered correctly through the UI, then '
        'the submitted answer grades Correct', (tester) async {
      final exercise = make();
      Answer? submitted;
      await pumpWithProviders(
        tester,
        ExerciseView(
          exercise: exercise,
          revealed: false,
          onSubmit: (a) => submitted = a,
        ),
        curriculum: c,
      );
      await answerThroughUi(tester, exercise);
      expect(submitted, isNotNull, reason: name);
      final evaluation = const AnswerEvaluator().evaluate(
        exercise,
        submitted!,
        const Settings(),
      );
      expect(evaluation, isA<Correct>(), reason: '$name: $evaluation');
      expect(tester.takeException(), isNull);

      // The feedback phase renders too, and locks the inputs.
      await pumpWithProviders(
        tester,
        ExerciseView(
          key: const ValueKey('revealed'),
          exercise: exercise,
          revealed: true,
          onSubmit: (_) => fail('submitted after reveal'),
        ),
        curriculum: c,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  for (final name in ['E13 grid', 'E15 group sort', 'E21 tap', 'E24 family']) {
    testWidgets('Given $name on a 360 dp phone at 1.6× text, then it lays '
        'out without overflow', (tester) async {
      await pumpWithProviders(
        tester,
        ExerciseView(
          exercise: cases[name]!(),
          revealed: false,
          onSubmit: (_) {},
        ),
        curriculum: c,
        size: const Size(360, 640),
        textScale: 1.6,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Given E13 checked, then the table shows the coloured forms', (
    tester,
  ) async {
    final e = cases['E13 grid']!() as ConjugationGridExercise;
    await pumpWithProviders(
      tester,
      ExerciseView(exercise: e, revealed: true, onSubmit: (_) {}),
      curriculum: c,
    );
    await tester.pumpAndSettle();
    final forms = tester
        .widgetList<VerbFormText>(find.byType(VerbFormText))
        .map((w) => w.verb.form(w.person));
    expect(forms, containsAll(['lese', 'liest', 'lesen', 'lest']));
  });
}
