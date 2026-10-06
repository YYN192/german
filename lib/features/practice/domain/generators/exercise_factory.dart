import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/entities/exercise_type.dart';
import 'package:stufe/features/practice/domain/generators/audio_generators.dart'
    as audio;
import 'package:stufe/features/practice/domain/generators/gen_context.dart';
import 'package:stufe/features/practice/domain/generators/grammar_generators.dart'
    as grammar;
import 'package:stufe/features/practice/domain/generators/vocabulary_generators.dart'
    as vocab;
import 'package:stufe/features/practice/domain/services/exercise_picker.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

/// Builds a concrete exercise for a card by walking the ladder candidates
/// until one can be generated from the content.
final class ExerciseFactory {
  const ExerciseFactory(this._picker);

  final ExercisePicker _picker;

  /// One exercise of exactly [plan], or null if the content cannot support
  /// it (e.g. no cloze-safe sentence).
  Exercise? build(
    ExercisePlan plan,
    StudyCard? card,
    ContentItem item,
    GenContext ctx,
  ) {
    return switch (plan.type) {
      ExerciseType.flashcard => vocab.flashcard(card, item, ctx),
      ExerciseType.meaningChoice => vocab.meaningChoice(
        card,
        item,
        ctx,
        reverse: plan.reverse,
        audioOnly: plan.audioOnly,
      ),
      ExerciseType.typedProduction => vocab.typedProduction(card, item, ctx),
      ExerciseType.article => vocab.article(
        card,
        item,
        ctx,
        sprint: plan.sprint,
      ),
      ExerciseType.plural => vocab.plural(card, item, ctx, choice: plan.choice),
      ExerciseType.numberCheck => vocab.numberCheck(card, item, ctx),
      ExerciseType.cloze => vocab.cloze(card, item, ctx),
      ExerciseType.dictation => audio.dictation(
        card,
        item,
        ctx,
        sentence: plan.sentence,
      ),
      ExerciseType.spellingDictation => audio.spellingDictation(
        card,
        item,
        ctx,
      ),
      ExerciseType.letterName => audio.letterName(
        card,
        item,
        ctx,
        choice: plan.choice,
      ),
      ExerciseType.soundRule => audio.soundRule(card, item, ctx),
      ExerciseType.vowelLength => audio.vowelLength(card, item, ctx),
      ExerciseType.minimalPair => audio.minimalPair(card, item, ctx),
      ExerciseType.sayIt => audio.sayIt(item, ctx),
      ExerciseType.genderRule => grammar.genderRule(card, item, ctx),
      ExerciseType.conjugationGrid => grammar.conjugationGrid(card, item, ctx),
      ExerciseType.quickConjugate => grammar.quickConjugate(card, item, ctx),
      ExerciseType.verbGroupSort => grammar.verbGroupSort(card, item, ctx),
      ExerciseType.spotError => grammar.spotError(card, item, ctx),
      ExerciseType.pronounSwap => grammar.pronounSwap(card, item, ctx),
      ExerciseType.whoCouldItBe => grammar.whoCouldItBe(card, item, ctx),
      ExerciseType.register =>
        item is SequenceSet
            ? grammar.sequenceOrder(card, item, ctx)
            : grammar.register(card, item, ctx),
      ExerciseType.sequence =>
        item is SequenceSet
            ? grammar.sequenceOrder(card, item, ctx)
            : grammar.calendar(card, item, ctx),
      ExerciseType.compass => grammar.compass(card, item, ctx),
      ExerciseType.capitalisation => grammar.capitalisation(card, item, ctx),
      ExerciseType.nominalise => grammar.nominalise(card, item, ctx),
      ExerciseType.animalFamily => grammar.animalFamily(card, item, ctx),
      ExerciseType.countryChunk => grammar.countryChunk(card, item, ctx),
      ExerciseType.translate => grammar.translate(card, item, ctx),
      ExerciseType.perfekt => grammar.perfekt(
        card,
        item,
        ctx,
        choice: plan.choice,
      ),
      ExerciseType.caseArticle => grammar.caseArticle(
        card,
        item,
        ctx,
        choice: plan.choice,
      ),
      // Practice-only scaffold: built from a sentence by the extras builder.
      ExerciseType.sentenceBuilder => null,
    };
  }

  /// The exercise for [card]: the picker's rotated candidates first, then a
  /// flashcard as the last resort.
  Exercise forCard(StudyCard card, ContentItem item, GenContext ctx) {
    for (final plan in _picker.ordered(card, item, ctx.rng)) {
      final e = build(plan, card, item, ctx);
      if (e != null) {
        return e;
      }
    }
    return vocab.flashcard(card, item, ctx)!;
  }

  /// The planned exercise type for [card] (used for interleaving before
  /// the exercise is generated).
  ExercisePlan planFor(StudyCard card, ContentItem item, GenContext ctx) {
    for (final plan in _picker.ordered(card, item, ctx.rng)) {
      if (build(plan, card, item, ctx) != null) {
        return plan;
      }
    }
    return const ExercisePlan(ExerciseType.flashcard);
  }
}
