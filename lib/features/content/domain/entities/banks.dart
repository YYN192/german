import 'package:equatable/equatable.dart';

import 'package:stufe/core/text/tokens.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';

/// An alternative answer with the reason it is (almost) wrong.
final class AnnotatedAnswer extends Equatable {
  const AnnotatedAnswer({required this.text, required this.reason});

  final String text;
  final String reason;

  @override
  List<Object?> get props => [text, reason];
}

/// A curated sentence (§9.7.6) for cloze, the sentence builder and
/// translation. Never generated at runtime.
final class SentenceEntry extends Equatable {
  const SentenceEntry({
    required this.id,
    required this.de,
    required this.en,
    this.accepted = const [],
    this.almost = const [],
    this.mistakes = const [],
    this.verbId,
    this.person,
    this.nounIds = const [],
    this.builder = false,
    this.clozeOnly = false,
  });

  final String id;

  /// Canonical German.
  final String de;
  final String en;

  /// Other correct translations.
  final List<String> accepted;

  /// Answers graded "almost", with the reason.
  final List<AnnotatedAnswer> almost;

  /// Known mistakes, graded wrong with a specific reason.
  final List<AnnotatedAnswer> mistakes;

  /// The verb form this sentence practises.
  final String? verbId;
  final Person? person;
  final List<String> nounIds;

  /// Used by the sentence builder (E26), where word order is the point.
  final bool builder;

  /// Only used for verb cloze (extra handout sentences).
  final bool clozeOnly;

  List<String> get allAccepted => [de, ...accepted];

  @override
  List<Object?> get props => [id];
}

/// A sentence whose direct object is a lesson noun or a personal pronoun
/// (E28): the gap is the article before the noun, or the pronoun itself.
final class CaseSentence extends Equatable {
  const CaseSentence({
    required this.id,
    required this.de,
    required this.en,
    this.nounId,
    this.pronounId,
    required this.gap,
    this.verbId,
    this.person,
  });

  final String id;
  final String de;
  final String en;

  /// The object: a noun, or else a pronoun.
  final String? nounId;
  final String? pronounId;

  String get targetId => nounId ?? pronounId!;

  /// The article in front of the noun (den, eine, …), or the object
  /// pronoun (mich, ihn, …), exactly as written.
  final String gap;
  final String? verbId;
  final Person? person;

  /// The article family of a noun object; null for a pronoun (and for a
  /// malformed gap, which the integrity test catches).
  ArticleKind? get kind => nounId == null ? null : ArticleKind.ofForm(gap);

  @override
  List<Object?> get props => [id];
}

/// What an error-bank entry practises, when it is more than its item's
/// gender or verb form.
enum ErrorGrammar { accusative, perfekt }

/// One entry of the "spot the error" bank (§9.7.7).
final class ErrorEntry extends Equatable {
  const ErrorEntry({
    required this.id,
    required this.sentence,
    required this.correct,
    required this.reason,
    this.wrongToken,
    this.fix,
    this.verbId,
    this.person,
    this.nounId,
    this.phraseId,
    this.grammar,
  });

  final String id;
  final String sentence;

  /// True when the sentence has no error.
  final bool correct;
  final String reason;
  final String? wrongToken;
  final String? fix;
  final String? verbId;
  final Person? person;
  final String? nounId;
  final String? phraseId;

  /// Set for entries that belong to a grammar facet of their item (the
  /// accusative, the Perfekt): only that facet's cards use them.
  final ErrorGrammar? grammar;

  /// The sentence with the wrong word replaced by the fix.
  String get corrected {
    if (correct || wrongToken == null || fix == null) {
      return sentence;
    }
    final span = findToken(sentence, wrongToken!);
    if (span == null) {
      return sentence;
    }
    return sentence.replaceRange(span.start, span.end, fix!);
  }

  @override
  List<Object?> get props => [id];
}

/// E17: replace the subject with a pronoun.
final class PronounSwap extends Equatable {
  const PronounSwap({
    required this.id,
    required this.sentence,
    required this.subject,
    required this.answer,
    required this.pronounId,
    this.nounId,
  });

  final String id;
  final String sentence;

  /// The noun phrase at the start of [sentence] to replace.
  final String subject;

  /// Expected pronoun, sentence-initial capital (Er, Sie, Es …).
  final String answer;
  final String pronounId;
  final String? nounId;

  /// The sentence after the subject, e.g. `ist neu.`
  String get rest => sentence.substring(subject.length).trim();

  @override
  List<Object?> get props => [id];
}

/// E19a: who are you talking to? → du / ihr / Sie.
final class Situation extends Equatable {
  const Situation({
    required this.id,
    required this.situation,
    required this.answer,
    required this.reason,
  });

  final String id;
  final String situation;
  final String answer;
  final String reason;

  @override
  List<Object?> get props => [id];
}

/// Which sie is meant?
enum SieMeaning { she, they, formal }

/// E18 variant: a sentence plus context → she / they / you (formal).
final class SubjectContext extends Equatable {
  const SubjectContext({
    required this.id,
    required this.sentence,
    required this.context,
    required this.meaning,
    this.added = false,
  });

  final String id;
  final String sentence;
  final String context;
  final SieMeaning meaning;
  final bool added;

  @override
  List<Object?> get props => [id];
}

/// E24: umbrella + male + female + young.
final class AnimalFamily extends Equatable {
  const AnimalFamily({
    required this.id,
    required this.umbrellaId,
    required this.maleId,
    required this.femaleId,
    required this.youngId,
  });

  final String id;
  final String umbrellaId;
  final String maleId;
  final String femaleId;
  final String youngId;

  List<String> get memberIds => [maleId, femaleId, youngId];

  @override
  List<Object?> get props => [id];
}

/// E20c: the course's part-of-day bands.
final class TimeBand extends Equatable {
  const TimeBand({
    required this.fromHour,
    required this.toHour,
    required this.itemId,
  });

  final int fromHour;

  /// Exclusive; smaller than [fromHour] when the band wraps midnight.
  final int toHour;
  final String itemId;

  bool contains(int hour) => fromHour < toHour
      ? hour >= fromHour && hour < toHour
      : hour >= fromHour || hour < toHour;

  @override
  List<Object?> get props => [fromHour, toHour, itemId];
}
