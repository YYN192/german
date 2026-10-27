import 'package:flutter_test/flutter_test.dart' hide Evaluation;
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/library/domain/library_search.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

import '../../helpers/content_fixture.dart';

final _t = DateTime.utc(2026, 10, 1, 8);

StudyCard card(
  String item, {
  CardState state = CardState.learning,
  int lapses = 0,
  bool suspended = false,
  double? s,
}) => StudyCard(
  itemId: item,
  facet: const MeaningFacet(),
  state: state,
  due: _t,
  createdAt: _t,
  lapses: lapses,
  suspended: suspended,
  stability: s,
);

void main() {
  late Curriculum c;
  setUpAll(() async => c = await loadRealCurriculum());

  List<String> ids(LibraryFilter f, [Map<String, List<StudyCard>>? cards]) => [
    for (final e in searchLibrary(c, cards ?? const {}, f)) e.item.id,
  ];

  group('query', () {
    test('Given "Kind", then das Kind comes first', () {
      expect(ids(const LibraryFilter(query: 'Kind')).first, 'noun-kind');
    });

    test('Given "uebung", then die Übung is found (ue folds to ü)', () {
      expect(
        ids(const LibraryFilter(query: 'uebung')),
        contains('noun-uebung'),
      );
    });

    test('Given "Übung", then die Übung is found', () {
      expect(ids(const LibraryFilter(query: 'Übung')), contains('noun-uebung'));
    });

    test('Given an English word, then the German entry is found', () {
      expect(ids(const LibraryFilter(query: 'child')), contains('noun-kind'));
    });

    test('Given a query that matches nothing, then the list is empty', () {
      expect(ids(const LibraryFilter(query: 'xyzzyq')), isEmpty);
    });
  });

  group('no filter', () {
    test('Given no filter, then transfer nouns are not listed', () {
      final all = searchLibrary(c, const {}, const LibraryFilter());
      expect(all.where((e) => e.item.isTransferOnly), isEmpty);
    });

    test('Given no filter, then letters and sound rules are not listed', () {
      final all = searchLibrary(c, const {}, const LibraryFilter());
      expect(
        all.where((e) => e.item is Letter || e.item is SoundRule),
        isEmpty,
      );
    });

    test('Given no filter, then the course words are listed', () {
      final all = searchLibrary(c, const {}, const LibraryFilter());
      expect(all.length, greaterThan(200));
    });
  });

  group('filters', () {
    test('Given der and a topic, then only der nouns of that topic remain', () {
      final der = searchLibrary(
        c,
        const {},
        const LibraryFilter(gender: GenderFilter.der, topicId: 'calendar'),
      );
      expect(der, isNotEmpty);
      expect(
        der.every(
          (e) =>
              (e.item as Noun).article == 'der' &&
              e.item.topicIds.contains('calendar'),
        ),
        isTrue,
      );
    });

    test('Given the plural filter, then plural-only nouns are listed', () {
      expect(
        ids(const LibraryFilter(gender: GenderFilter.plural)),
        contains('noun-eltern'),
      );
    });

    test('Given the verb kind, then only verbs remain', () {
      final verbs = searchLibrary(
        c,
        const {},
        const LibraryFilter(kind: WordKind.verb),
      );
      expect(verbs.every((e) => e.item is Verb), isTrue);
    });
  });

  group('study state filter', () {
    final cards = {
      'noun-kind': [card('noun-kind', lapses: 5)],
      'noun-tag': [card('noun-tag', suspended: true)],
      'noun-uebung': [card('noun-uebung', state: CardState.review, s: 30)],
    };
    List<String> withState(StudyStateFilter state) =>
        ids(LibraryFilter(state: state), cards);

    test('Given a card with many lapses, then it is the only leech', () {
      expect(withState(StudyStateFilter.leech), ['noun-kind']);
    });

    test('Given a suspended card, then it is the only paused entry', () {
      expect(withState(StudyStateFilter.paused), ['noun-tag']);
    });

    test('Given a stable Review card, then it is the only mastered entry', () {
      expect(withState(StudyStateFilter.mastered), ['noun-uebung']);
    });

    test('Given "not started", then words with cards are left out', () {
      expect(
        withState(StudyStateFilter.notStarted),
        isNot(contains('noun-kind')),
      );
    });

    test('Given "not started", then words without cards are listed', () {
      expect(withState(StudyStateFilter.notStarted), contains('noun-apfel'));
    });
  });
}
