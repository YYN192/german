/// Generators for the vocabulary core: E01, E02, E03, E04, E05, E05b, E07.
library;

import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/content/domain/services/noun_morphology.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/generators/gen_context.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

FeedbackInfo _fb(ContentItem item, GenContext ctx) =>
    ctx.feedback.forItem(item, mnemonic: ctx.mnemonicFor(item.id));

List<String> _details(ContentItem item) => switch (item) {
  Noun() => [
    if (item.isPluralOnly)
      'Plural only'
    else if (item.number == NounNumber.singularOnly)
      'Singular only'
    else if (item.plural != null)
      'Plural: die ${item.plural}',
  ],
  Verb(:final principalParts?) when !item.meaningOnly => [
    'Later: ${principalParts.praeteritum} · '
        '${principalParts.auxiliary == 'sein' ? 'ist' : 'hat'} '
        '${principalParts.partizip2}',
  ],
  _ => const [],
};

/// E01: think of the answer, then self-grade.
Exercise? flashcard(StudyCard? card, ContentItem item, GenContext ctx) {
  final fb = _fb(item, ctx);
  return switch (item) {
    Noun() => FlashcardExercise(
      itemId: item.id,
      card: card,
      feedback: fb,
      front: item.lemma,
      back: item.english,
      gender: item.gender,
      pluralOnly: item.isPluralOnly,
      details: _details(item),
    ),
    Letter() => FlashcardExercise(
      itemId: item.id,
      card: card,
      feedback: fb,
      front: item.glyph,
      back: '${item.spokenName}  [${item.ipa}]',
    ),
    FreeCard() => FlashcardExercise(
      itemId: item.id,
      card: card,
      feedback: fb,
      front: item.front,
      back: item.back,
    ),
    _ => FlashcardExercise(
      itemId: item.id,
      card: card,
      feedback: fb,
      front: item.display,
      back: item.english,
      details: _details(item),
    ),
  };
}

/// E02: pick one of four (DE → EN, EN → DE, or audio → EN).
Exercise? meaningChoice(
  StudyCard? card,
  ContentItem item,
  GenContext ctx, {
  bool reverse = false,
  bool audioOnly = false,
}) {
  final fb = _fb(item, ctx);
  final r = reverse
      ? ctx.distractors.reverseOptions(item, ctx.rng, seen: ctx.seenItemIds)
      : ctx.distractors.meaningOptions(item, ctx.rng, seen: ctx.seenItemIds);
  if (r.options.length < 2) {
    return null;
  }
  final noun = item is Noun ? item : null;
  return MeaningChoiceExercise(
    itemId: item.id,
    card: card,
    feedback: fb,
    prompt: reverse ? item.english : (noun?.lemma ?? item.display),
    promptGerman: !reverse,
    promptGender: reverse ? null : noun?.gender,
    promptPluralOnly: !reverse && (noun?.isPluralOnly ?? false),
    options: r.options,
    correctIndex: r.correct,
    audioOnly: audioOnly,
    instruction: audioOnly
        ? 'Listen. What does it mean?'
        : reverse
        ? 'Pick the German.'
        : 'What does it mean?',
  );
}

/// `d__ K___`: first letters and letter counts (§5 E03).
String hintMask(String answer) => answer
    .split(' ')
    .map((w) => w.isEmpty ? w : w[0] + '_' * (w.length - 1))
    .join(' ');

/// E03: English → type the German.
Exercise? typedProduction(StudyCard? card, ContentItem item, GenContext ctx) {
  final fb = _fb(item, ctx);
  final (ProductionShape shape, List<String> accepted) = switch (item) {
    Noun() when !item.genderOnly => (
      ProductionShape.nounWithArticle,
      [item.withArticle],
    ),
    Verb() => (ProductionShape.word, [item.infinitive]),
    Word() => (ProductionShape.word, [item.german]),
    PronounItem() => (ProductionShape.pronoun, [item.pronoun]),
    Phrase() => (ProductionShape.phrase, item.allAccepted),
    Chunk() => (ProductionShape.phrase, item.allAccepted),
    FreeCard() => (ProductionShape.phrase, [item.front]),
    _ => (ProductionShape.word, const <String>[]),
  };
  if (accepted.isEmpty) {
    return null;
  }
  return TypedProductionExercise(
    itemId: item.id,
    card: card,
    feedback: fb,
    item: item,
    prompt: item.english,
    shape: shape,
    accepted: accepted,
    categoryHint: item is Noun ? item.hint : null,
    hintMask: hintMask(accepted.first),
  );
}

