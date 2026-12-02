import 'package:flutter_test/flutter_test.dart' hide Evaluation;
import 'package:stufe/app/di.dart';
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/library/presentation/cubit/sound_lab_cubit.dart';
import 'package:stufe/features/library/presentation/cubit/word_detail_cubit.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';

import '../helpers/fakes.dart';

final _t = DateTime.utc(2026, 10, 1, 8);

StudyCard card(String item, Facet facet) => StudyCard(
  itemId: item,
  facet: facet,
  state: CardState.learning,
  due: _t,
  createdAt: _t,
);

/// Library cubits against the whole app (real repository and curriculum).
void main() {
  setUp(() async => setUpApp(now: _t));

  group('word detail', () {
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
