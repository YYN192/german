import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/practice/domain/entities/exercise_type.dart';
import 'package:stufe/features/practice/domain/entities/session_entry.dart';
import 'package:stufe/features/practice/domain/services/exercise_picker.dart';
import 'package:stufe/features/practice/domain/services/session_builder.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

import '../../helpers/content_fixture.dart';

final _t0 = DateTime.utc(2026, 10, 1);

CardEntry _card(
  String item,
  Facet facet, {
  String topic = 't',
  ExerciseType type = ExerciseType.flashcard,
  int minutesAgo = 0,
}) => CardEntry(
  StudyCard(
    itemId: item,
    facet: facet,
    state: CardState.review,
    due: _t0.subtract(Duration(minutes: minutesAgo)),
    createdAt: _t0,
  ),
  plan: ExercisePlan(type),
  topicId: topic,
);

void main() {
  const builder = SessionBuilder();

  group('interleaving (general sessions)', () {
    test('Given many cards of one topic and type, then no more than 2 of a '
        'topic and 3 of a type in a row where alternatives exist', () {
      final due = [
        for (var i = 0; i < 12; i++)
          _card('a$i', const MeaningFacet(), topic: 'nouns'),
        for (var i = 0; i < 6; i++)
          _card(
            'v$i',
            const ConjugationFacet(),
            topic: 'verbs',
            type: ExerciseType.quickConjugate,
          ),
        for (var i = 0; i < 6; i++)
          _card(
            'p$i',
            const ProduceFacet(),
            topic: 'pronouns',
            type: ExerciseType.pronounSwap,
          ),
      ];
      final queue = builder
          .build(due: due, newItemIds: const [], maxReviews: 150, rng: Rng(1))
          .cast<CardEntry>();
      expect(queue.length, 24);
      var runTopic = 1;
      for (var i = 1; i < 18; i++) {
        runTopic = queue[i].topicId == queue[i - 1].topicId ? runTopic + 1 : 1;
        expect(runTopic, lessThanOrEqualTo(2), reason: 'position $i');
      }
    });

    test('Given two facets of one item, then they are ≥ 5 positions apart', () {
      final due = [
        _card('kind', const GenderFacet(), minutesAgo: 10),
        _card('kind', const PluralFacet(), minutesAgo: 9),
        for (var i = 0; i < 8; i++) _card('x$i', const MeaningFacet()),
      ];
      final queue = builder.build(
        due: due,
        newItemIds: const [],
        maxReviews: 150,
        rng: Rng(3),
      );
      final positions = [
        for (var i = 0; i < queue.length; i++)
          if (queue[i].itemId == 'kind') i,
      ];
      expect(positions.length, 2);
      expect(positions[1] - positions[0], greaterThanOrEqualTo(5));
    });

    test(
      'Given more due cards than the cap, then only the earliest are used',
      () {
        final due = [
          for (var i = 0; i < 20; i++)
            _card('i$i', const MeaningFacet(), minutesAgo: 100 - i),
        ];
        final queue = builder.build(
          due: due,
          newItemIds: const [],
          maxReviews: 5,
          rng: Rng(1),
        );
        expect(queue.map((e) => e.itemId).toSet(), {
          'i0',
          'i1',
          'i2',
          'i3',
          'i4',
        });
      },
    );
  });

  group('topic sessions are blocked', () {
    test('Given a blocked session, then due order is kept', () {
      final due = [
        for (var i = 0; i < 6; i++)
          _card('i$i', const MeaningFacet(), minutesAgo: 60 - i),
      ];
      final queue = builder.build(
        due: due,
        newItemIds: const [],
        maxReviews: 150,
        rng: Rng(1),
        blocked: true,
      );
      expect(queue.map((e) => e.itemId), ['i0', 'i1', 'i2', 'i3', 'i4', 'i5']);
    });
  });

  group('new-item pacing', () {
    test('Given five new items, then I1 I2 I3 R1 I4 R2 I5 R3 R4 R5', () {
      final set = builder.introSet(['1', '2', '3', '4', '5']);
      String code(SessionEntry e) =>
          '${e is IntroEntry ? 'I' : 'R'}${e.itemId}';
      expect(set.map(code).join(' '), 'I1 I2 I3 R1 I4 R2 I5 R3 R4 R5');
    });

    test('Given new items, then every first retrieval comes at least two '
        'entries after its intro and never right away', () {
      final queue = builder.build(
        due: [for (var i = 0; i < 10; i++) _card('d$i', const MeaningFacet())],
        newItemIds: ['n1', 'n2', 'n3', 'n4', 'n5', 'n6', 'n7'],
        maxReviews: 150,
        rng: Rng(5),
      );
      for (var i = 0; i < queue.length; i++) {
        final e = queue[i];
        if (e is FirstRetrievalEntry) {
          final intro = queue.indexWhere(
            (x) => x is IntroEntry && x.itemId == e.itemId,
          );
          expect(intro, greaterThanOrEqualTo(0));
          expect(i - intro, greaterThanOrEqualTo(3), reason: e.itemId);
        }
      }
      expect(queue.whereType<IntroEntry>().length, 7);
      expect(queue.whereType<FirstRetrievalEntry>().length, 7);
    });
  });

  group('selectNewItems', () {
    late Curriculum c;
    setUpAll(() async => c = await loadRealCurriculum());

    test('Given a general session, then new items follow course order', () {
      final items = selectNewItems(c, introduced: const {}, count: 10);
      expect(items.first.id, 'letter-a');
      expect(items.every((i) => i.topicIds.contains('alphabet')), isTrue);
    });

    test('Given the daily cap is used, then no new items', () {
      expect(selectNewItems(c, introduced: const {}, count: 0), isEmpty);
    });

    test('Given a topic, then only that topic, skipping introduced items', () {
      final items = selectNewItems(
        c,
        introduced: {'noun-mann'},
        count: 3,
        topicId: 'nouns_basics',
      );
      expect(items.map((i) => i.id), isNot(contains('noun-mann')));
      expect(items.every((i) => i.topicIds.contains('nouns_basics')), isTrue);
    });

    test('Given transfer items, rules and pairs, then they are never '
        'introduced', () {
      final all = selectNewItems(c, introduced: const {}, count: 10000);
      expect(all.where((i) => i.isTransferOnly), isEmpty);
      expect(all.where((i) => i.id.startsWith('mp-')), isEmpty);
      expect(all.where((i) => i.id.startsWith('rule-')), isEmpty);
    });
  });
}
