// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/practice/domain/entities/answer.dart';
import 'package:stufe/features/practice/domain/entities/evaluation.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/entities/exercise_type.dart';
import 'package:stufe/features/practice/domain/evaluators/answer_evaluator.dart';
import 'package:stufe/features/practice/domain/generators/exercise_factory.dart';
import 'package:stufe/features/practice/domain/generators/gen_context.dart';
import 'package:stufe/features/practice/domain/services/auto_answer.dart';
import 'package:stufe/features/practice/domain/services/exercise_picker.dart';
import 'package:stufe/features/practice/presentation/exercises/common.dart';
import 'package:stufe/features/practice/presentation/exercises/exercise_view.dart';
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

/// Performs the correct interaction for [e] through the UI.
Future<void> answerThroughUi(WidgetTester tester, Exercise e) async {
  final correct = correctAnswerFor(e);
  switch (correct) {
    case TextAnswer(:final text):
      await tester.enterText(find.byType(TextField).first, text);
      // Check turns on only once the field holds an answer.
      await tester.pump();
      await tester.tap(find.text('Check'));
    case ChoiceAnswer(:final index):
      if (e is ArticleExercise) {
        await tester.tap(find.text(Gender.values[index].article).last);
      } else {
        final button = find.byType(ChoiceButton).at(index);
        await tester.ensureVisible(button);
        await tester.tap(button);
      }
    case SelfGradeAnswer():
      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Good'));
    case SpeechAnswer():
      await tester.tap(find.text('Tap and speak'));
    default:
      fail('no UI interaction for ${correct.runtimeType}');
  }
  await tester.pumpAndSettle();
  // Let letter-by-letter spelling playback finish.
  await tester.pump(const Duration(seconds: 15));
}

