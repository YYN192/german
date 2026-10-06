import 'package:equatable/equatable.dart';

import 'package:stufe/features/content/domain/entities/enums.dart';

/// An immutable piece of curriculum loaded from JSON (§4.1, §8).
sealed class ContentItem extends Equatable {
  const ContentItem({
    required this.id,
    required this.topicIds,
    required this.english,
    this.englishAlternatives = const [],
  });

  /// Stable, kebab-case, never reused: 'noun-kind', 'verb-lesen'.
  final String id;
  final List<String> topicIds;
  final String english;
  final List<String> englishAlternatives;

  /// Every English gloss (main + alternatives).
  List<String> get allEnglish => [english, ...englishAlternatives];

  /// The German text that represents this item in lists and prompts.
  String get display;

  /// Text handed to TTS (letters speak their name, nouns their article).
  String get spoken => display;

  /// False when [spoken] is not German (gender rules and sequences show
  /// their English title), so nothing may speak it with a German voice.
  bool get hasGermanSpeech => true;

  /// True for items that exist only to test transfer (never scheduled).
  bool get isTransferOnly => false;

  @override
  List<Object?> get props => [id];
}

/// An example sentence with the gaps that are fair to cloze (§5 E07).
final class ExampleSentence extends Equatable {
  const ExampleSentence({
    required this.de,
    required this.en,
    this.clozeGaps = const [],
    this.added = false,
  });

  final String de;
  final String en;

  /// Exact substrings of [de] that may be gapped.
  final List<String> clozeGaps;

  /// Sentence written for Stufe (not from the source material).
  final bool added;

  @override
  List<Object?> get props => [de, en, clozeGaps, added];
}

final class Noun extends ContentItem {
  const Noun({
    required super.id,
    required super.topicIds,
    required super.english,
    super.englishAlternatives,
    required this.lemma,
    required this.gender,
    required this.number,
    this.plural,
    this.pluralAlternatives = const [],
    this.pluralPattern = PluralPattern.notApplicable,
    this.practisePlural = true,
    this.hint,
    this.examples = const [],
    this.ruleIds = const [],
    this.transferOnly = false,
    this.properNoun = false,
    this.usuallyNoArticle = false,
    this.notes,
    this.added = false,
    this.nominalisedFrom,
    this.userMade = false,
  });

  final String lemma;

  /// Null only for plural-only nouns (die Eltern, die USA).
  final Gender? gender;
  final NounNumber number;
  final String? plural;
  final List<String> pluralAlternatives;
  final PluralPattern pluralPattern;

  /// False for "(P)" nouns whose plural is not practised.
  final bool practisePlural;

  /// Category hint when the English alone is ambiguous.
  final String? hint;
  final List<ExampleSentence> examples;
  final List<String> ruleIds;
  final bool transferOnly;
  final bool properNoun;
  final bool usuallyNoArticle;
  final String? notes;
  final bool added;

  /// For nominalised nouns: the verb or adjective they come from.
  final String? nominalisedFrom;

  /// Learner-made card (§6.6).
  final bool userMade;

  @override
  bool get isTransferOnly => transferOnly;

  bool get isPluralOnly => number == NounNumber.pluralOnly;

  /// The article used in the singular (plural-only nouns: die).
  String get article => gender?.article ?? 'die';

  String get withArticle => '$article $lemma';

  @override
  String get display => withArticle;

  /// Whether the plural facet exists for this noun.
  bool get hasPractisedPlural =>
      number == NounNumber.both && practisePlural && plural != null;

  /// All accepted plural forms (canonical first).
  List<String> get allPlurals => [?plural, ...pluralAlternatives];

  /// Proper nouns (brands, mountains, countries) only train their gender.
  bool get genderOnly => properNoun;
}

final class Verb extends ContentItem {
  const Verb({
    required super.id,
    required super.topicIds,
    required super.english,
    super.englishAlternatives,
    required this.infinitive,
    required this.group,
    required this.present,
    this.overrides = const {},
    this.principalParts,
    this.meaningOnly = false,
    this.transferOnly = false,
    this.examples = const [],
    this.notes,
  });

  final String infinitive;
  final VerbGroup group;

  /// Accepted forms per person; the first is canonical.
  final Map<Person, List<String>> present;

  /// Cells the rule engine cannot derive (nehmen: nimmst, nimmt).
  final Map<Person, String> overrides;
  final PrincipalParts? principalParts;

  /// möchten, müssen: meaning only in Unit 1.
  final bool meaningOnly;
  final bool transferOnly;
  final List<ExampleSentence> examples;
  final String? notes;

  @override
  bool get isTransferOnly => transferOnly;

  @override
  String get display => infinitive;

  String form(Person person) => present[person]!.first;

  List<String> accepted(Person person) => present[person]!;
}

final class PrincipalParts extends Equatable {
  const PrincipalParts({
    required this.praeteritum,
    required this.partizip2,
    required this.auxiliary,
  });

  final String praeteritum;
  final String partizip2;
  final String auxiliary;

  @override
  List<Object?> get props => [praeteritum, partizip2, auxiliary];
}

final class Word extends ContentItem {
  const Word({
    required super.id,
    required super.topicIds,
    required super.english,
    super.englishAlternatives,
    required this.german,
    required this.pos,
    this.examples = const [],
  });

  final String german;
  final WordPos pos;
  final List<ExampleSentence> examples;

  @override
  String get display => german;
}

