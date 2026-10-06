part of 'exercise.dart';

/// E06: predict the article from a rule, including for unseen (transfer)
/// nouns and exception traps.
final class GenderRuleExercise extends Exercise {
  const GenderRuleExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.noun,
    required this.rule,
    this.suffixStart,
    this.isTrap = false,
  });

  final Noun noun;
  final GenderRule rule;

  /// Where the rule's suffix starts in the lemma (highlighted), if any.
  final int? suffixStart;

  /// The noun breaks the rule (an exception, ~25% of items).
  final bool isTrap;

  int get correctIndex => switch (noun.gender) {
    Gender.masculine => 0,
    Gender.feminine || null => 1,
    Gender.neuter => 2,
  };

  @override
  ExerciseType get type => ExerciseType.genderRule;

  @override
  GenderRuleExercise withFeedback(FeedbackInfo feedback) => GenderRuleExercise(
    itemId: itemId,
    card: card,
    feedback: feedback,
    noun: noun,
    rule: rule,
    suffixStart: suffixStart,
    isTrap: isTrap,
  );

  @override
  List<Object?> get props => [...super.props, noun.id, rule.id, isTrap];
}

/// E13: type the whole present-tense table.
final class ConjugationGridExercise extends Exercise {
  const ConjugationGridExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.verb,
  });

  final Verb verb;

  @override
  ExerciseType get type => ExerciseType.conjugationGrid;

  @override
  bool get typedGerman => true;

  @override
  ConjugationGridExercise withFeedback(FeedbackInfo feedback) =>
      ConjugationGridExercise(
        itemId: itemId,
        card: card,
        feedback: feedback,
        verb: verb,
      );

  @override
  List<Object?> get props => [...super.props, verb.id];
}

/// E14: `du + lesen` → `liest`.
final class QuickConjugateExercise extends Exercise {
  const QuickConjugateExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.verb,
    required this.person,
  });

  final Verb verb;
  final Person person;

  @override
  ExerciseType get type => ExerciseType.quickConjugate;

  @override
  bool get typedGerman => true;

  @override
  QuickConjugateExercise withFeedback(FeedbackInfo feedback) =>
      QuickConjugateExercise(
        itemId: itemId,
        card: card,
        feedback: feedback,
        verb: verb,
        person: person,
      );

  @override
  List<Object?> get props => [...super.props, verb.id, person];
}

/// E15: which rule applies? Then the one form that rule changes.
final class VerbGroupSortExercise extends Exercise {
  const VerbGroupSortExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.verb,
    required this.person,
  });

  final Verb verb;

  /// The cell the rule changes, asked right after the group.
  final Person person;

  static const groups = VerbGroup.values;

  int get correctGroup => groups.indexOf(verb.group);

  @override
  ExerciseType get type => ExerciseType.verbGroupSort;

  @override
  bool get typedGerman => true;

  @override
  VerbGroupSortExercise withFeedback(FeedbackInfo feedback) =>
      VerbGroupSortExercise(
        itemId: itemId,
        card: card,
        feedback: feedback,
        verb: verb,
        person: person,
      );

  @override
  List<Object?> get props => [...super.props, verb.id, person];
}

/// E16: tap the wrong word (or "All correct"), then fix it.
final class SpotErrorExercise extends Exercise {
  const SpotErrorExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.entry,
    required this.tokens,
  });

  final ErrorEntry entry;

  /// The sentence's words, in order.
  final List<String> tokens;

  /// Index of the wrong token, or null when the sentence is correct.
  int? get wrongIndex =>
      entry.correct ? null : tokens.indexOf(entry.wrongToken!);

  @override
  ExerciseType get type => ExerciseType.spotError;

  @override
  bool get typedGerman => true;

  @override
  SpotErrorExercise withFeedback(FeedbackInfo feedback) => SpotErrorExercise(
    itemId: itemId,
    card: card,
    feedback: feedback,
    entry: entry,
    tokens: tokens,
  );

  @override
  List<Object?> get props => [...super.props, entry.id];
}

/// E17: replace the subject with a pronoun.
final class PronounSwapExercise extends Exercise {
  const PronounSwapExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.swap,
  });

  final PronounSwap swap;

  @override
  ExerciseType get type => ExerciseType.pronounSwap;

  @override
  bool get typedGerman => true;

  @override
  PronounSwapExercise withFeedback(FeedbackInfo feedback) =>
      PronounSwapExercise(
        itemId: itemId,
        card: card,
        feedback: feedback,
        swap: swap,
      );

  @override
  List<Object?> get props => [...super.props, swap.id];
}

/// The nine subject labels of E18.
enum Subject {
  ich('ich', Person.ich),
  du('du', Person.du),
  er('er', Person.erSieEs),
  sieShe('sie (she)', Person.erSieEs),
  es('es', Person.erSieEs),
  wir('wir', Person.wir),
  ihr('ihr', Person.ihr),
  sieThey('sie (they)', Person.sieSie),
  sieFormal('Sie (formal)', Person.sieSie);

