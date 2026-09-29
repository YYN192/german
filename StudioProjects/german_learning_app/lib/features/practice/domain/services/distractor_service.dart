import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';

const _stopWords = {
  'the',
  'a',
  'an',
  'to',
  'of',
  'and',
  'or',
  'in',
  'on',
  'for',
  'be',
  'is',
  'male',
  'female',
  'one',
  'it',
  'up',
  'with',
  'by',
  'from',
  'e',
  'g',
};

/// Content words of an English gloss ("to live (be alive)" → live, alive).
Set<String> glossWords(String gloss) => gloss
    .toLowerCase()
    .split(RegExp(r"[^a-z']+"))
    .where((w) => w.length > 1 && !_stopWords.contains(w))
    .toSet();

/// Whether two items' English glosses overlap, which would make one an
/// unfair distractor for the other (§4.6).
bool englishOverlaps(ContentItem a, ContentItem b) {
  final wa = {for (final g in a.allEnglish) ...glossWords(g)};
  final wb = {for (final g in b.allEnglish) ...glossWords(g)};
  return wa.intersection(wb).isNotEmpty;
}

/// Plausible multiple-choice distractors (§4.6): same item kind and topic,
/// preferring items already seen; never the answer; no duplicates.
final class DistractorService {
  const DistractorService(this._curriculum);

  final Curriculum _curriculum;

  bool _sameKind(ContentItem a, ContentItem b) =>
      a.runtimeType == b.runtimeType;

  /// Candidate items in preference order: same topic + seen, same topic,
  /// same kind + seen, same kind.
  List<ContentItem> pool(
    ContentItem item,
    Rng rng, {
    Set<String> seen = const {},
    bool Function(ContentItem)? where,
  }) {
    bool ok(ContentItem c) =>
        c.id != item.id &&
        !c.isTransferOnly &&
        _sameKind(c, item) &&
        !englishOverlaps(c, item) &&
        (where?.call(c) ?? true);
    final sameTopic = <ContentItem>[
      for (final t in item.topicIds)
        for (final c in _curriculum.itemsInTopic(t))
          if (ok(c)) c,
    ];
    final anyTopic = _curriculum.items.where(ok).toList();
    final ordered = <ContentItem>[
      ...rng.shuffled(sameTopic.where((c) => seen.contains(c.id))),
      ...rng.shuffled(sameTopic),
      ...rng.shuffled(anyTopic.where((c) => seen.contains(c.id))),
      ...rng.shuffled(anyTopic),
    ];
    final ids = <String>{};
    return [
      for (final c in ordered)
        if (ids.add(c.id)) c,
    ];
  }

  /// Picks [count] distractors whose English does not overlap each other.
  List<ContentItem> distinct(List<ContentItem> pool, int count) {
    final picked = <ContentItem>[];
    for (final c in pool) {
      if (picked.length == count) {
        break;
      }
      if (picked.every(
        (p) => !englishOverlaps(p, c) && p.display != c.display,
      )) {
        picked.add(c);
      }
    }
    return picked;
  }

  /// DE → EN: the right meaning plus three other lesson meanings.
  ({List<ChoiceOption> options, int correct}) meaningOptions(
    ContentItem item,
    Rng rng, {
    Set<String> seen = const {},
  }) {
    final others = distinct(pool(item, rng, seen: seen), 3);
    final all = [item, ...others];
    final shuffled = rng.shuffled(all);
    return (
      options: [for (final i in shuffled) ChoiceOption(i.english)],
      correct: shuffled.indexOf(item),
    );
  }

  /// EN → DE. Nouns: the right noun with a wrong article, the right noun in
  /// the plural, and real lesson nouns, always with an article (§5 E02).
  ({List<ChoiceOption> options, int correct}) reverseOptions(
    ContentItem item,
    Rng rng, {
    Set<String> seen = const {},
  }) {
    if (item is Noun && !item.isPluralOnly && item.gender != null) {
      final correct = ChoiceOption(
        item.withArticle,
        german: true,
        gender: item.gender,
      );
      final wrongGender = rng.pick(
        Gender.values.where((g) => g != item.gender).toList(),
      );
      final options = <ChoiceOption>[
        correct,
        ChoiceOption(
          '${wrongGender.article} ${item.lemma}',
          german: true,
          gender: wrongGender,
        ),
        if (item.plural != null && item.plural != item.lemma)
          ChoiceOption('die ${item.plural}', german: true, plural: true),
      ];
      final others = distinct(
        pool(item, rng, seen: seen, where: (c) => c is Noun && !c.genderOnly),
        4 - options.length,
      );
      for (final o in others.cast<Noun>()) {
        options.add(
          ChoiceOption(
            o.withArticle,
            german: true,
            gender: o.gender,
            plural: o.isPluralOnly,
          ),
        );
      }
      final shuffled = rng.shuffled(options);
      return (options: shuffled, correct: shuffled.indexOf(correct));
    }
    if (item is Noun && item.isPluralOnly) {
      final correct = ChoiceOption(
        item.withArticle,
        german: true,
        plural: true,
      );
      final options = <ChoiceOption>[
        correct,
        ChoiceOption(
          'der ${item.lemma}',
          german: true,
          gender: Gender.masculine,
        ),
        ChoiceOption('das ${item.lemma}', german: true, gender: Gender.neuter),
      ];
      final others = distinct(
        pool(item, rng, seen: seen, where: (c) => c is Noun && !c.genderOnly),
        1,
      );
      for (final o in others.cast<Noun>()) {
        options.add(
          ChoiceOption(
            o.withArticle,
            german: true,
            gender: o.gender,
            plural: o.isPluralOnly,
          ),
        );
      }
      final shuffled = rng.shuffled(options);
      return (options: shuffled, correct: shuffled.indexOf(correct));
    }
    final others = distinct(pool(item, rng, seen: seen), 3);
    final all = rng.shuffled([item, ...others]);
    return (
      options: [for (final i in all) ChoiceOption(i.display, german: true)],
      correct: all.indexOf(item),
    );
  }
}
