/// Generators for listening and sounds: E08, E08b, E09, E10, E10b, E11, E12.
library;

import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/generators/gen_context.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

FeedbackInfo _fb(ContentItem item, GenContext ctx) =>
    ctx.feedback.forItem(item, mnemonic: ctx.mnemonicFor(item.id));

/// E08: dictation of a noun (word; a short example sentence once the card
/// is mature) or of any item's German.
Exercise? dictation(
  StudyCard? card,
  ContentItem item,
  GenContext ctx, {
  bool sentence = false,
}) {
  final fb = _fb(item, ctx);
  if (item is Noun) {
    if (sentence) {
      final sentences = [
        for (final e in item.examples)
          if (e.de.split(' ').length <= 6) e,
      ];
      if (sentences.isNotEmpty) {
        final e = ctx.rng.pick(sentences);
        return DictationExercise(
          itemId: item.id,
          card: card,
          feedback: FeedbackInfo(
            speak: e.de,
            example: e,
            ruleText: fb.ruleText,
            mnemonic: fb.mnemonic,
          ),
          text: e.de,
          sentence: true,
          noun: item,
        );
      }
    }
    return DictationExercise(
      itemId: item.id,
      card: card,
      feedback: FeedbackInfo(
        speak: item.lemma,
        example: fb.example,
        ruleText: 'Written: ${item.withArticle}',
        mnemonic: fb.mnemonic,
      ),
      text: item.lemma,
      noun: item,
    );
  }
  final text = switch (item) {
    Word(:final german) => german,
    Verb(:final infinitive) => infinitive,
    _ => null,
  };
  if (text == null) {
    return null;
  }
  return DictationExercise(
    itemId: item.id,
    card: card,
    feedback: fb,
    text: text,
  );
}

/// Letter names for spelling a word aloud ("Haus" → Ha, A, U, Es).
List<String>? spellOut(String word, List<Letter> letters) {
  final byGlyph = {for (final l in letters) l.glyph: l.spokenName};
  final out = <String>[];
  for (final rune in word.runes) {
    final ch = String.fromCharCode(rune);
    final name = ch == 'ß' ? byGlyph['ß'] : byGlyph[ch.toUpperCase()];
    if (name == null) {
      return null;
    }
    out.add(name);
  }
  return out;
}

/// E08b: the word pool is spelled with German letter names; the card of a
/// letter picks a word that contains that letter.
Exercise? spellingDictation(StudyCard? card, ContentItem item, GenContext ctx) {
  final letters = ctx.curriculum.itemsOfType<Letter>().toList();
  var pool = ctx.curriculum.spellingWords;
  if (item is Letter) {
    final g = item.glyph;
    pool = [
      for (final w in pool)
        if (g == 'ß' ? w.contains('ß') : w.toUpperCase().contains(g)) w,
    ];
  }
  if (pool.isEmpty) {
    return null;
  }
  final word = ctx.rng.pick(pool);
  final names = spellOut(word, letters);
  if (names == null) {
    return null;
  }
  return SpellingDictationExercise(
    itemId: item.id,
    card: card,
    feedback: FeedbackInfo(
      speak: word,
      ruleText: 'Spelled: ${names.join(' – ')}',
      ruleTopicId: 'alphabet',
      mnemonic: ctx.mnemonicFor(item.id),
    ),
    word: word,
    letterNames: names,
  );
}

/// E09: letter names (hear → type, or see → pick the right audio).
Exercise? letterName(
  StudyCard? card,
  ContentItem item,
  GenContext ctx, {
  bool choice = false,
}) {
  if (item is! Letter) {
    return null;
  }
  final fb = _fb(item, ctx);
  if (!choice) {
    return LetterNameExercise(
      itemId: item.id,
      card: card,
      feedback: fb,
      letter: item,
      mode: LetterNameMode.hearAndType,
    );
  }
  final confusable = [
    for (final id in item.confusableIds)
      if (ctx.curriculum.itemOf<Letter>(id) case final Letter l) l,
  ];
  final others = [
    ...confusable,
    ...ctx.rng.shuffled(
      ctx.curriculum.itemsOfType<Letter>().where(
        (l) => l.id != item.id && !confusable.contains(l),
      ),
    ),
  ].take(2);
  final options = ctx.rng.shuffled([item, ...others]);
  return LetterNameExercise(
    itemId: item.id,
    card: card,
    feedback: fb,
    letter: item,
    mode: LetterNameMode.seeAndPick,
    options: options,
    correctIndex: options.indexOf(item),
  );
}