  const Subject(this.label, this.person);
  final String label;
  final Person person;
}

/// E18: which subjects could go with this verb form? Or, in context, which
/// *sie* is meant?
final class WhoCouldItBeExercise extends Exercise {
  const WhoCouldItBeExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    this.verb,
    this.form,
    this.context,
  });

  /// Mode (a): a bare verb form.
  final Verb? verb;
  final String? form;

  /// Mode (b): a sentence in context → she / they / you (formal).
  final SubjectContext? context;

  static const meanings = ['she', 'they', 'you (formal)'];

  bool get isContext => context != null;

  /// Mode (a): every subject whose form equals [form].
  Set<int> get correctSubjects => {
    for (final s in Subject.values)
      if (verb!.accepted(s.person).contains(form)) s.index,
  };

  int get correctMeaning => switch (context!.meaning) {
    SieMeaning.she => 0,
    SieMeaning.they => 1,
    SieMeaning.formal => 2,
  };

  @override
  ExerciseType get type => ExerciseType.whoCouldItBe;

  @override
  WhoCouldItBeExercise withFeedback(FeedbackInfo feedback) =>
      WhoCouldItBeExercise(
        itemId: itemId,
        card: card,
        feedback: feedback,
        verb: verb,
        form: form,
        context: context,
      );

  @override
  List<Object?> get props => [...super.props, verb?.id, form, context?.id];
}

/// E19: du or Sie? (a) a situation → du / ihr / Sie; (b) transform a
/// phrase between informal and formal.
final class RegisterExercise extends Exercise {
  const RegisterExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    this.situation,
    this.from,
    this.to,
  });

  final Situation? situation;

  /// Mode (b): transform [from] into its pair [to].
  final Phrase? from;
  final Phrase? to;

  static const addressOptions = ['du', 'ihr', 'Sie'];

  bool get isSituation => situation != null;

  int get correctIndex => addressOptions.indexOf(situation!.answer);

  @override
  ExerciseType get type => ExerciseType.register;

  @override
  bool get typedGerman => !isSituation;

  @override
  RegisterExercise withFeedback(FeedbackInfo feedback) => RegisterExercise(
    itemId: itemId,
    card: card,
    feedback: feedback,
    situation: situation,
    from: from,
    to: to,
  );

  @override
  List<Object?> get props => [...super.props, situation?.id, from?.id, to?.id];
}

/// E20a (and E19c): put a sequence in order.
final class SequenceOrderExercise extends Exercise {
  const SequenceOrderExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.set,
    required this.labels,
    required this.shuffled,
  });

  final SequenceSet set;

  /// Labels in the correct order.
  final List<String> labels;

  /// The order the tiles start in (indices into [labels]).
  final List<int> shuffled;

  @override
  ExerciseType get type => set.topicIds.contains('du_sie')
      ? ExerciseType.register
      : ExerciseType.sequence;

  @override
  SequenceOrderExercise withFeedback(FeedbackInfo feedback) =>
      SequenceOrderExercise(
        itemId: itemId,
        card: card,
        feedback: feedback,
        set: set,
        labels: labels,
        shuffled: shuffled,
      );

  @override
  List<Object?> get props => [...super.props, set.id, shuffled];
}

/// E20b: what comes after X? (the article is optional; if typed it must be
/// right).
final class NextInSequenceExercise extends Exercise {
  const NextInSequenceExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.previous,
    required this.answer,
  });

  final String previous;
  final Noun answer;

  @override
  ExerciseType get type => ExerciseType.sequence;

  @override
  bool get typedGerman => true;

  @override
  NextInSequenceExercise withFeedback(FeedbackInfo feedback) =>
      NextInSequenceExercise(
        itemId: itemId,
        card: card,
        feedback: feedback,
        previous: previous,
        answer: answer,
      );

  @override
  List<Object?> get props => [...super.props, previous, answer.id];
}

/// E20c: a clock time → the part of day, with its article.
final class TimeOfDayExercise extends Exercise {
  const TimeOfDayExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.hour,
    required this.minute,
    required this.answer,
  });

  final int hour;
  final int minute;
  final Noun answer;

  String get clock =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  @override
  ExerciseType get type => ExerciseType.sequence;

  @override
  bool get typedGerman => true;

  @override
  TimeOfDayExercise withFeedback(FeedbackInfo feedback) => TimeOfDayExercise(
    itemId: itemId,
    card: card,
    feedback: feedback,
    hour: hour,
    minute: minute,
    answer: answer,
  );

  @override
  List<Object?> get props => [...super.props, hour, minute, answer.id];
}

