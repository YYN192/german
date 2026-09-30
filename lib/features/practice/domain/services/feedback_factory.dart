import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';

/// Builds the "why", audio and example shown after an answer (§3.3).
final class FeedbackFactory {
  const FeedbackFactory(this._c);

  final Curriculum _c;

  /// The gender rule a noun follows, or null.
  GenderRule? followedRule(Noun noun) {
    for (final id in noun.ruleIds) {
      final rule = _c.itemOf<GenderRule>(id);
      if (rule != null && !rule.exceptionNounIds.contains(noun.id)) {
        return rule;
      }
    }
    return null;
  }

  /// A rule the noun breaks, or null.
  GenderRule? brokenRule(Noun noun) {
    for (final id in noun.ruleIds) {
      final rule = _c.itemOf<GenderRule>(id);
      if (rule != null && rule.exceptionNounIds.contains(noun.id)) {
        return rule;
      }
    }
    return null;
  }

  /// One sentence explaining the noun's article.
  String? genderReason(Noun noun) {
    final broken = brokenRule(noun);
    if (broken != null) {
      final g = noun.gender?.article ?? 'die';
      return 'Exception: ${_lowerFirst(broken.english)}, but it is '
          '$g ${noun.lemma}.';
    }
    final rule = followedRule(noun);
    if (rule != null) {
      final suffix = rule.suffixOf(noun.lemma);
      if (suffix != null && rule.gender != null) {
        return '-$suffix nouns are ${rule.reliability.label} '
            '${rule.gender!.article}.';
      }
      return '${rule.english} (${rule.reliability.label}).';
    }
    if (noun.isPluralOnly) {
      return 'Plural only: always die.';
    }
    return null;
  }

  String? _ruleTopic(Noun noun) {
    final rule = brokenRule(noun) ?? followedRule(noun);
    if (rule == null) {
      return null;
    }
    return rule.topicIds.first;
  }

  String _lowerFirst(String s) =>
      s.isEmpty ? s : s[0].toLowerCase() + s.substring(1);

  /// The example sentence to show for an item (prefer source sentences).
  ExampleSentence? exampleFor(ContentItem item) {
    final own = switch (item) {
      Noun(:final examples) => examples,
      Verb(:final examples) => examples,
      Word(:final examples) => examples,
      _ => const <ExampleSentence>[],
    };
    if (own.isNotEmpty) {
      return own.firstWhere((e) => !e.added, orElse: () => own.first);
    }
    if (item is Verb) {
      final s = _c.sentencesForVerb(item.id).where((s) => !s.clozeOnly);
      if (s.isNotEmpty) {
        return ExampleSentence(de: s.first.de, en: s.first.en);
      }
    }
    if (item is Noun) {
      final s = _c.sentencesForNoun(item.id);
      if (s.isNotEmpty) {
        return ExampleSentence(de: s.first.de, en: s.first.en);
      }
    }
    return null;
  }

  FeedbackInfo forItem(ContentItem item, {String? mnemonic}) {
    return switch (item) {
      Noun() => FeedbackInfo(
        speak: item.withArticle,
        example: exampleFor(item),
        ruleText: genderReason(item),
        ruleTopicId: _ruleTopic(item),
        mnemonic: mnemonic,
        note: item.notes,
      ),
      Verb() => FeedbackInfo(
        speak: item.infinitive,
        example: exampleFor(item),
        ruleText: item.meaningOnly ? null : item.group.rule,
        ruleTopicId: _c.primaryTopic(item)?.id,
        mnemonic: mnemonic,
        note: item.notes,
      ),
      Word() => FeedbackInfo(
        speak: item.german,
        example: exampleFor(item),
        mnemonic: mnemonic,
      ),
      Letter() => FeedbackInfo(
        speak: item.spokenName,
        ruleText: 'Say it like ${item.hint}. [${item.ipa}]',
        ruleTopicId: 'alphabet',
        mnemonic: mnemonic,
      ),
      SoundRule() => FeedbackInfo(
        speak: item.examples.first.text,
        ruleText: '${item.spelling} → [${item.ipa}]: ${item.hint}.',
        ruleTopicId: 'sounds',
        mnemonic: mnemonic,
      ),
      MinimalPair() => FeedbackInfo(
        ruleText: 'Contrast: ${item.contrast}.',
        ruleTopicId: 'sounds',
        mnemonic: mnemonic,
      ),
      GenderRule() => FeedbackInfo(
        ruleText: '${item.english} (${item.reliability.label}).',
        ruleTopicId: item.topicIds.first,
        note: item.note,
        mnemonic: mnemonic,
      ),
      Phrase() => FeedbackInfo(
        speak: item.german,
        ruleText: switch (item.register) {
          Register.formal => 'Formal: for Sie.',
          Register.informal => 'Informal: for du.',
          Register.neutral => null,
        },
        ruleTopicId: 'du_sie',
        mnemonic: mnemonic,
      ),
      Chunk() => FeedbackInfo(
        speak: item.german,
        ruleText: item.note,
        ruleTopicId: 'countries',
        mnemonic: mnemonic,
      ),
      SequenceSet() => FeedbackInfo(mnemonic: mnemonic),
      PronounItem() => FeedbackInfo(
        speak: item.pronoun,
        ruleText: 'der → er, die → sie, das → es; plural → sie.',
        ruleTopicId: 'pronouns',
        mnemonic: mnemonic,
      ),
      FreeCard() => FeedbackInfo(speak: item.front, mnemonic: mnemonic),
    };
  }

  /// Plural feedback: the pattern chip and 2–3 nouns with the same pattern.
  FeedbackInfo forPlural(Noun noun, {String? mnemonic}) {
    final base = forItem(noun, mnemonic: mnemonic);
    final same = [
      for (final n in _c.itemsOfType<Noun>())
        if (n.id != noun.id &&
            !n.isTransferOnly &&
            n.hasPractisedPlural &&
            n.pluralPattern == noun.pluralPattern)
          n,
    ];
    final sameTopic = same
        .where((n) => n.topicIds.any(noun.topicIds.contains))
        .toList();
    final related = {...sameTopic, ...same}.take(3);
    return FeedbackInfo(
      speak: 'die ${noun.plural}',
      example: base.example,
      ruleText: base.ruleText,
      ruleTopicId: 'nouns_basics',
      mnemonic: mnemonic,
      note:
          'Plural pattern ${noun.pluralPattern.chip} '
          '(${noun.pluralPattern.description})',
      related: [for (final n in related) '${n.withArticle} → die ${n.plural}'],
    );
  }
}