final class Letter extends ContentItem {
  const Letter({
    required super.id,
    required super.topicIds,
    required super.english,
    required this.glyph,
    required this.spokenName,
    required this.ipa,
    required this.hint,
    this.confusableIds = const [],
  });

  final String glyph;

  /// What TTS speaks: never the raw glyph (§7.1).
  final String spokenName;
  final String ipa;
  final String hint;
  final List<String> confusableIds;

  @override
  String get display => glyph;

  @override
  String get spoken => spokenName;
}

/// A word with the part that demonstrates a sound highlighted.
final class MarkedWord extends Equatable {
  const MarkedWord({
    required this.text,
    required this.start,
    required this.end,
  });

  /// Parses `Ta[g]` into text `Tag` with the `g` highlighted.
  factory MarkedWord.parse(String marked) {
    final open = marked.indexOf('[');
    final close = marked.indexOf(']');
    if (open < 0 || close < open) {
      throw FormatException('No [highlight] in "$marked"');
    }
    final text = marked.replaceAll('[', '').replaceAll(']', '');
    return MarkedWord(text: text, start: open, end: close - 1);
  }

  final String text;
  final int start;
  final int end;

  String get before => text.substring(0, start);
  String get highlight => text.substring(start, end);
  String get after => text.substring(end);

  @override
  List<Object?> get props => [text, start, end];
}

final class SoundRule extends ContentItem {
  const SoundRule({
    required super.id,
    required super.topicIds,
    required super.english,
    required this.spelling,
    required this.position,
    required this.ipa,
    required this.hint,
    required this.examples,
    this.length,
    this.confusableIds = const [],
  });

  final String spelling;
  final SoundPosition position;
  final String ipa;
  final String hint;
  final List<MarkedWord> examples;

  /// Set for vowel rules that come in long/short pairs.
  final VowelLength? length;
  final List<String> confusableIds;

  @override
  String get display => spelling;

  @override
  String get spoken => examples.first.text;
}

final class MinimalPair extends ContentItem {
  const MinimalPair({
    required super.id,
    required super.topicIds,
    required super.english,
    required this.a,
    required this.b,
    required this.aEnglish,
    required this.bEnglish,
    required this.contrast,
    required this.soundRuleId,
    required this.aIsLessonWord,
    required this.bIsLessonWord,
    this.wideEdit = false,
  });

  final String a;
  final String b;
  final String aEnglish;
  final String bEnglish;
  final String contrast;
  final String soundRuleId;
  final bool aIsLessonWord;
  final bool bIsLessonWord;

  /// The pair differs by more than two edits on purpose (Buch/Bücher).
  final bool wideEdit;

  @override
  String get display => '$a / $b';
}

final class GenderRule extends ContentItem {
  const GenderRule({
    required super.id,
    required super.topicIds,
    required super.english,
    required this.gender,
    required this.reliability,
    this.suffixes = const [],
    this.exampleNounIds = const [],
    this.exceptionNounIds = const [],
    this.note,
  });

  /// Null for the capitalisation rule, which is not about gender.
  final Gender? gender;
  final Reliability reliability;
  final List<String> suffixes;
  final List<String> exampleNounIds;
  final List<String> exceptionNounIds;
  final String? note;

  @override
  String get display => english;

  @override
  bool get hasGermanSpeech => false;

  /// The suffix of [lemma] this rule is about, if any (longest match).
  String? suffixOf(String lemma) {
    final lower = lemma.toLowerCase();
    String? best;
    for (final s in suffixes) {
      if (lower.endsWith(s) && (best == null || s.length > best.length)) {
        best = s;
      }
    }
    return best;
  }
}

final class Phrase extends ContentItem {
  const Phrase({
    required super.id,
    required super.topicIds,
    required super.english,
    required this.german,
    required this.register,
    this.pairId,
    this.accepted = const [],
  });

  final String german;
  final Register register;
  final String? pairId;

  /// Alternatives accepted besides [german].
  final List<String> accepted;

  List<String> get allAccepted => [german, ...accepted];

  @override
  String get display => german;
}

final class Chunk extends ContentItem {
  const Chunk({
    required super.id,
    required super.topicIds,
    required super.english,
    required this.german,
    this.accepted = const [],
    this.note,
  });

  final String german;
  final List<String> accepted;
  final String? note;

  List<String> get allAccepted => [german, ...accepted];

  @override
  String get display => german;
}

final class SequenceSet extends ContentItem {
  const SequenceSet({
    required super.id,
    required super.topicIds,
    required super.english,
    required this.orderedItemIds,
  });

  final List<String> orderedItemIds;

  @override
  String get display => english;

  @override
  bool get hasGermanSpeech => false;
}

final class PronounItem extends ContentItem {
  const PronounItem({
    required super.id,
    required super.topicIds,
    required super.english,
    super.englishAlternatives,
    required this.pronoun,
    required this.person,
    this.accusative,
  });

  final String pronoun;
  final Person person;

  /// The object form (ich → mich, er → ihn, sie → sie).
  final String? accusative;

  @override
  String get display => pronoun;
}

/// A learner-made front/back card (§6.6): E01 only.
final class FreeCard extends ContentItem {
  const FreeCard({
    required super.id,
    required super.topicIds,
    required super.english,
    required this.front,
  });

  /// The German side.
  final String front;

  /// The English side.
  String get back => english;

  @override
  String get display => front;
}