/// E21: the compass (tap the point, or name a highlighted point).
final class CompassExercise extends Exercise {
  const CompassExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.points,
    required this.target,
    required this.tap,
  });

  /// The eight direction nouns clockwise from north.
  final List<Noun> points;

  /// Index into [points].
  final int target;

  /// Tap mode (given the German) vs. type mode (given the point).
  final bool tap;

  Noun get answer => points[target];

  @override
  ExerciseType get type => ExerciseType.compass;

  @override
  bool get typedGerman => !tap;

  @override
  CompassExercise withFeedback(FeedbackInfo feedback) => CompassExercise(
    itemId: itemId,
    card: card,
    feedback: feedback,
    points: points,
    target: target,
    tap: tap,
  );

  @override
  List<Object?> get props => [...super.props, target, tap];
}

/// E22: tap every word that needs a capital letter.
final class CapitalisationExercise extends Exercise {
  const CapitalisationExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.words,
    required this.capitals,
    required this.english,
  });

  /// The sentence's words as written correctly.
  final List<String> words;

  /// Indices of the words that start with a capital.
  final Set<int> capitals;
  final String english;

  @override
  ExerciseType get type => ExerciseType.capitalisation;

  @override
  CapitalisationExercise withFeedback(FeedbackInfo feedback) =>
      CapitalisationExercise(
        itemId: itemId,
        card: card,
        feedback: feedback,
        words: words,
        capitals: capitals,
        english: english,
      );

  @override
  List<Object?> get props => [...super.props, words];
}

/// E23: a verb or adjective → the noun (das + capital letter).
final class NominaliseExercise extends Exercise {
  const NominaliseExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.source,
    required this.noun,
  });

  final String source;
  final Noun noun;

  @override
  ExerciseType get type => ExerciseType.nominalise;

  @override
  bool get typedGerman => true;

  @override
  NominaliseExercise withFeedback(FeedbackInfo feedback) => NominaliseExercise(
    itemId: itemId,
    card: card,
    feedback: feedback,
    source: source,
    noun: noun,
  );

  @override
  List<Object?> get props => [...super.props, noun.id];
}

/// E24: the male, female and young of an animal, each with its article.
final class AnimalFamilyExercise extends Exercise {
  const AnimalFamilyExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.umbrella,
    required this.members,
  });

  final Noun umbrella;

  /// Male, female, young.
  final List<Noun> members;

  static const slots = ['Male', 'Female', 'Young'];

  @override
  ExerciseType get type => ExerciseType.animalFamily;

  @override
  bool get typedGerman => true;

  @override
  AnimalFamilyExercise withFeedback(FeedbackInfo feedback) =>
      AnimalFamilyExercise(
        itemId: itemId,
        card: card,
        feedback: feedback,
        umbrella: umbrella,
        members: members,
      );

  @override
  List<Object?> get props => [...super.props, umbrella.id];
}

/// E25: "I'm from Switzerland." → the whole chunk.
final class CountryChunkExercise extends Exercise {
  const CountryChunkExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.chunk,
  });

  final Chunk chunk;

  @override
  ExerciseType get type => ExerciseType.countryChunk;

  @override
  bool get typedGerman => true;

  @override
  CountryChunkExercise withFeedback(FeedbackInfo feedback) =>
      CountryChunkExercise(
        itemId: itemId,
        card: card,
        feedback: feedback,
        chunk: chunk,
      );

  @override
  List<Object?> get props => [...super.props, chunk.id];
}

/// E26: arrange word tiles (scaffold only; always followed by E27).
final class SentenceBuilderExercise extends Exercise {
  const SentenceBuilderExercise({
    required super.itemId,
    super.feedback,
    required this.sentence,
    required this.tiles,
  }) : super(card: null);

  final SentenceEntry sentence;

  /// Shuffled word tiles.
  final List<String> tiles;

  @override
  ExerciseType get type => ExerciseType.sentenceBuilder;

  @override
  SentenceBuilderExercise withFeedback(FeedbackInfo feedback) =>
      SentenceBuilderExercise(
        itemId: itemId,
        feedback: feedback,
        sentence: sentence,
        tiles: tiles,
      );

  @override
  List<Object?> get props => [...super.props, sentence.id, tiles];
}

/// E27: English → type the German sentence.
final class TranslateSentenceExercise extends Exercise {
  const TranslateSentenceExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.sentence,
    this.verb,
  });

  final SentenceEntry sentence;
  final Verb? verb;

  @override
  ExerciseType get type => ExerciseType.translate;

  @override
  bool get typedGerman => true;

  @override
  TranslateSentenceExercise withFeedback(FeedbackInfo feedback) =>
      TranslateSentenceExercise(
        itemId: itemId,
        card: card,
        feedback: feedback,
        sentence: sentence,
        verb: verb,
      );

  @override
  List<Object?> get props => [...super.props, sentence.id];
}

