import 'package:equatable/equatable.dart';

import 'package:stufe/features/content/domain/entities/banks.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/practice/domain/entities/exercise_type.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

part 'exercises_audio.dart';
part 'exercises_grammar.dart';

/// What the feedback panel shows besides the verdict (§3.3).
final class FeedbackInfo extends Equatable {
  const FeedbackInfo({
    this.speak,
    this.example,
    this.ruleText,
    this.ruleTopicId,
    this.mnemonic,
    this.note,
    this.related = const [],
  });

  /// German text played by the speaker button.
  final String? speak;
  final ExampleSentence? example;

  /// One-sentence "why" from the rule tag.
  final String? ruleText;

  /// Topic whose guide the "Rule" link opens.
  final String? ruleTopicId;
  final String? mnemonic;

  /// Extra line (plural pattern chip, "plural only", …).
  final String? note;

  /// Other lesson items that share the pattern (E05).
  final List<String> related;

  FeedbackInfo withMnemonic(String? m) => FeedbackInfo(
    speak: speak,
    example: example,
    ruleText: ruleText,
    ruleTopicId: ruleTopicId,
    mnemonic: m,
    note: note,
    related: related,
  );

  @override
  List<Object?> get props => [
    speak,
    example,
    ruleText,
    ruleTopicId,
    mnemonic,
    note,
    related,
  ];
}

/// A concrete question generated for a study card (§4.1). Practice-only
/// exercises (transfer items, the sentence builder, Sound lab) have no
/// card.
sealed class Exercise extends Equatable {
  const Exercise({
    required this.itemId,
    required this.card,
    this.feedback = const FeedbackInfo(),
  });

  final String itemId;
  final StudyCard? card;
  final FeedbackInfo feedback;

  ExerciseType get type;

  /// Whether the answer is typed German (shows the umlaut key row).
  bool get typedGerman => false;

  /// German text played when the exercise appears (prompt audio).
  String? get promptAudio => null;

  /// Graded into FSRS (false for practice-only exercises).
  bool get graded => card != null;

  Exercise withFeedback(FeedbackInfo feedback);

  @override
  List<Object?> get props => [type, itemId, card?.id, feedback];
}

/// One option of a multiple-choice question. German options carry their
/// gender for the badge.
final class ChoiceOption extends Equatable {
  const ChoiceOption(
    this.text, {
    this.german = false,
    this.gender,
    this.plural = false,
    this.speak,
  });

  final String text;
  final bool german;
  final Gender? gender;

  /// Shows the neutral "die (pl.)" badge.
  final bool plural;

  /// Text for a ▶ button next to the option, if any.
  final String? speak;

  @override
  List<Object?> get props => [text, german, gender, plural, speak];
}

/// E01: self-graded flashcard.
final class FlashcardExercise extends Exercise {
  const FlashcardExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.front,
    required this.back,
    this.frontGerman = true,
    this.gender,
    this.pluralOnly = false,
    this.details = const [],
  });

  final String front;
  final String back;

  /// False for reverse (EN → DE) cards.
  final bool frontGerman;
  final Gender? gender;
  final bool pluralOnly;

  /// Extra lines on the back: plural, principal parts, notes.
  final List<String> details;

  @override
  ExerciseType get type => ExerciseType.flashcard;

  @override
  String? get promptAudio => frontGerman ? feedback.speak : null;

  @override
  FlashcardExercise withFeedback(FeedbackInfo feedback) => FlashcardExercise(
    itemId: itemId,
    card: card,
    feedback: feedback,
    front: front,
    back: back,
    frontGerman: frontGerman,
    gender: gender,
    pluralOnly: pluralOnly,
    details: details,
  );

  @override
  List<Object?> get props => [...super.props, front, back, frontGerman];
}

/// E02 (and E08's audio → meaning variant): pick one of four.
final class MeaningChoiceExercise extends Exercise {
  const MeaningChoiceExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    this.promptGerman = true,
    this.promptGender,
    this.promptPluralOnly = false,
    this.audioOnly = false,
    this.instruction,
  });

  final String prompt;
  final List<ChoiceOption> options;
  final int correctIndex;

  /// DE → EN when true; EN → DE (reverse) when false.
  final bool promptGerman;
  final Gender? promptGender;
  final bool promptPluralOnly;

  /// The prompt is only heard, not shown (E08 variant).
  final bool audioOnly;
  final String? instruction;

  @override
  ExerciseType get type =>
      audioOnly ? ExerciseType.dictation : ExerciseType.meaningChoice;

  @override
  String? get promptAudio => promptGerman ? feedback.speak : null;

  @override
  MeaningChoiceExercise withFeedback(FeedbackInfo feedback) =>
      MeaningChoiceExercise(
        itemId: itemId,
        card: card,
        feedback: feedback,
        prompt: prompt,
        options: options,
        correctIndex: correctIndex,
        promptGerman: promptGerman,
        promptGender: promptGender,
        promptPluralOnly: promptPluralOnly,
        audioOnly: audioOnly,
        instruction: instruction,
      );

  @override
  List<Object?> get props => [...super.props, prompt, options, correctIndex];
}

