import 'package:stufe/core/text/diff.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/practice/domain/entities/answer.dart';
import 'package:stufe/features/practice/domain/entities/evaluation.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/evaluators/typed_answer_evaluator.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

/// Thrown when an answer does not fit the exercise (a programming error).
final class AnswerMismatch implements Exception {
  const AnswerMismatch(this.exercise, this.answer);
  final Exercise exercise;
  final Answer answer;

  @override
  String toString() =>
      'Answer ${answer.runtimeType} does not fit ${exercise.type.code}';
}

/// Correct → the given capped rating (a hint was used).
Evaluation capAtHard(Evaluation e) => switch (e) {
  Correct(:final expected, :final reason, :final parts) => Correct(
    expected: expected,
    reason: reason,
    parts: parts,
    rating: Rating.hard,
  ),
  _ => e,
};

Evaluation _choice(int given, int correct, String expected, {String? reason}) =>
    given == correct
    ? Correct(expected: expected, reason: reason)
    : Wrong(expected: expected, reason: reason, diff: const []);

/// Grades an answer to any exercise (one exhaustive switch).
final class AnswerEvaluator {
  const AnswerEvaluator();

  Evaluation evaluate(Exercise exercise, Answer answer, Settings settings) {
    final strictness = settings.typingStrictness;
    switch ((exercise, answer)) {
      case (final FlashcardExercise e, SelfGradeAnswer(:final rating)):
        return rating == Rating.again
            ? Wrong(expected: e.back, reason: null, diff: const [])
            : Correct(expected: e.back, rating: rating);

      case (final MeaningChoiceExercise e, ChoiceAnswer(:final index)):
        return _choice(index, e.correctIndex, e.options[e.correctIndex].text);

      case (
        final TypedProductionExercise e,
        TextAnswer(:final text, :final hintsUsed),
      ):
        final result = switch (e.shape) {
          ProductionShape.nounWithArticle => evaluateNounWithArticle(
            text,
            e.item as Noun,
            strictness: strictness,
            ruleTag: e.feedback.ruleText,
          ),
          ProductionShape.word => evaluateWord(
            text,
            e.accepted,
            strictness: strictness,
          ),
          ProductionShape.pronoun => evaluateWord(
            text,
            e.accepted,
            strictness: strictness,
            caseMode: e.accepted.first == 'Sie'
                ? CaseMode.exact
                : CaseMode.insensitive,
          ),
          ProductionShape.phrase => evaluateSentence(
            text,
            SentenceTarget(accepted: e.accepted),
            strictness: strictness,
          ),
        };
        // The E03 hint caps the rating at Hard.
        return hintsUsed > 0 ? capAtHard(result) : result;

      case (final ArticleExercise e, ChoiceAnswer(:final index)):
        return _choice(
          index,
          e.correctIndex,
          e.noun.withArticle,
          reason: e.feedback.ruleText,
        );

      case (final PluralExercise e, ChoiceAnswer(:final index)) when e.isChoice:
        return _choice(index, e.correctIndex, 'die ${e.noun.plural}');

      case (final PluralExercise e, TextAnswer(:final text, :final hintsUsed)):
        final r = evaluatePlural(text, e.noun, strictness: strictness);
        return hintsUsed >= 2 ? capAtHard(r) : r;

      case (final NumberCheckExercise e, ChoiceAnswer(:final index)):
        return _choice(
          index,
          e.correctIndex,
          NumberCheckExercise.options[e.correctIndex],
          reason: e.feedback.ruleText,
        );

      case (final ClozeExercise e, TextAnswer(:final text, :final hintsUsed)):
        final r = switch (e.shape) {
          ClozeShape.nounPhrase => _clozeNounPhrase(e, text, strictness),
          ClozeShape.noun => evaluateWord(
            text,
            [e.answer],
            strictness: strictness,
            caseMode: CaseMode.nounCapital,
          ),
          ClozeShape.verbForm => evaluateVerbForm(
            text,
            e.verb!,
            e.person!,
            strictness: strictness,
            wrongReason: e.feedback.ruleText,
          ),
        };
        return hintsUsed >= 2 ? capAtHard(r) : r;

      default:
        throw AnswerMismatch(exercise, answer);
    }
  }

  Evaluation _clozeNounPhrase(
    ClozeExercise e,
    String text,
    TypingStrictness strictness,
  ) {
    final r = evaluateNounWithArticle(
      text,
      e.noun!,
      strictness: strictness,
      ruleTag: e.feedback.ruleText,
    );
    // Show the gap exactly as it appears in the sentence (capital article).
    return switch (r) {
      Correct() => Correct(expected: e.answer),
      Almost(:final reason) => Almost(
        expected: e.answer,
        reason: reason,
        diff: diffChars(e.answer, text.trim()),
      ),
      Wrong(:final reason, :final rating, :final bringForward) => Wrong(
        expected: e.answer,
        reason: reason,
        diff: diffChars(e.answer, text.trim()),
        rating: rating,
        bringForward: bringForward,
      ),
    };
  }
}