/// What the E28 view needs from either accusative exercise: a sentence
/// with one gap, a hint (the subject form) and the choice options.
mixin AccusativeGap {
  CaseSentence get sentence;

  /// Pick from [options] (first sight) instead of typing.
  bool get choice;

  /// The gap, exactly as written.
  String get answer => sentence.gap;

  /// The sentence before and after the gap.
  String get before;
  String get after => sentence.de.substring(before.length + answer.length);

  /// The subject form, shown as `(der Mond)` or `(ich)`.
  String get hint;
  List<String> get options;
  int get correctIndex => options.indexOf(answer);
}

/// E28: the article of a direct object (den, einen, keinen …). Masculine
/// changes; feminine, neuter and plural are the traps.
final class AccusativeExercise extends Exercise with AccusativeGap {
  const AccusativeExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.sentence,
    required this.noun,
    required this.choice,
  });

  @override
  final CaseSentence sentence;
  final Noun noun;

  @override
  final bool choice;

  ArticleKind get kind => sentence.kind!;

  @override
  String get before =>
      sentence.de.substring(0, sentence.de.indexOf('$answer ${noun.lemma}'));

  /// The noun as a subject: `der Mond`, `ein Apfel`.
  String get nominativePhrase =>
      '${kind.nominative(noun.gender) ?? ''} ${noun.lemma}'.trim();

  @override
  String get hint => nominativePhrase;

  /// Every form of the article kind, so the options never give it away.
  @override
  List<String> get options => kind.forms;

  @override
  int get correctIndex => options.indexOf(answer.toLowerCase());

  @override
  ExerciseType get type => ExerciseType.accusative;

  @override
  bool get typedGerman => !choice;

  @override
  AccusativeExercise withFeedback(FeedbackInfo feedback) => AccusativeExercise(
    itemId: itemId,
    card: card,
    feedback: feedback,
    sentence: sentence,
    noun: noun,
    choice: choice,
  );

  @override
  List<Object?> get props => [...super.props, sentence.id, choice];
}

/// E28 for a personal pronoun as the object: ich → mich, er → ihn; sie, es
/// and Sie stay the same.
final class AccusativePronounExercise extends Exercise with AccusativeGap {
  const AccusativePronounExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.sentence,
    required this.pronoun,
    required this.choice,
    required this.options,
  });

  @override
  final CaseSentence sentence;
  final PronounItem pronoun;

  @override
  final bool choice;

  /// The object form, the subject form and a few other object pronouns.
  @override
  final List<String> options;

  @override
  String get before {
    final m = RegExp(
      '(?<!\\p{L})${RegExp.escape(answer)}(?!\\p{L})',
      unicode: true,
    ).firstMatch(sentence.de);
    return sentence.de.substring(0, m!.start);
  }

  @override
  String get hint => pronoun.pronoun;

  @override
  ExerciseType get type => ExerciseType.accusative;

  @override
  bool get typedGerman => !choice;

  @override
  AccusativePronounExercise withFeedback(FeedbackInfo feedback) =>
      AccusativePronounExercise(
        itemId: itemId,
        card: card,
        feedback: feedback,
        sentence: sentence,
        pronoun: pronoun,
        choice: choice,
        options: options,
      );

  @override
  List<Object?> get props => [...super.props, sentence.id, choice, options];
}

/// E29: a verb in the Perfekt for one person: the auxiliary (haben or sein,
/// conjugated) and the Partizip II. First sight picks the auxiliary only.
final class PerfektExercise extends Exercise {
  const PerfektExercise({
    required super.itemId,
    required super.card,
    super.feedback,
    required this.verb,
    required this.person,
    required this.haben,
    required this.sein,
    required this.choice,
  });

  final Verb verb;
  final Person person;

  /// The two auxiliaries, conjugated for [person] (habe / bin).
  final String haben;
  final String sein;

  /// Pick haben or sein instead of typing both parts.
  final bool choice;

  String get participle => verb.principalParts!.partizip2;

  bool get takesSein => verb.principalParts!.auxiliary == 'sein';

  String get auxiliary => takesSein ? sein : haben;

  /// The choice options, haben first.
  List<String> get options => [haben, sein];

  int get correctIndex => takesSein ? 1 : 0;

  /// `ich habe gelernt`
  String get answerPhrase => '${person.shortPronoun} $auxiliary $participle';

  @override
  ExerciseType get type => ExerciseType.perfekt;

  @override
  bool get typedGerman => !choice;

  @override
  PerfektExercise withFeedback(FeedbackInfo feedback) => PerfektExercise(
    itemId: itemId,
    card: card,
    feedback: feedback,
    verb: verb,
    person: person,
    haben: haben,
    sein: sein,
    choice: choice,
  );

  @override
  List<Object?> get props => [...super.props, person, choice];
}
