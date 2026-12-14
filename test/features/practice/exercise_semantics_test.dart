// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' hide Evaluation;
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/practice/domain/entities/evaluation.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/entities/exercise_type.dart';
import 'package:stufe/features/practice/domain/entities/session_entry.dart';
import 'package:stufe/features/practice/domain/evaluators/answer_evaluator.dart';
import 'package:stufe/features/practice/domain/generators/exercise_factory.dart';
import 'package:stufe/features/practice/domain/generators/gen_context.dart';
import 'package:stufe/features/practice/domain/services/auto_answer.dart';
import 'package:stufe/features/practice/domain/services/exercise_picker.dart';
import 'package:stufe/features/practice/domain/services/extras_builder.dart';
import 'package:stufe/features/practice/domain/usecases/session_usecases.dart';
import 'package:stufe/features/practice/presentation/exercises/exercise_view.dart';
import 'package:stufe/features/practice/presentation/widgets/feedback_panel.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/services/facet_unlocker.dart';

import '../../helpers/content_fixture.dart';
import '../../helpers/talkback.dart';
import '../../helpers/widget_harness.dart';

/// One exercise of every type: the cards' ladder plans for new and
/// reviewed cards, the topic extras, then the two the ladder leaves to
/// settings (Say it, spelling dictation).
Map<ExerciseType, Exercise> oneOfEachType(Curriculum c) {
  final picker = ExercisePicker(c);
  final factory = ExerciseFactory(picker);
  final unlocker = FacetUnlocker(accusativeItemIds: c.accusativeItemIds);
  final found = <ExerciseType, Exercise>{};
  var seed = 0;
  for (final item in c.schedulableItems) {
    for (final facet in unlocker.allFacets(item)) {
      for (final reps in [0, 5]) {
        final card = StudyCard(
          itemId: item.id,
          facet: facet,
          state: reps == 0 ? CardState.learning : CardState.review,
          due: DateTime.utc(2026),
          createdAt: DateTime.utc(2026),
          reps: reps,
          stability: reps == 0 ? null : 10,
        );
        for (final plan in picker.candidates(card, item)) {
          final ctx = GenContext(curriculum: c, rng: Rng(seed++));
          if (factory.build(plan, card, item, ctx) case final e?) {
            found.putIfAbsent(e.type, () => e);
          }
        }
      }
    }
  }
  for (final t in c.topics) {
    final ctx = GenContext(curriculum: c, rng: Rng(3));
    for (final entry in const ExtrasBuilder().topicSpecific(t.id, c, ctx)) {
      if (entry case PracticeEntry(:final exercise)) {
        found.putIfAbsent(exercise.type, () => exercise);
      }
    }
  }
  for (final (type, id, facet) in [
    (ExerciseType.sayIt, 'noun-kind', const ProduceFacet()),
    (ExerciseType.spellingDictation, 'letter-h', const LetterNameFacet()),
  ]) {
    final card = StudyCard(
      itemId: id,
      facet: facet,
      state: CardState.learning,
      due: DateTime.utc(2026),
      createdAt: DateTime.utc(2026),
    );
    found.putIfAbsent(
      type,
      () => factory.build(
        ExercisePlan(type),
        card,
        c.item(id)!,
        GenContext(curriculum: c, rng: Rng(3)),
      )!,
    );
  }
  return found;
}

Future<void> _pumpFeedback(
  WidgetTester tester,
  Curriculum c,
  Exercise e,
  Evaluation evaluation,
) => pumpWithProviders(
  tester,
  Align(
    alignment: Alignment.bottomCenter,
    child: FeedbackPanel(
      pending: PendingAttempt(
        exercise: e,
        evaluation: evaluation,
        responseMs: 1000,
        firstAttempt: true,
        graded: true,
      ),
      canOverride: true,
      onContinue: () {},
      onOverride: () {},
      onRule: () {},
    ),
  ),
  curriculum: c,
);

void main() {
  late Curriculum c;
  late Map<ExerciseType, Exercise> exercises;

  setUpAll(() async {
    c = await loadRealCurriculum();
    exercises = oneOfEachType(c);
  });

  test('Given the course, then the sweep below sees every exercise type', () {
    expect(exercises.keys.toSet(), ExerciseType.values.toSet());
  });

  testWidgets('Given every exercise type, then it and its "Not quite" '
      'feedback meet the label, tap-target and contrast guidelines and every '
      'button can be pressed with TalkBack (#10)', (tester) async {
    final handle = tester.ensureSemantics();
    for (final e in exercises.values) {
      final name = '${e.type.code} ${e.itemId}';
      await pumpWithProviders(
        tester,
        ExerciseView(exercise: e, revealed: false, onSubmit: (_) {}),
        curriculum: c,
      );
      await tester.pumpAndSettle();
      await checkTalkBack(tester, name);

      final wrong = const AnswerEvaluator().evaluate(
        e,
        wrongAnswerFor(e),
        const Settings(),
      );
      await _pumpFeedback(tester, c, e, wrong);
      await tester.pumpAndSettle();
      await checkTalkBack(tester, 'feedback $name');
      // Lets letter-by-letter audio and the shake finish.
      await tester.pump(const Duration(seconds: 15));
    }
    handle.dispose();
  });

  testWidgets('Given an article exercise, then each article button reads '
      'the gender with the article in a German voice', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpWithProviders(
      tester,
      ExerciseView(
        exercise: exercises[ExerciseType.article]!,
        revealed: false,
        onSubmit: (_) {},
      ),
      curriculum: c,
    );
    await tester.pumpAndSettle();
    expect(germanParts(tester, 'masculine, der'), ['der']);
    handle.dispose();
  });

  testWidgets('Given a revealed multiple choice, then the right option is '
      'announced as the correct answer, not only shown in green', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final e = exercises[ExerciseType.meaningChoice]! as MeaningChoiceExercise;
    await pumpWithProviders(
      tester,
      ExerciseView(exercise: e, revealed: true, onSubmit: (_) {}),
      curriculum: c,
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(
        find.bySemanticsLabel(e.options[e.correctIndex].text),
      ),
      matchesSemantics(
        label: e.options[e.correctIndex].text,
        value: 'correct answer',
        isButton: true,
        hasEnabledState: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('Given a pronoun swap, then TalkBack says which subject is '
      'highlighted', (tester) async {
    final handle = tester.ensureSemantics();
    final e = exercises[ExerciseType.pronounSwap]! as PronounSwapExercise;
    await pumpWithProviders(
      tester,
      ExerciseView(exercise: e, revealed: false, onSubmit: (_) {}),
      curriculum: c,
    );
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(
        '${e.swap.subject} ${e.swap.rest}, highlighted ${e.swap.subject}',
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('Given a wrong conjugation grid, then each part line starts '
      'with its verdict, which the screen shows only as an icon', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final e = exercises[ExerciseType.conjugationGrid]!;
    final wrong = const AnswerEvaluator().evaluate(
      e,
      wrongAnswerFor(e),
      const Settings(),
    );
    await _pumpFeedback(tester, c, e, wrong);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp(r'^wrong\nich\n')), findsOneWidget);
    handle.dispose();
  });
}
