import 'package:stufe/features/practice/domain/entities/answer.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

/// The correct answer to any exercise. Test-only hook (`debugAutoAnswer`
/// in the brief's integration test); never used by the app itself.
Answer correctAnswerFor(Exercise exercise) {
  return switch (exercise) {
    FlashcardExercise() => const SelfGradeAnswer(Rating.good),
    MeaningChoiceExercise(:final correctIndex) => ChoiceAnswer(correctIndex),
    TypedProductionExercise(:final accepted) => TextAnswer(accepted.first),
    final ArticleExercise e => ChoiceAnswer(e.correctIndex),
    final PluralExercise e =>
      e.isChoice ? ChoiceAnswer(e.correctIndex) : TextAnswer(e.noun.plural!),
    final NumberCheckExercise e => ChoiceAnswer(e.correctIndex),
    ClozeExercise(:final answer) => TextAnswer(answer),
    DictationExercise(:final text) => TextAnswer(text),
    SpellingDictationExercise(:final word) => TextAnswer(word),
    final LetterNameExercise e =>
      e.mode == LetterNameMode.hearAndType
          ? TextAnswer(e.letter.glyph)
          : ChoiceAnswer(e.correctIndex),
    SoundRuleExercise(:final correctIndex) => ChoiceAnswer(correctIndex),
    final VowelLengthExercise e => ChoiceAnswer(e.correctIndex),
    MinimalPairExercise(:final targetIndex) => ChoiceAnswer(targetIndex),
    SayItExercise(:final accepted) => SpeechAnswer(accepted.first),
  };
}

/// A wrong answer to any exercise (for tests of the retry queue).
Answer wrongAnswerFor(Exercise exercise) {
  return switch (exercise) {
    FlashcardExercise() => const SelfGradeAnswer(Rating.again),
    MeaningChoiceExercise(:final correctIndex, :final options) => ChoiceAnswer(
      (correctIndex + 1) % options.length,
    ),
    TypedProductionExercise() => const TextAnswer('xyz'),
    final ArticleExercise e => ChoiceAnswer((e.correctIndex + 1) % 3),
    final PluralExercise e =>
      e.isChoice
          ? ChoiceAnswer((e.correctIndex + 1) % e.options.length)
          : const TextAnswer('xyz'),
    final NumberCheckExercise e => ChoiceAnswer((e.correctIndex + 1) % 3),
    ClozeExercise() => const TextAnswer('xyz'),
    DictationExercise() => const TextAnswer('xyz'),
    SpellingDictationExercise() => const TextAnswer('xyz'),
    final LetterNameExercise e =>
      e.mode == LetterNameMode.hearAndType
          ? const TextAnswer('7')
          : ChoiceAnswer((e.correctIndex + 1) % e.options.length),
    SoundRuleExercise(:final correctIndex, :final options) => ChoiceAnswer(
      (correctIndex + 1) % options.length,
    ),
    final VowelLengthExercise e => ChoiceAnswer(1 - e.correctIndex),
    MinimalPairExercise(:final targetIndex) => ChoiceAnswer(1 - targetIndex),
    SayItExercise() => const SpeechAnswer('xyz'),
  };
}
