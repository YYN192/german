import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/core/events/progress_changes.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/learn/presentation/cubit/course_cubit.dart';
import 'package:stufe/features/progress/domain/services/streak.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';
import 'package:stufe/features/today/domain/entities/today_plan.dart';
import 'package:stufe/features/today/presentation/cubit/today_cubit.dart';

import '../../helpers/fakes.dart';
import '../../helpers/gated_repository.dart';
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
  unlocker: sl(),
  scheduler: sl(),
  changes: sl<ProgressChanges>().stream,
);

void main() {
  group('TodayCubit', () {
    setUp(() async => setUpApp(now: _now));

    blocTest<TodayCubit, TodayState>(
      'Given a fresh install, when Today loads, then it is the first run: '
      'no streak, the alphabet first, no week yet',
      build: today,
      act: (c) => c.load(),
      expect: () => [
        isA<TodayReady>()
            .having((s) => s.streak, 'streak', StreakInfo.none)
            .having((s) => s.xp, 'xp', 0)
            .having((s) => s.week, 'week', isNull)
            .having((s) => s.weakSpots, 'weak spots', isEmpty)
            .having(
              (s) => s.plan.hero,
              'hero',
              isA<FirstRunHero>()
                  .having((h) => h.newItems.count, 'new', 10)
                  .having((h) => h.newItems.topicId, 'topic', 'alphabet')
                  .having((h) => h.newItems.nounOther, 'noun', 'letters'),
            )
            .having((s) => s.course?.step, 'step', 1),
      ],
    );

    test('Given due cards and a leech, then a plan with both lines and the '
        'leech as a slipping word with its badge', () async {
      await sl<StudyRepository>().saveCards([
        due('noun-kind'),
        due('noun-tag', lapses: leechThreshold),
      ]);
      final c = today();
      await c.load();
      final s = c.state as TodayReady;
      final hero = s.plan.hero as PlanHero;
      expect(hero.reviews, 2);
      expect(hero.minutes, greaterThanOrEqualTo(1));
      expect(s.plan.primary, const StartGeneral());
      final tag = s.weakSpots.single;
      expect((tag.display, tag.lemma), ('der Tag', 'Tag'));
      expect(tag.gender, isNotNull);
      await c.close();
    });

    test("Given 10 items introduced today, then today's cap is reached and "
        'the plan is reviews only', () async {
      final repo = sl<StudyRepository>();
      final items = sl<CurriculumStore>().current.schedulableItems.take(10);
      for (final i in items) {
        await repo.markIntroduced(i.id, _now);
      }
      await repo.saveCards([due('noun-kind')]);
      final c = today();
      await c.load();
      final s = c.state as TodayReady;
      expect((s.plan.hero as PlanHero).note, PlanNote.capReached);
      await c.close();
    });

    test('Given a progress change elsewhere, then Today reloads', () async {
      final c = today();
      await c.load();
      await sl<StudyRepository>().saveCards([due('noun-kind')]);
      sl<ProgressChanges>().notify();
      await c.stream.firstWhere(
        (s) => s is TodayReady && s.plan.hero is PlanHero,
      );
      await c.close();
    });

    test('Given a storage error, then Today fails with the message', () async {
      final c = TodayCubit(
        repo: GatedStudyRepository(sl())..failStudiedDays = true,
        curriculum: sl(),
        settings: () => sl<SettingsCubit>().state,
        clock: sl(),
        unlocker: sl(),
        scheduler: sl(),
      );
      await c.load();
      expect(c.state, const TodayFailed('disk on fire'));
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

    test('Given a fresh install, then the next step is the first topic; '
        'once its items are introduced, the next step moves on', () async {
      final c = sl<CourseCubit>();
      final curriculum = sl<CurriculumStore>().current;
      final first = curriculum.topics.first;
      await c.load();
      expect((c.state as CourseReady).nextTopicId, first.id);

      for (final item in curriculum.itemsInTopic(first.id)) {
        await sl<StudyRepository>().markIntroduced(item.id, _now);
      }
      await c.load();
      final next = (c.state as CourseReady).nextTopicId;
      expect(next, isNotNull);
      expect(next, isNot(first.id));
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
