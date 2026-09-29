import 'package:equatable/equatable.dart';

import 'package:stufe/core/text/normalize.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

/// What the Words list can be filtered by (§3.4).
enum WordKind {
  noun('Nouns'),
  verb('Verbs'),
  word('Other words'),
  phrase('Phrases'),
  pronoun('Pronouns');

  const WordKind(this.label);
  final String label;

  static WordKind? of(ContentItem item) => switch (item) {
    Noun() => WordKind.noun,
    Verb() => WordKind.verb,
    Word() => WordKind.word,
    Phrase() || Chunk() || FreeCard() => WordKind.phrase,
    PronounItem() => WordKind.pronoun,
    _ => null,
  };
}

enum GenderFilter {
  der('der'),
  die('die'),
  das('das'),
  plural('plural only');

  const GenderFilter(this.label);
  final String label;

  bool matches(Noun n) => switch (this) {
    GenderFilter.der => n.gender == Gender.masculine,
    GenderFilter.die => n.gender == Gender.feminine,
    GenderFilter.das => n.gender == Gender.neuter,
    GenderFilter.plural => n.isPluralOnly,
  };
}

enum StudyStateFilter {
  notStarted('Not started'),
  learning('Learning'),
  review('In review'),
  mastered('Mastered'),
  paused('Paused'),
  leech('Leeches');

  const StudyStateFilter(this.label);
  final String label;

  bool matches(List<StudyCard> cards) => switch (this) {
    StudyStateFilter.notStarted => cards.isEmpty,
    StudyStateFilter.learning => cards.any(
      (c) => !c.suspended && c.state != CardState.review,
    ),
    StudyStateFilter.review => cards.any(
      (c) => !c.suspended && c.state == CardState.review,
    ),
    StudyStateFilter.mastered =>
      cards.isNotEmpty &&
          cards.every((c) => c.suspended || c.isMastered) &&
          cards.any((c) => c.isMastered),
    StudyStateFilter.paused => cards.any((c) => c.suspended),
    StudyStateFilter.leech => cards.any((c) => c.isLeech),
  };
}

final class LibraryFilter extends Equatable {
  const LibraryFilter({
    this.query = '',
    this.lessonId,
    this.topicId,
    this.kind,
    this.gender,
    this.state,
  });

  final String query;
  final String? lessonId;
  final String? topicId;
  final WordKind? kind;
  final GenderFilter? gender;
  final StudyStateFilter? state;

  bool get isEmpty =>
      query.trim().isEmpty &&
      lessonId == null &&
      topicId == null &&
      kind == null &&
      gender == null &&
      state == null;

  LibraryFilter copyWith({
    String? query,
    String? Function()? lessonId,
    String? Function()? topicId,
    WordKind? Function()? kind,
    GenderFilter? Function()? gender,
    StudyStateFilter? Function()? state,
  }) => LibraryFilter(
    query: query ?? this.query,
    lessonId: lessonId == null ? this.lessonId : lessonId(),
    topicId: topicId == null ? this.topicId : topicId(),
    kind: kind == null ? this.kind : kind(),
    gender: gender == null ? this.gender : gender(),
    state: state == null ? this.state : state(),
  );

  @override
  List<Object?> get props => [query, lessonId, topicId, kind, gender, state];
}

/// One row of the Words list.
final class LibraryEntry extends Equatable {
  const LibraryEntry({
    required this.item,
    required this.kind,
    required this.cards,
  });

  final ContentItem item;
  final WordKind kind;
  final List<StudyCard> cards;

  @override
  List<Object?> get props => [item.id, cards];
}

/// Lowercase, umlauts folded (ä = ae), articles and punctuation ignored.
String searchKey(String s) =>
    foldUmlauts(normalizeSentence(s).toLowerCase())
        .replaceAll(RegExp(r'[^a-z0-9 ]'), '');

String _sortKey(ContentItem i) => searchKey(switch (i) {
  Noun(:final lemma) => lemma,
  _ => i.display,
});

/// The Words list: course items (never transfer-only ones), filtered and
/// sorted. With a query, German prefix matches come first.
List<LibraryEntry> searchLibrary(
  Curriculum c,
  Map<String, List<StudyCard>> cardsByItem,
  LibraryFilter f,
) {
  final q = searchKey(f.query);
  final topicIds = f.lessonId == null
      ? null
      : {
          for (final t in c.topics)
            if (t.lessonId == f.lessonId) t.id,
        };
  final out = <(int, String, LibraryEntry)>[];
  for (final item in c.items) {
    final kind = WordKind.of(item);
    if (kind == null || item.isTransferOnly) {
      continue;
    }
    if (f.kind != null && kind != f.kind) {
      continue;
    }
    if (f.topicId != null && !item.topicIds.contains(f.topicId)) {
      continue;
    }
    if (topicIds != null && !item.topicIds.any(topicIds.contains)) {
      continue;
    }
    if (f.gender != null && (item is! Noun || !f.gender!.matches(item))) {
      continue;
    }
    final cards = cardsByItem[item.id] ?? const <StudyCard>[];
    if (f.state != null && !f.state!.matches(cards)) {
      continue;
    }
    final key = _sortKey(item);
    var rank = 0;
    if (q.isNotEmpty) {
      final german = searchKey(item.display);
      final english = [for (final e in item.allEnglish) searchKey(e)];
      if (key.startsWith(q) || german.startsWith(q)) {
        rank = 0;
      } else if (german.contains(q)) {
        rank = 1;
      } else if (english.any((e) => e.startsWith(q))) {
        rank = 2;
      } else if (english.any((e) => e.contains(q))) {
        rank = 3;
      } else {
        continue;
      }
    }
    out.add((rank, key, LibraryEntry(item: item, kind: kind, cards: cards)));
  }
  out.sort((a, b) {
    final r = a.$1.compareTo(b.$1);
    return r != 0 ? r : a.$2.compareTo(b.$2);
  });
  return [for (final e in out) e.$3];
}