/// E10: which sound does the highlighted spelling make? Options come from
/// the rule's confusable sounds (never two options with the same IPA).
Exercise? soundRule(StudyCard? card, ContentItem item, GenContext ctx) {
  if (item is! SoundRule) {
    return null;
  }
  final word = ctx.rng.pick(item.examples);
  String exampleFor(SoundRule r) {
    final others = r.examples.where((e) => e.text != word.text).toList();
    return (others.isEmpty ? r.examples : others).first.text;
  }

  final seenIpa = {item.ipa};
  final distractors = <SoundRule>[];
  for (final id in item.confusableIds) {
    final r = ctx.curriculum.itemOf<SoundRule>(id);
    if (r != null && seenIpa.add(r.ipa)) {
      distractors.add(r);
    }
  }
  if (distractors.isEmpty) {
    return null;
  }
  final rules = ctx.rng.shuffled([item, ...distractors.take(3)]);
  return SoundRuleExercise(
    itemId: item.id,
    card: card,
    feedback: FeedbackInfo(
      speak: word.text,
      ruleText: '${item.spelling} → [${item.ipa}]: ${item.hint}.',
      ruleTopicId: 'sounds',
      mnemonic: ctx.mnemonicFor(item.id),
    ),
    word: word,
    options: [
      for (final r in rules)
        SoundOption(
          ruleId: r.id,
          ipa: r.ipa,
          hint: r.hint,
          exampleWord: exampleFor(r),
        ),
    ],
    correctIndex: rules.indexOf(item),
  );
}

const _vowelLetters = 'aeiouäöüyAEIOUÄÖÜY';

bool _isVowel(String ch) => _vowelLetters.contains(ch);

/// The spelling cue for a highlighted vowel (§5 E10 "Long or short?").
String vowelLengthCue(MarkedWord w) {
  final text = w.text.toLowerCase();
  final vowel = text.substring(w.start, w.end);
  if (vowel.length == 2 && vowel[0] == vowel[1]) {
    return 'Double vowel ($vowel) → long.';
  }
  if (vowel == 'ie') {
    return 'ie → long.';
  }
  if (vowel.endsWith('h')) {
    return 'Vowel + h → long (the h is silent).';
  }
  final after = text.substring(w.end);
  if (after.startsWith('h') && !after.startsWith('ch')) {
    return 'Vowel + h → long (the h is silent).';
  }
  if (after.length >= 2 &&
      !_isVowel(after[0]) &&
      (after[0] == after[1] ||
          after.startsWith('ck') ||
          after.startsWith('tz'))) {
    return 'Double consonant (${after.substring(0, 2)}) → short.';
  }
  if (after.length >= 2 && !_isVowel(after[0]) && _isVowel(after[1])) {
    return 'Single consonant before a vowel → usually long.';
  }
  if (after.length >= 2 && !_isVowel(after[0]) && !_isVowel(after[1])) {
    return 'Two different consonants follow → usually short.';
  }
  return 'No reliable spelling cue here: learn this one by ear.';
}

/// E10b: long or short? Uses the example words of long/short vowel rules.
Exercise? vowelLength(StudyCard? card, ContentItem item, GenContext ctx) {
  if (item is! SoundRule || item.length == null) {
    return null;
  }
  final word = ctx.rng.pick(item.examples);
  return VowelLengthExercise(
    itemId: item.id,
    card: card,
    feedback: FeedbackInfo(
      speak: word.text,
      ruleText: '${item.spelling} → [${item.ipa}]',
      ruleTopicId: 'alphabet',
      mnemonic: ctx.mnemonicFor(item.id),
    ),
    word: word,
    length: item.length!,
    cue: vowelLengthCue(word),
  );
}

/// E11: one word of the pair is played; pick the spelling heard.
Exercise? minimalPair(StudyCard? card, ContentItem item, GenContext ctx) {
  if (item is! MinimalPair) {
    return null;
  }
  final target = ctx.rng.nextInt(2);
  return MinimalPairExercise(
    itemId: item.id,
    card: card,
    feedback: FeedbackInfo(
      speak: target == 0 ? item.a : item.b,
      ruleText:
          '${item.a} = ${item.aEnglish} · ${item.b} = ${item.bEnglish}. '
          'Contrast: ${item.contrast}.',
      ruleTopicId: 'sounds',
      mnemonic: ctx.mnemonicFor(item.id),
    ),
    pair: item,
    targetIndex: target,
  );
}

/// E12: say it (production from English, or read the German aloud).
Exercise? sayIt(ContentItem item, GenContext ctx, {bool readAloud = false}) {
  final accepted = switch (item) {
    Noun(:final withArticle, :final lemma) => [withArticle, lemma],
    Verb(:final infinitive) => [infinitive],
    Word(:final german) => [german],
    Phrase(:final allAccepted) => allAccepted,
    Chunk(:final allAccepted) => allAccepted,
    Letter(:final spokenName) => [spokenName],
    PronounItem(:final pronoun) => [pronoun],
    _ => const <String>[],
  };
  if (accepted.isEmpty) {
    return null;
  }
  final fb = _fb(item, ctx);
  final isLetter = item is Letter;
  return SayItExercise(
    itemId: item.id,
    feedback: fb,
    prompt: readAloud || isLetter
        ? (isLetter ? item.glyph : accepted.first)
        : item.english,
    accepted: accepted,
    mode: readAloud || isLetter ? SayItMode.readAloud : SayItMode.production,
  );
}

/// Which option of the vowel length quiz a length maps to.
int lengthIndex(VowelLength l) => l == VowelLength.long ? 0 : 1;
