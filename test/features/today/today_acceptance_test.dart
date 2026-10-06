import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/practice/domain/entities/session_entry.dart';
import 'package:stufe/features/practice/domain/usecases/session_usecases.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';
import 'package:stufe/features/today/domain/entities/today_plan.dart';
import 'package:stufe/features/today/presentation/cubit/today_cubit.dart';

import '../../helpers/fakes.dart';
import '../../helpers/one_year_seed.dart';
import '../../helpers/session_driver.dart';

TodayCubit _today() => TodayCubit(
  repo: sl(),
  curriculum: sl(),
  settings: () => sl<SettingsCubit>().state,
  clock: sl(),
  unlocker: sl(),
  scheduler: sl(),
);

void main() {
  test('Given a learner with a known pace of 12 s a screen, then the '
      "minute estimate is within 25 % of the session's real screens at "
      'that pace (acceptance 6)', () async {
    final now = DateTime(2026, 10, 6, 18).toUtc();
    final app = await setUpApp(now: now);
    final repo = sl<StudyRepository>();
    // Ten past sessions: 40 answers and 6 intro cards in 552 s each.
    for (var d = 1; d <= 10; d++) {
      final start = now.subtract(Duration(days: d));
      await repo.startSession(
        StudySession(id: 'p$d', kind: SessionKind.general, startedAt: start),
      );
      await repo.finishSession(
        'p$d',
        endedAt: start.add(const Duration(seconds: 552)),
        itemsDone: 40,
        correctFirstTry: 40,
      );
      for (var k = 0; k < 6; k++) {
        await repo.markIntroduced(
          'pace-$d-$k',
          start.add(Duration(seconds: 10 + k)),
        );
      }
    }
    final cubit = _today();
    await cubit.load();
    final plan = (cubit.state as TodayReady).plan;
    // A fresh learner (no real items introduced yet): 10 new items.
    final minutes = switch (plan.hero) {
      FirstRunHero(:final minutes) => minutes,
      PlanHero(:final minutes) => minutes,
      final h => fail('unexpected $h'),
    };
    await cubit.close();

    final bloc = sl<SessionBloc>()..add(const SessionStarted());
    await bloc.stream.firstWhere((s) => s is! SessionLoading);
    final run = await runSession(bloc);
    final screens =
        run.done.summary.itemsDone + run.done.summary.newLearned.length;
    final simulated = screens * 12;
    expect(minutes * 60, closeTo(simulated, simulated * 0.25));
    await bloc.close();
    expect(app.clock, isNotNull);
  });

  test('Given 30 days away with a large backlog, then Today offers a paced '
      'catch-up and starting it builds a session of exactly that size '
      '(acceptance 5)', () async {
    final app = await setUpApp(now: oneYearNow);
    await seedOneYear(app.db);
    app.clock.set(oneYearNow.add(const Duration(days: 30)));
    final cubit = _today();
    await cubit.load();
    final state = cubit.state as TodayReady;
    final hero = state.plan.hero as CatchUpHero;
    expect(hero.welcome, isTrue);
    expect(hero.take, lessThanOrEqualTo(80));
    expect(state.plan.primary, StartCatchUp(hero.take));
    await cubit.close();

    final built = await sl<BuildSession>()(
      curriculum: sl<CurriculumStore>().current,
      settings: sl<SettingsCubit>().state,
      kind: SessionKind.catchup,
      rng: Rng(5),
      sessionId: 'catch-up',
      limit: hero.take,
    );
    final queue = built.requireValue.queue;
    expect(queue.whereType<CardEntry>(), hasLength(hero.take));
    expect(queue.whereType<IntroEntry>(), isEmpty);
  });
}
