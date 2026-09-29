import 'package:flutter_test/flutter_test.dart' hide Evaluation;
import 'package:stufe/app/di.dart';
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/library/domain/library_search.dart';
import 'package:stufe/features/library/presentation/cubit/sound_lab_cubit.dart';
import 'package:stufe/features/library/presentation/cubit/word_detail_cubit.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';

import '../../helpers/content_fixture.dart';
import '../../helpers/fakes.dart';

final _t = DateTime.utc(2026, 10, 1, 8);

StudyCard card(
  String item,
  Facet facet, {
  CardState state = CardState.learning,
  int lapses = 0,
  bool suspended = false,
  double? s,
}) => StudyCard(
  itemId: item,
  facet: facet,
  state: state,
  due: _t,
  createdAt: _t,
  lapses: lapses,
  suspended: suspended,
  stability: s,
);

void main() {
  group('search', () {
    late Curriculum c;
    setUpAll(() async => c = await loadRealCurriculum());

    List<String> ids(LibraryFilter f, [Map<String, List<StudyCard>>? cards]) =>
        [for (final e in searchLibrary(c, cards ?? const {}, f)) e.item.id];

    test('Given "Kind", then das Kind comes first', () {
      expect(ids(const LibraryFilter(query: 'Kind')).first, 'noun-kind');
    });

    test('Given "uebung" or "Übung", then die Übung is found (umlauts '
        'fold to ae/oe/ue)', () {
      expect(
        ids(const LibraryFilter(query: 'uebung')),
        contains('noun-uebung'),
      );
      expect(ids(const LibraryFilter(query: 'Übung')), contains('noun-uebung'));
    });

    test('Given an English word, then the German entry is found after any '
        'German prefix matches', () {
      final r = ids(const LibraryFilter(query: 'child'));
      expect(r, contains('noun-kind'));
    });

    test('Given no filter, then transfer nouns and letters are not listed', () {
      final all = searchLibrary(c, const {}, const LibraryFilter());
      expect(all.any((e) => e.item.isTransferOnly), isFalse);
      expect(all.any((e) => e.item is Letter || e.item is SoundRule), isFalse);
      expect(all.length, greaterThan(200));
    });

    test('Given kind, gender and topic filters, then only matching entries '
        'remain', () {
      final der = searchLibrary(
        c,
        const {},
        const LibraryFilter(gender: GenderFilter.der, topicId: 'calendar'),
      );
      expect(der, isNotEmpty);
      for (final e in der) {
        expect((e.item as Noun).article, 'der');
        expect(e.item.topicIds, contains('calendar'));
      }
      expect(
        ids(const LibraryFilter(gender: GenderFilter.plural)),
        contains('noun-eltern'),
      );
      expect(
        searchLibrary(
          c,
          const {},
          const LibraryFilter(kind: WordKind.verb),
        ).every((e) => e.item is Verb),
        isTrue,
      );
    });

    test('Given cards, then the state filter picks not started, paused and '
        'leeches correctly', () {
      final cards = {
        'noun-kind': [card('noun-kind', const MeaningFacet(), lapses: 5)],
        'noun-tag': [card('noun-tag', const MeaningFacet(), suspended: true)],
        'noun-uebung': [
          card(
            'noun-uebung',
            const MeaningFacet(),
            state: CardState.review,
            s: 30,
          ),
        ],
      };
      expect(ids(const LibraryFilter(state: StudyStateFilter.leech), cards), [
        'noun-kind',
      ]);
      expect(ids(const LibraryFilter(state: StudyStateFilter.paused), cards), [
        'noun-tag',
      ]);
      expect(
        ids(const LibraryFilter(state: StudyStateFilter.mastered), cards),
        ['noun-uebung'],
      );
      final notStarted = ids(
        const LibraryFilter(state: StudyStateFilter.notStarted),
        cards,
      );
      expect(notStarted, isNot(contains('noun-kind')));
      expect(notStarted, contains('noun-apfel'));
    });
  });

  group('word detail', () {
    setUp(() async => setUpApp(now: _t));

    test('Given a word, when a hook is saved and a card paused, then both '
        'are stored', () async {
      await sl<StudyRepository>().saveCards([
        card('noun-kind', const MeaningFacet()),
        card('noun-kind', const GenderFacet()),
      ]);
      final cubit = sl<WordDetailCubit>(param1: 'noun-kind');
      await cubit.load();
      var s = cubit.state as WordDetailReady;
      expect(s.cards.map((c) => c.facet.key), ['meaning', 'gender']);

      await cubit.saveMnemonic('  a KIND child  ');
      s = cubit.state as WordDetailReady;
      expect(s.mnemonic, 'a KIND child');
      expect(s.saved, isTrue);

      await cubit.setPaused(s.cards.first, paused: true);
      s = cubit.state as WordDetailReady;
      expect(s.cards.first.suspended, isTrue);
      await cubit.close();
    });

    test('Given an unknown id, then "missing"', () async {
      final cubit = sl<WordDetailCubit>(param1: 'noun-nope');
      await cubit.load();
      expect(cubit.state, isA<WordDetailMissing>());
      await cubit.close();
    });
  });

  group('sound lab', () {
    setUp(() async => setUpApp(now: _t));

    test('Given 20 trials answered, then results group by contrast, attempts '
        'are logged without a card and nothing is scheduled', () async {
      var n = 0;
      final lab = SoundLabCubit(
        curriculum: sl<CurriculumStore>(),
        repo: sl(),
        clock: sl(),
        newId: () => 'lab-${n++}',
        rng: Rng(3),
      );
      await lab.start();
      for (var i = 0; i < SoundLabCubit.trials; i++) {
        final s = lab.state as SoundLabTrial;
        expect(s.index, i);
        // Right on even trials, wrong on odd ones.
        final pick = i.isEven
            ? s.exercise.targetIndex
            : 1 - s.exercise.targetIndex;
        await lab.answer(pick, responseMs: 1200);
        await lab.next();
      }
      final r = lab.state as SoundLabResults;
      expect(r.total, SoundLabCubit.trials);
      expect(r.right, SoundLabCubit.trials ~/ 2);
      expect(r.scores.map((x) => x.contrast).toSet().length, r.scores.length);

      final repo = sl<StudyRepository>();
      final logs = (await repo.attemptsSince(DateTime.utc(2026))).requireValue;
      expect(logs, hasLength(SoundLabCubit.trials));
      expect(logs.every((l) => l.cardId == null && l.rating == null), isTrue);
      expect((await repo.allCards()).requireValue, isEmpty);
      final sessions = (await repo.sessions()).requireValue;
      expect(sessions.single.kind, SessionKind.soundlab);
      expect(sessions.single.itemsDone, SoundLabCubit.trials);
      await lab.close();
    });
  });
}
