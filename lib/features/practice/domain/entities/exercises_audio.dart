part of 'exercise.dart';

/// E08: listen, then type the word (or a short sentence).
final class DictationExercise extends Exercise {
  const DictationExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.text,
    this.sentence = false,
    this.noun,
  });

  /// What is spoken and must be typed.
  final String text;

  /// Sentence mode: graded word by word.
  final bool sentence;

  /// The noun being dictated (capitalisation is graded "almost").
  final Noun? noun;

  @override
  ExerciseType get type => ExerciseType.dictation;

  @override
  bool get typedGerman => true;

  @override
  String? get promptAudio => text;

  @override
  DictationExercise withFeedback(FeedbackInfo feedback) => DictationExercise(
    itemId: itemId,
    card: card,
    feedback: feedback,
    text: text,
    sentence: sentence,
    noun: noun,
  );

  @override
  List<Object?> get props => [...super.props, text, sentence];
}

/// E08 Buchstabieren: the audio spells a word with German letter names.
final class SpellingDictationExercise extends Exercise {
  const SpellingDictationExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.word,
    required this.letterNames,
  });

  final String word;

  /// Spoken one after another with ~600 ms gaps ("Ha", "A", "U", "Es").
  final List<String> letterNames;

  @override
  ExerciseType get type => ExerciseType.spellingDictation;

  @override
  bool get typedGerman => true;

  @override
  SpellingDictationExercise withFeedback(FeedbackInfo feedback) =>
      SpellingDictationExercise(
        itemId: itemId,
        card: card,
        feedback: feedback,
        word: word,
        letterNames: letterNames,
      );

  @override
  List<Object?> get props => [...super.props, word];
}

enum LetterNameMode {
  /// Hear the name → type the letter.
  hearAndType,

  /// See the letter → pick which of 3 audio buttons says its name.
  seeAndPick,
}

/// E09: German letter names.
final class LetterNameExercise extends Exercise {
  const LetterNameExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.letter,
    required this.mode,
    this.options = const [],
    this.correctIndex = 0,
  });

  final Letter letter;
  final LetterNameMode mode;

  /// Letters whose names the audio buttons speak (mode b).
  final List<Letter> options;
  final int correctIndex;

  @override
  ExerciseType get type => ExerciseType.letterName;

  @override
  bool get typedGerman => mode == LetterNameMode.hearAndType;

  @override
  String? get promptAudio =>
      mode == LetterNameMode.hearAndType ? letter.spokenName : null;

  @override
  LetterNameExercise withFeedback(FeedbackInfo feedback) => LetterNameExercise(
    itemId: itemId,
    card: card,
    feedback: feedback,
    letter: letter,
    mode: mode,
    options: options,
    correctIndex: correctIndex,
  );

  @override
  List<Object?> get props => [...super.props, mode, options, correctIndex];
}

/// One answer option of the sound-rule quiz.
final class SoundOption extends Equatable {
  const SoundOption({
    required this.ruleId,
    required this.ipa,
    required this.hint,
    required this.exampleWord,
  });

  final String ruleId;
  final String ipa;
  final String hint;

  /// A *different* word with this sound, played by the option's ▶.
  final String exampleWord;

  @override
  List<Object?> get props => [ruleId, ipa, hint, exampleWord];
}

/// E10: which sound does the highlighted spelling make?
final class SoundRuleExercise extends Exercise {
  const SoundRuleExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.word,
    required this.options,
    required this.correctIndex,
  });

  final MarkedWord word;
  final List<SoundOption> options;
  final int correctIndex;

  @override
  ExerciseType get type => ExerciseType.soundRule;

  @override
  SoundRuleExercise withFeedback(FeedbackInfo feedback) => SoundRuleExercise(
    itemId: itemId,
    card: card,
    feedback: feedback,
    word: word,
    options: options,
    correctIndex: correctIndex,
  );

  @override
  List<Object?> get props => [...super.props, word, options, correctIndex];
}

/// E10b: long or short vowel?
final class VowelLengthExercise extends Exercise {
  const VowelLengthExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.word,
    required this.length,
    required this.cue,
  });

  final MarkedWord word;
  final VowelLength length;

  /// The spelling cue named in the feedback.
  final String cue;

  static const options = ['Long', 'Short'];

  int get correctIndex => length == VowelLength.long ? 0 : 1;

  @override
  ExerciseType get type => ExerciseType.vowelLength;

  @override
  VowelLengthExercise withFeedback(FeedbackInfo feedback) =>
      VowelLengthExercise(
        itemId: itemId,
        card: card,
        feedback: feedback,
        word: word,
        length: length,
        cue: cue,
      );

  @override
  List<Object?> get props => [...super.props, word, length];
}

/// E11: which word of the pair was heard? Played with a random German voice
/// and rate (high-variability training, R7).
final class MinimalPairExercise extends Exercise {
  const MinimalPairExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.pair,
    required this.targetIndex,
  });

  final MinimalPair pair;

  /// 0 = [MinimalPair.a] was played, 1 = [MinimalPair.b].
  final int targetIndex;

  String get target => targetIndex == 0 ? pair.a : pair.b;

  List<String> get options => [pair.a, pair.b];

  @override
  ExerciseType get type => ExerciseType.minimalPair;

  @override
  MinimalPairExercise withFeedback(FeedbackInfo feedback) =>
      MinimalPairExercise(
        itemId: itemId,
        card: card,
        feedback: feedback,
        pair: pair,
        targetIndex: targetIndex,
      );

  @override
  List<Object?> get props => [...super.props, pair.id, targetIndex];
}

enum SayItMode {
  /// English shown: say the German (retrieval first, R4).
  production,

  /// German shown: read it aloud.
  readAloud,
}

/// E12: speak, and see what a recogniser understood. Never graded.
final class SayItExercise extends Exercise {
  const SayItExercise({
    required super.itemId,
    super.feedback,
    required this.prompt,
    required this.accepted,
    required this.mode,
  }) : super(card: null);

  final String prompt;
  final List<String> accepted;
  final SayItMode mode;

  @override
  ExerciseType get type => ExerciseType.sayIt;

  @override
  bool get graded => false;

  @override
  SayItExercise withFeedback(FeedbackInfo feedback) => SayItExercise(
    itemId: itemId,
    feedback: feedback,
    prompt: prompt,
    accepted: accepted,
    mode: mode,
  );

  @override
  List<Object?> get props => [...super.props, prompt, mode];
}