/// E04: der · die · das.
Exercise? article(
  StudyCard? card,
  ContentItem item,
  GenContext ctx, {
  bool sprint = false,
}) {
  if (item is! Noun) {
    return null;
  }
  final fb = _fb(item, ctx);
  final reason = fb.ruleText ?? 'No rule: just learn it.';
  return ArticleExercise(
    itemId: item.id,
    card: card,
    noun: item,
    sprint: sprint,
    feedback: FeedbackInfo(
      speak: fb.speak,
      example: fb.example,
      ruleText: reason,
      ruleTopicId: fb.ruleTopicId ?? 'nouns_basics',
      mnemonic: fb.mnemonic,
      note: item.isPluralOnly ? 'Plural only: always die.' : fb.note,
    ),
  );
}

/// E05: the plural; on first sight a multiple-choice stepping stone whose
/// distractors apply the other plural patterns.
Exercise? plural(
  StudyCard? card,
  ContentItem item,
  GenContext ctx, {
  bool choice = false,
}) {
  if (item is! Noun || item.plural == null) {
    return null;
  }
  final fb = ctx.feedback.forPlural(item, mnemonic: ctx.mnemonicFor(item.id));
  if (!choice) {
    return PluralExercise(
      itemId: item.id,
      card: card,
      noun: item,
      feedback: fb,
    );
  }
  final wrong = ctx.rng.sample(
    alternativePlurals(item.lemma, item.allPlurals),
    3,
  );
  if (wrong.length < 2) {
    return PluralExercise(
      itemId: item.id,
      card: card,
      noun: item,
      feedback: fb,
    );
  }
  final options = ctx.rng.shuffled([item.plural!, ...wrong]);
  return PluralExercise(
    itemId: item.id,
    card: card,
    noun: item,
    feedback: fb,
    options: options,
    correctIndex: options.indexOf(item.plural!),
  );
}

/// E05b: does it have a plural?
Exercise? numberCheck(StudyCard? card, ContentItem item, GenContext ctx) {
  if (item is! Noun) {
    return null;
  }
  final fb = _fb(item, ctx);
  final note = switch (item.number) {
    NounNumber.singularOnly => '${item.withArticle} has no plural.',
    NounNumber.pluralOnly => 'die ${item.lemma} exists only in the plural.',
    NounNumber.both => null,
  };
  return NumberCheckExercise(
    itemId: item.id,
    card: card,
    noun: item,
    feedback: FeedbackInfo(
      speak: fb.speak,
      example: fb.example,
      ruleText: note,
      ruleTopicId: 'nouns_basics',
      mnemonic: fb.mnemonic,
    ),
  );
}

/// E07: a sentence with a fair gap (nouns: cloze-safe example gaps; verbs:
/// the form in a sentence-bank sentence).
Exercise? cloze(StudyCard? card, ContentItem item, GenContext ctx) {
  final fb = _fb(item, ctx);
  if (item is Noun) {
    final options = [
      for (final e in item.examples)
        for (final gap in e.clozeGaps) (e, gap),
    ];
    if (options.isEmpty) {
      return null;
    }
    final (example, gap) = ctx.rng.pick(options);
    final i = example.de.indexOf(gap);
    final hasArticle = gap.contains(' ');
    return ClozeExercise(
      itemId: item.id,
      card: card,
      feedback: FeedbackInfo(
        speak: example.de,
        example: example,
        ruleText: fb.ruleText,
        ruleTopicId: fb.ruleTopicId,
        mnemonic: fb.mnemonic,
      ),
      before: example.de.substring(0, i),
      after: example.de.substring(i + gap.length),
      answer: gap,
      english: example.en,
      shape: hasArticle ? ClozeShape.nounPhrase : ClozeShape.noun,
      hint: hasArticle ? null : '(${item.english})',
      noun: item,
    );
  }
  if (item is Verb) {
    final person = switch (card?.facet) {
      FormFacet(:final person) => person,
      _ => null,
    };
    final sentences = [
      for (final s in ctx.curriculum.sentencesForVerb(item.id))
        if (s.person != null && (person == null || s.person == person)) s,
    ];
    if (sentences.isEmpty) {
      return null;
    }
    final s = ctx.rng.pick(sentences);
    final forms = item.accepted(s.person!).map((f) => f.toLowerCase()).toSet();
    final match = RegExp(r"[\p{L}']+", unicode: true)
        .allMatches(s.de)
        .where((m) => forms.contains(m.group(0)!.toLowerCase()))
        .firstOrNull;
    if (match == null) {
      return null;
    }
    return ClozeExercise(
      itemId: item.id,
      card: card,
      feedback: FeedbackInfo(
        speak: s.de,
        example: ExampleSentence(de: s.de, en: s.en),
        ruleText: fb.ruleText,
        ruleTopicId: fb.ruleTopicId,
        mnemonic: fb.mnemonic,
      ),
      before: s.de.substring(0, match.start),
      after: s.de.substring(match.end),
      answer: match.group(0)!,
      english: s.en,
      shape: ClozeShape.verbForm,
      hint: '(${item.infinitive})',
      verb: item,
      person: s.person,
    );
  }
  return null;
}
