// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';

import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/presentation/exercises/audio_exercises.dart';
import 'package:stufe/features/practice/presentation/exercises/common.dart';
import 'package:stufe/features/practice/presentation/exercises/grammar_exercises.dart';
import 'package:stufe/features/practice/presentation/exercises/sentence_exercises.dart';
import 'package:stufe/features/practice/presentation/exercises/vocabulary_exercises.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

/// Renders any exercise: one exhaustive switch, so a new exercise type is a
/// compile error until it has a widget (§6.3).
class ExerciseView extends StatelessWidget {
  const ExerciseView({
    required this.exercise,
    required this.onSubmit,
    required this.revealed,
    this.previews = const {},
    super.key,
  });

  final Exercise exercise;
  final SubmitAnswerCallback onSubmit;
  final bool revealed;
  final Map<Rating, String> previews;

  @override
  Widget build(BuildContext context) {
    final r = revealed;
    final s = onSubmit;
    return switch (exercise) {
      final FlashcardExercise e => FlashcardView(
        exercise: e,
        previews: previews,
        onSubmit: s,
        revealed: r,
      ),
      final MeaningChoiceExercise e => MeaningChoiceView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final TypedProductionExercise e => TypedProductionView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final ArticleExercise e => ArticleView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final PluralExercise e => PluralView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final NumberCheckExercise e => NumberCheckView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final ClozeExercise e => ClozeView(exercise: e, onSubmit: s, revealed: r),
      final DictationExercise e => DictationView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final SpellingDictationExercise e => SpellingDictationView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final LetterNameExercise e => LetterNameView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final SoundRuleExercise e => SoundRuleView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final VowelLengthExercise e => VowelLengthView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final MinimalPairExercise e => MinimalPairView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final SayItExercise e => SayItView(exercise: e, onSubmit: s, revealed: r),
      final GenderRuleExercise e => GenderRuleView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final ConjugationGridExercise e => ConjugationGridView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final QuickConjugateExercise e => QuickConjugateView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final VerbGroupSortExercise e => VerbGroupSortView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final SpotErrorExercise e => SpotErrorView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final PronounSwapExercise e => PronounSwapView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final WhoCouldItBeExercise e => WhoCouldItBeView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final RegisterExercise e => RegisterView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final SequenceOrderExercise e => SequenceOrderView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final NextInSequenceExercise e => NextInSequenceView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final TimeOfDayExercise e => TimeOfDayView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final CompassExercise e => CompassView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final CapitalisationExercise e => CapitalisationView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final NominaliseExercise e => NominaliseView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final AnimalFamilyExercise e => AnimalFamilyView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final CountryChunkExercise e => CountryChunkView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final SentenceBuilderExercise e => SentenceBuilderView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final TranslateSentenceExercise e => TranslateSentenceView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final PerfektExercise e => PerfektView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final AccusativePronounExercise e => AccusativeView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
      final AccusativeExercise e => AccusativeView(
        exercise: e,
        onSubmit: s,
        revealed: r,
      ),
    };
  }
}
