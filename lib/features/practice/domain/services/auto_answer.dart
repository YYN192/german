import 'package:stufe/core/text/tokens.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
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
    final AccusativeExercise e =>
      e.choice ? ChoiceAnswer(e.correctIndex) : TextAnswer(e.answer),
    final AccusativePronounExercise e =>
      e.choice ? ChoiceAnswer(e.correctIndex) : TextAnswer(e.answer),
    final PerfektExercise e =>
      e.choice
          ? ChoiceAnswer(e.correctIndex)
          : GridAnswer([e.auxiliary, e.participle]),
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
    final GenderRuleExercise e => ChoiceAnswer(e.correctIndex),
    ConjugationGridExercise(:final verb) => GridAnswer([
      for (final p in Person.values) verb.form(p),
    ]),
    QuickConjugateExercise(:final verb, :final person) => TextAnswer(
      verb.form(person),
    ),
    final VerbGroupSortExercise e => GroupSortAnswer(
      groupIndex: e.correctGroup,
      form: e.verb.form(e.person),
    ),
    final SpotErrorExercise e => SpotErrorAnswer(
      tokenIndex: e.wrongIndex,
      correction: e.entry.fix ?? '',
    ),
    PronounSwapExercise(:final swap) => TextAnswer(swap.answer),
    final WhoCouldItBeExercise e =>
      e.isContext
          ? ChoiceAnswer(e.correctMeaning)
          : MultiChoiceAnswer(e.correctSubjects),
    final RegisterExercise e =>
      e.isSituation ? ChoiceAnswer(e.correctIndex) : TextAnswer(e.to!.german),
    SequenceOrderExercise(:final labels) => OrderAnswer([
      for (var i = 0; i < labels.length; i++) i,
    ]),
    NextInSequenceExercise(:final answer) => TextAnswer(answer.withArticle),
    TimeOfDayExercise(:final answer) => TextAnswer(answer.withArticle),
    final CompassExercise e =>
      e.tap ? ChoiceAnswer(e.target) : TextAnswer(e.answer.withArticle),
    CapitalisationExercise(:final capitals) => MultiChoiceAnswer(capitals),
    NominaliseExercise(:final noun) => TextAnswer(noun.withArticle),
    AnimalFamilyExercise(:final members) => GridAnswer([
      for (final m in members) m.withArticle,
    ]),
    CountryChunkExercise(:final chunk) => TextAnswer(chunk.german),
    final SentenceBuilderExercise e => OrderAnswer(builderOrder(e)),
    TranslateSentenceExercise(:final sentence) => TextAnswer(sentence.de),
  };
}

/// Tile indices that spell the canonical sentence.
List<int> builderOrder(SentenceBuilderExercise e) {
  final used = <int>{};
  final order = <int>[];
  for (final t in tokenSpans(e.sentence.de)) {
    for (var i = 0; i < e.tiles.length; i++) {
      if (!used.contains(i) &&
          e.tiles[i].toLowerCase() == t.text.toLowerCase()) {
        used.add(i);
        order.add(i);
        break;
      }
    }
  }
  return order;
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
    final AccusativeExercise e =>
      e.choice
          ? ChoiceAnswer((e.correctIndex + 1) % e.options.length)
          : const TextAnswer('xyz'),
    final AccusativePronounExercise e =>
      e.choice
          ? ChoiceAnswer((e.correctIndex + 1) % e.options.length)
          : const TextAnswer('xyz'),
    final PerfektExercise e =>
      e.choice
          ? ChoiceAnswer(1 - e.correctIndex)
          : const GridAnswer(['xyz', 'xyz']),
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
    final GenderRuleExercise e => ChoiceAnswer((e.correctIndex + 1) % 3),
    ConjugationGridExercise() => const GridAnswer([
      'x',
      'x',
      'x',
      'x',
      'x',
      'x',
    ]),
    QuickConjugateExercise() => const TextAnswer('xyz'),
    final VerbGroupSortExercise e => GroupSortAnswer(
      groupIndex: (e.correctGroup + 1) % VerbGroupSortExercise.groups.length,
      form: 'xyz',
    ),
    final SpotErrorExercise e => SpotErrorAnswer(
      tokenIndex: e.wrongIndex == null ? 0 : null,
    ),
    PronounSwapExercise() => const TextAnswer('xyz'),
    final WhoCouldItBeExercise e =>
      e.isContext
          ? ChoiceAnswer((e.correctMeaning + 1) % 3)
          : const MultiChoiceAnswer({}),
    final RegisterExercise e =>
      e.isSituation
          ? ChoiceAnswer((e.correctIndex + 1) % 3)
          : const TextAnswer('xyz'),
    SequenceOrderExercise(:final labels) => OrderAnswer([
      for (var i = labels.length - 1; i >= 0; i--) i,
    ]),
    NextInSequenceExercise() => const TextAnswer('xyz'),
    TimeOfDayExercise() => const TextAnswer('xyz'),
    final CompassExercise e =>
      e.tap
          ? ChoiceAnswer((e.target + 1) % e.points.length)
          : const TextAnswer('xyz'),
    CapitalisationExercise() => const MultiChoiceAnswer({}),
    NominaliseExercise() => const TextAnswer('xyz'),
    AnimalFamilyExercise() => const GridAnswer(['x', 'x', 'x']),
    CountryChunkExercise() => const TextAnswer('xyz'),
    final SentenceBuilderExercise e => OrderAnswer(
      builderOrder(e).reversed.toList(),
    ),
    TranslateSentenceExercise() => const TextAnswer('xyz'),
  };
}
