import 'package:stufe/features/content/domain/entities/banks.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/course.dart';
import 'package:stufe/features/content/domain/entities/guide.dart';

/// Topic id for learner-made cards (§6.6).
const myCardsTopicId = 'my_cards';

/// The topic that teaches the accusative (den, einen, keinen); its guide
/// unlocks the accusative facet.
const accusativeTopicId = 'case_accusative';

/// The topic that teaches the Perfekt (habe gemacht, bin gekommen); its
/// guide unlocks the Perfekt facet.
const perfektTopicId = 'perfekt';

/// Everything loaded from the content files, indexed for lookup. Content is
/// read-only and lives in memory (§6.4).
final class Curriculum {
  Curriculum({
    required this.course,
    required List<ContentItem> items,
    this.guides = const [],
    this.sentences = const [],
    this.caseSentences = const [],
    this.errors = const [],
    this.pronounSwaps = const [],
    this.situations = const [],
    this.subjectContexts = const [],
    this.animalFamilies = const [],
    this.spellingWords = const [],
    this.timeBands = const [],
    this.compassPointIds = const [],
  }) : _items = List.unmodifiable(items) {
    for (final item in _items) {
      _byId[item.id] = item;
      for (final topic in item.topicIds) {
        (_byTopic[topic] ??= []).add(item);
      }
    }
    for (final topic in course.topics) {
      _topics[topic.id] = topic;
    }
    for (final guide in guides) {
      _guides[guide.topicId] = guide;
    }
    for (final s in caseSentences) {
      (_caseByItem[s.targetId] ??= []).add(s);
    }
  }

  final Course course;
  final List<ContentItem> _items;
  final List<Guide> guides;
  final List<SentenceEntry> sentences;

  /// Accusative sentences (E28), one direct object each.
  final List<CaseSentence> caseSentences;
  final List<ErrorEntry> errors;
  final List<PronounSwap> pronounSwaps;
  final List<Situation> situations;
  final List<SubjectContext> subjectContexts;
  final List<AnimalFamily> animalFamilies;
  final List<String> spellingWords;
  final List<TimeBand> timeBands;

  /// Compass-point noun ids, clockwise from north.
  final List<String> compassPointIds;

  final Map<String, ContentItem> _byId = {};
  final Map<String, List<ContentItem>> _byTopic = {};
  final Map<String, Topic> _topics = {};
  final Map<String, Guide> _guides = {};
  final Map<String, List<CaseSentence>> _caseByItem = {};

  String get contentVersion => course.contentVersion;

  List<ContentItem> get items => _items;

  List<Topic> get topics => course.topics;

  ContentItem? item(String id) => _byId[id];

  T? itemOf<T extends ContentItem>(String id) {
    final item = _byId[id];
    return item is T ? item : null;
  }

  bool contains(String id) => _byId.containsKey(id);

  Topic? topic(String id) => _topics[id];

  Guide? guideFor(String topicId) => _guides[topicId];

  List<ContentItem> itemsInTopic(String topicId) =>
      _byTopic[topicId] ?? const [];

  Iterable<T> itemsOfType<T extends ContentItem>() => _items.whereType<T>();

  /// Items that can be scheduled (transfer items never are).
  Iterable<ContentItem> get schedulableItems =>
      _items.where((i) => !i.isTransferOnly);

  /// The first course topic the item belongs to (course order), or null.
  Topic? primaryTopic(ContentItem item) {
    Topic? best;
    for (final id in item.topicIds) {
      final t = _topics[id];
      if (t != null && (best == null || t.order < best.order)) {
        best = t;
      }
    }
    return best;
  }

  List<Noun> nounsForRule(String ruleId) => [
    for (final n in itemsOfType<Noun>())
      if (n.ruleIds.contains(ruleId)) n,
  ];

  List<SentenceEntry> sentencesForVerb(String verbId) => [
    for (final s in sentences)
      if (s.verbId == verbId) s,
  ];

  List<SentenceEntry> sentencesForNoun(String nounId) => [
    for (final s in sentences)
      if (s.nounIds.contains(nounId) && !s.clozeOnly) s,
  ];

  /// The accusative sentences whose object is [itemId] (a noun or pronoun).
  List<CaseSentence> caseSentencesFor(String itemId) =>
      _caseByItem[itemId] ?? const [];

  /// Nouns and pronouns that have an accusative sentence, so an accusative
  /// facet.
  Set<String> get accusativeItemIds => _caseByItem.keys.toSet();

  List<ErrorEntry> errorsForItem(String itemId) => [
    for (final e in errors)
      if (e.verbId == itemId || e.nounId == itemId || e.phraseId == itemId) e,
  ];

  AnimalFamily? familyOf(String nounId) {
    for (final f in animalFamilies) {
      if (f.umbrellaId == nounId || f.memberIds.contains(nounId)) {
        return f;
      }
    }
    return null;
  }

  /// A copy with learner-made items added (they live in the database).
  Curriculum withExtraItems(List<ContentItem> extra) {
    if (extra.isEmpty) {
      return this;
    }
    return Curriculum(
      course: course,
      items: [..._items.where((i) => !_isUserItem(i)), ...extra],
      guides: guides,
      sentences: sentences,
      caseSentences: caseSentences,
      errors: errors,
      pronounSwaps: pronounSwaps,
      situations: situations,
      subjectContexts: subjectContexts,
      animalFamilies: animalFamilies,
      spellingWords: spellingWords,
      timeBands: timeBands,
      compassPointIds: compassPointIds,
    );
  }

  static bool _isUserItem(ContentItem i) => i.topicIds.contains(myCardsTopicId);
}
