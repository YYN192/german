import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/core/events/progress_changes.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/learn/presentation/cubit/course_cubit.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';
import 'package:stufe/features/today/presentation/cubit/today_cubit.dart';

import '../../helpers/fakes.dart';
import '../../helpers/widget_harness.dart';

final _now = DateTime.utc(2026, 10, 1, 8);

StudyCard due(String item, {int lapses = 0}) => StudyCard(
  itemId: item,
  facet: const MeaningFacet(),
  state: CardState.review,
  due: _now.subtract(const Duration(hours: 2)),
  createdAt: DateTime.utc(2026, 9),
  stability: 3,
  difficulty: 5,
  reps: 3,
  lapses: lapses,
);

TodayCubit today() => TodayCubit(
  repo: sl(),
  curriculum: sl(),
  settings: () => sl<SettingsCubit>().state,
  clock: sl(),
  changes: sl<ProgressChanges>().stream,
);

void main() {
  group('TodayCubit', () {
    setUp(() async => setUpApp(now: _now));

    test('Given a fresh install, then nothing is due and 10 new items are '
        'available', () async {
      final c = today();
      await c.load();
      final s = c.state as TodayReady;
      expect(s.dueCount, 0);
      expect(s.newAvailable, 10);
      expect(s.newCapReached, isFalse);
      expect(s.weakSpots, isEmpty);
      expect(s.calendar, hasLength(14));
      await c.close();
    });

    test('Given due cards and a leech, then they are counted and the leech '
        'is a weak spot', () async {
      await sl<StudyRepository>().saveCards([
        due('noun-kind'),
        due('noun-tag', lapses: leechThreshold),
      ]);
      final c = today();
      await c.load();
      final s = c.state as TodayReady;
      expect(s.dueCount, 2);
      expect(s.estimatedMinutes, greaterThanOrEqualTo(1));
      expect(s.weakSpots.map((w) => w.display), contains('der Tag'));
      await c.close();
    });

    test('Given 10 items introduced today, then the new-item cap is '
        'reached', () async {
      final repo = sl<StudyRepository>();
      final items = sl<CurriculumStore>().current.schedulableItems.take(10);
      for (final i in items) {
        await repo.markIntroduced(i.id, _now);
      }
      final c = today();
      await c.load();
      final s = c.state as TodayReady;
      expect(s.newAvailable, 0);
      expect(s.newCapReached, isTrue);
      await c.close();
    });

    test('Given a progress change elsewhere, then Today reloads', () async {
      final c = today();
      await c.load();
      await sl<StudyRepository>().saveCards([due('noun-kind')]);
      sl<ProgressChanges>().notify();
      await c.stream.firstWhere((s) => s is TodayReady && s.dueCount == 1);
      await c.close();
    });
  });

  group('CourseCubit', () {
    setUp(() async => setUpApp(now: _now));

    test('Given the course, then every topic has its items, and opening a '
        'guide is remembered', () async {
      final c = sl<CourseCubit>();
      await c.load();
      var s = c.state as CourseReady;
      final topics = sl<CurriculumStore>().current.topics;
      expect(s.topics.keys, containsAll(topics.map((t) => t.id)));
      expect(s.topics.values.every((t) => t.itemCount > 0), isTrue);
      expect(s.topics['gender_der']!.guideOpened, isFalse);
      expect(s.topics['gender_der']!.mastery, 0);

      await c.markGuideOpened('gender_der');
      await c.load();
      s = c.state as CourseReady;
      expect(s.topics['gender_der']!.guideOpened, isTrue);
      await c.close();
    });
  });

  group('SettingsCubit', () {
    blocTest<SettingsCubit, Settings>(
      'Given a change, then it is emitted once and saved; an identical '
      'change emits nothing',
      build: () => SettingsCubit(MemorySettingsRepository()),
      act: (c) async {
        await c.update((s) => s.copyWith(newItemsPerDay: 15));
        await c.update((s) => s.copyWith(newItemsPerDay: 15));
      },
      expect: () => [const Settings(newItemsPerDay: 15)],
    );

    test('Given saved settings, then a new cubit loads them', () async {
      final repo = MemorySettingsRepository();
      await SettingsCubit(
        repo,
      ).update((s) => s.copyWith(typingStrictness: TypingStrictness.lenient));
      final c = SettingsCubit(repo);
      await c.load();
      expect(c.state.typingStrictness, TypingStrictness.lenient);
    });

    test('Given out-of-range stored values, then they are clamped', () {
      final s = Settings.fromMap(const {
        'newItemsPerDay': 99,
        'desiredRetention': 0.5,
        'typingStrictness': 'nonsense',
      });
      expect(s.newItemsPerDay, Settings.newItemsRange.max);
      expect(s.desiredRetention, greaterThanOrEqualTo(0.8));
      expect(s.typingStrictness, TypingStrictness.normal);
    });
  });

  group('closed mid-load', () {
    setUp(() async => setUpApp(now: _now));

    test('Given a screen left while it loads (a topic page popped), then the '
        'load ends quietly instead of emitting after close', () async {
      for (final cubit in [sl<CourseCubit>(), today()]) {
        final load = switch (cubit) {
          final CourseCubit c => c.load(),
          final TodayCubit c => c.load(),
          _ => throw StateError('unexpected'),
        };
        await cubit.close();
        await expectLater(load, completes);
      }
    });
  });
}