/// How a typed production answer is graded.
enum ProductionShape {
  /// der/die/das + Noun.
  nounWithArticle,

  /// A single word or infinitive; case-insensitive.
  word,

  /// A pronoun where case carries meaning (formal Sie).
  pronoun,

  /// A phrase or sentence.
  phrase,
}

/// E03: English → type the German.
final class TypedProductionExercise extends Exercise {
  const TypedProductionExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.item,
    required this.prompt,
    required this.shape,
    required this.accepted,
    this.categoryHint,
    this.hintMask,
  });

  final ContentItem item;
  final String prompt;
  final ProductionShape shape;
  final List<String> accepted;
  final String? categoryHint;

  /// First letter + letter count, e.g. `d__ K___`.
  final String? hintMask;

  @override
  ExerciseType get type => ExerciseType.typedProduction;

  @override
  bool get typedGerman => true;

  @override
  TypedProductionExercise withFeedback(FeedbackInfo feedback) =>
      TypedProductionExercise(
        itemId: itemId,
        card: card,
        feedback: feedback,
        item: item,
        prompt: prompt,
        shape: shape,
        accepted: accepted,
        categoryHint: categoryHint,
        hintMask: hintMask,
      );

  @override
  List<Object?> get props => [...super.props, prompt, accepted];
}

/// E04: der · die · das.
final class ArticleExercise extends Exercise {
  const ArticleExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.noun,
    this.sprint = false,
  });

  final Noun noun;

  /// Mature cards chain in sprint mode (still untimed).
  final bool sprint;

  /// Index into der/die/das (plural-only nouns: die).
  int get correctIndex => switch (noun.gender) {
    Gender.masculine => 0,
    Gender.feminine || null => 1,
    Gender.neuter => 2,
  };

  @override
  ExerciseType get type => ExerciseType.article;

  @override
  ArticleExercise withFeedback(FeedbackInfo feedback) => ArticleExercise(
    itemId: itemId,
    card: card,
    feedback: feedback,
    noun: noun,
    sprint: sprint,
  );

  @override
  List<Object?> get props => [...super.props, sprint];
}

/// E05: type the plural (or, on first sight, pick it).
final class PluralExercise extends Exercise {
  const PluralExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.noun,
    this.options = const [],
    this.correctIndex = -1,
  });

  final Noun noun;

  /// Non-empty for the multiple-choice stepping stone.
  final List<String> options;
  final int correctIndex;

  bool get isChoice => options.isNotEmpty;

  @override
  ExerciseType get type => ExerciseType.plural;

  @override
  bool get typedGerman => !isChoice;

  @override
  PluralExercise withFeedback(FeedbackInfo feedback) => PluralExercise(
    itemId: itemId,
    card: card,
    feedback: feedback,
    noun: noun,
    options: options,
    correctIndex: correctIndex,
  );

  @override
  List<Object?> get props => [...super.props, options];
}

/// E05b: singular only / plural only / has both.
final class NumberCheckExercise extends Exercise {
  const NumberCheckExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.noun,
  });

  final Noun noun;

  static const options = ['Singular only', 'Plural only', 'Has both'];

  int get correctIndex => switch (noun.number) {
    NounNumber.singularOnly => 0,
    NounNumber.pluralOnly => 1,
    NounNumber.both => 2,
  };

  @override
  ExerciseType get type => ExerciseType.numberCheck;

  @override
  NumberCheckExercise withFeedback(FeedbackInfo feedback) =>
      NumberCheckExercise(
        itemId: itemId,
        card: card,
        feedback: feedback,
        noun: noun,
      );
}

/// What fills the gap of a cloze.
enum ClozeShape { nounPhrase, noun, verbForm }

/// E07: a sentence with a gap.
final class ClozeExercise extends Exercise {
  const ClozeExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.before,
    required this.after,
    required this.answer,
    required this.english,
    required this.shape,
    this.hint,
    this.noun,
    this.verb,
    this.person,
  });

  final String before;
  final String after;

  /// The exact gapped text.
  final String answer;
  final String english;
  final ClozeShape shape;

  /// Shown next to the gap, e.g. `(lesen)`.
  final String? hint;
  final Noun? noun;
  final Verb? verb;
  final Person? person;

  String get fullSentence => '$before$answer$after';

  @override
  ExerciseType get type => ExerciseType.cloze;

  @override
  bool get typedGerman => true;

  @override
  ClozeExercise withFeedback(FeedbackInfo feedback) => ClozeExercise(
    itemId: itemId,
    card: card,
    feedback: feedback,
    before: before,
    after: after,
    answer: answer,
    english: english,
    shape: shape,
    hint: hint,
    noun: noun,
    verb: verb,
    person: person,
  );

  @override
  List<Object?> get props => [...super.props, before, answer, after];
}