void main() {
  late Curriculum c;
  late ExerciseFactory factory;

  setUpAll(() async {
    c = await loadRealCurriculum();
    factory = ExerciseFactory(ExercisePicker(c));
  });

  final cases = <(String, ExercisePlan, String, Facet)>[
    (
      'E01 flashcard',
      const ExercisePlan(ExerciseType.flashcard),
      'noun-kind',
      const MeaningFacet(),
    ),
    (
      'E02 meaning',
      const ExercisePlan(ExerciseType.meaningChoice),
      'noun-kind',
      const MeaningFacet(),
    ),
    (
      'E02 reverse',
      const ExercisePlan(ExerciseType.meaningChoice, reverse: true),
      'noun-kind',
      const ProductionFacet(),
    ),
    (
      'E08 audio meaning',
      const ExercisePlan(ExerciseType.meaningChoice, audioOnly: true),
      'word-gut',
      const MeaningFacet(),
    ),
    (
      'E03 noun',
      const ExercisePlan(ExerciseType.typedProduction),
      'noun-uebung',
      const ProductionFacet(),
    ),
    (
      'E03 phrase',
      const ExercisePlan(ExerciseType.typedProduction),
      'phrase-wie-heissen-sie',
      const ProduceFacet(),
    ),
    (
      'E04 article',
      const ExercisePlan(ExerciseType.article),
      'noun-kind',
      const GenderFacet(),
    ),
    (
      'E05 typed',
      const ExercisePlan(ExerciseType.plural),
      'noun-buch',
      const PluralFacet(),
    ),
    (
      'E05 choice',
      const ExercisePlan(ExerciseType.plural, choice: true),
      'noun-buch',
      const PluralFacet(),
    ),
    (
      'E05b number',
      const ExercisePlan(ExerciseType.numberCheck),
      'noun-obst',
      const NumberCheckFacet(),
    ),
    (
      'E07 noun cloze',
      const ExercisePlan(ExerciseType.cloze),
      'noun-hexe',
      const ProductionFacet(),
    ),
    (
      'E07 verb cloze',
      const ExercisePlan(ExerciseType.cloze),
      'verb-lesen',
      const FormFacet(Person.erSieEs),
    ),
    (
      'E08 dictation',
      const ExercisePlan(ExerciseType.dictation),
      'noun-kind',
      const DictationFacet(),
    ),
    (
      'E08 sentence',
      const ExercisePlan(ExerciseType.dictation, sentence: true),
      'noun-kind',
      const DictationFacet(),
    ),
    (
      'E08b spelling',
      const ExercisePlan(ExerciseType.spellingDictation),
      'letter-h',
      const LetterNameFacet(),
    ),
    (
      'E09 type',
      const ExercisePlan(ExerciseType.letterName),
      'letter-w',
      const LetterNameFacet(),
    ),
    (
      'E09 pick',
      const ExercisePlan(ExerciseType.letterName, choice: true),
      'letter-v',
      const LetterNameFacet(),
    ),
    (
      'E10 sound',
      const ExercisePlan(ExerciseType.soundRule),
      'sr-final-g',
      const SoundRuleFacet(),
    ),
    (
      'E10b length',
      const ExercisePlan(ExerciseType.vowelLength),
      'sr-o-short',
      const SoundRuleFacet(),
    ),
    (
      'E11 pair',
      const ExercisePlan(ExerciseType.minimalPair),
      'mp-zahlen-zaehlen',
      const DiscriminateFacet(),
    ),
  ];

  for (final (name, plan, itemId, facet) in cases) {
    testWidgets('Given $name, when answered correctly through the UI, then '
        'the submitted answer grades Correct', (tester) async {
      final item = c.item(itemId)!;
      final exercise = factory.build(
        plan,
        _card(itemId, facet),
        item,
        GenContext(curriculum: c, rng: Rng(3)),
      )!;
      Answer? submitted;
      await pumpWithProviders(
        tester,
        ExerciseView(
          exercise: exercise,
          revealed: false,
          onSubmit: (a) => submitted = a,
          previews: const {Rating.good: '1d'},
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
      expect(evaluation, isA<Correct>(), reason: name);
      expect(tester.takeException(), isNull);
    });
  }

  // The cases answered by typing (TypedAnswerBar).
  const typed = {
    'E03 noun',
    'E03 phrase',
    'E05 typed',
    'E07 noun cloze',
    'E07 verb cloze',
    'E08 dictation',
    'E08 sentence',
    'E08b spelling',
    'E09 type',
  };
  for (final (name, plan, itemId, facet) in cases.where(
    (k) => typed.contains(k.$1),
  )) {
    testWidgets("Given $name, when Don't know is tapped, then the answer "
        'grades Wrong, so the correct form is shown', (tester) async {
      final exercise = factory.build(
        plan,
        _card(itemId, facet),
        c.item(itemId)!,
        GenContext(curriculum: c, rng: Rng(3)),
      )!;
      expect(correctAnswerFor(exercise), isA<TextAnswer>(), reason: name);
      Answer? submitted;
      await pumpWithProviders(
        tester,
        ExerciseView(
          exercise: exercise,
          revealed: false,
          onSubmit: (a) => submitted = a,
          previews: const {Rating.good: '1d'},
        ),
        curriculum: c,
      );
      await tester.ensureVisible(find.byKey(TypedAnswerBar.dontKnowKey));
      await tester.tap(find.byKey(TypedAnswerBar.dontKnowKey));
      expect(submitted, isNotNull, reason: name);
      final evaluation = const AnswerEvaluator().evaluate(
        exercise,
        submitted!,
        const Settings(),
      );
      expect(evaluation, isA<Wrong>(), reason: name);
      // Lets the spelling exercise's letter-audio timer run out.
      await tester.pump(const Duration(seconds: 5));
    });
  }

  testWidgets('Given the feedback phase, then the options lock and the right '
      'one is marked', (tester) async {
    final item = c.item('noun-kind')!;
    final e = factory.build(
      const ExercisePlan(ExerciseType.meaningChoice),
      _card(item.id, const MeaningFacet()),
      item,
      GenContext(curriculum: c, rng: Rng(1)),
    )!;
    var submits = 0;
    await pumpWithProviders(
      tester,
      ExerciseView(exercise: e, revealed: true, onSubmit: (_) => submits++),
      curriculum: c,
    );
    await tester.tap(find.byType(ChoiceButton).first);
    await tester.pump();
    expect(submits, 0);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    await tester.pump(StufeTokens.slow);
  });

  testWidgets('Given a 360 dp phone at 1.6× text, then typed exercises lay out '
      'without overflow', (tester) async {
    final item = c.item('noun-uebung')!;
    final e = factory.build(
      const ExercisePlan(ExerciseType.typedProduction),
      _card(item.id, const ProductionFacet()),
      item,
      GenContext(curriculum: c, rng: Rng(1)),
    )!;
    await pumpWithProviders(
      tester,
      ExerciseView(exercise: e, revealed: false, onSubmit: (_) {}),
      curriculum: c,
      size: const Size(360, 640),
      textScale: 1.6,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Check'), findsOneWidget);
  });

  testWidgets("Given a typed exercise, then Don't know sits above the field, "
      'away from Check (Tapworthy TW-04)', (tester) async {
    final item = c.item('noun-uebung')!;
    final e = factory.build(
      const ExercisePlan(ExerciseType.typedProduction),
      _card(item.id, const ProductionFacet()),
      item,
      GenContext(curriculum: c, rng: Rng(1)),
    )!;
    await pumpWithProviders(
      tester,
      ExerciseView(exercise: e, revealed: false, onSubmit: (_) {}),
      curriculum: c,
      size: const Size(360, 640),
    );
    final dontKnow = tester.getRect(find.byKey(TypedAnswerBar.dontKnowKey));
    final field = tester.getRect(find.byType(TextField));
    final check = tester.getRect(find.byKey(TypedAnswerBar.checkKey));
    expect(dontKnow.bottom, lessThanOrEqualTo(field.top));
    expect(check.top - dontKnow.bottom, greaterThan(StufeTokens.tapTarget));
  });

  testWidgets('Given a short multiple-choice prompt, then the options sit at '
      'the bottom of the screen (Tapworthy TW-03)', (tester) async {
    final item = c.item('noun-kind')!;
    final e = factory.build(
      const ExercisePlan(ExerciseType.meaningChoice),
      _card(item.id, const MeaningFacet()),
      item,
      GenContext(curriculum: c, rng: Rng(1)),
    )!;
    await pumpWithProviders(
      tester,
      ExerciseView(exercise: e, revealed: false, onSubmit: (_) {}),
      curriculum: c,
      size: const Size(400, 900),
    );
    await tester.pumpAndSettle();
    final last = tester.getRect(find.byType(ChoiceButton).last);
    expect(last.bottom, greaterThan(900 - 2 * StufeTokens.xl));
    expect(tester.takeException(), isNull);
  });
}
