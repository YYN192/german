@Tags(['benchmark'])
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/content/data/repositories/content_repository_impl.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/learn/presentation/cubit/course_cubit.dart';
import 'package:stufe/features/library/presentation/cubit/library_cubit.dart';
import 'package:stufe/features/practice/domain/usecases/session_usecases.dart';
import 'package:stufe/features/progress/presentation/cubit/progress_cubit.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';
import 'package:stufe/features/today/presentation/cubit/today_cubit.dart';

import '../helpers/content_fixture.dart';
import '../helpers/fakes.dart';
import '../helpers/one_year_seed.dart';

const _runs = 5;

/// Median wall time of [runs] calls, in milliseconds.
Future<double> median(Future<void> Function() body, {int runs = _runs}) async {
  await body(); // warm-up (JIT, caches)
  final times = <int>[];
  for (var i = 0; i < runs; i++) {
    final sw = Stopwatch()..start();
    await body();
    times.add(sw.elapsedMicroseconds);
  }
  times.sort();
  return times[times.length ~/ 2] / 1000;
}

/// Median over [runs] of the longest gap between 1 ms timer ticks while
/// [body] runs: how long the calling isolate was blocked at a stretch.
/// Work moved to another isolate does not count.
Future<double> medianStall(
  Future<void> Function() body, {
  int runs = _runs,
}) async {
  Future<int> once() async {
    final sw = Stopwatch()..start();
    var last = 0;
    var worst = 0;
    final timer = Timer.periodic(const Duration(milliseconds: 1), (_) {
      final t = sw.elapsedMicroseconds;
      worst = max(worst, t - last);
      last = t;
    });
    await body();
    final t = sw.elapsedMicroseconds;
    worst = max(worst, t - last);
    timer.cancel();
    return worst;
  }

  await once();
  final stalls = [for (var i = 0; i < runs; i++) await once()]..sort();
  return stalls[stalls.length ~/ 2] / 1000;
}

void main() {
  test(
    'Given one year of daily use, then every screen load path is '
    'timed (median of 5, host VM, in-memory DB on the same isolate)',
    () async {
      final app = await setUpApp(now: oneYearNow);
      addTearDown(app.db.close);
      final (cards, logs) = await seedOneYear(app.db);
      final repo = sl<StudyRepository>();
      final store = sl<CurriculumStore>();
      final results = <String, double>{};

      results['content load + parse (bootstrap)'] = await median(
        () => ContentRepositoryImpl(FileContentDataSource()).load(),
      );
      results['content load: longest UI-isolate stall'] = await medianStall(
        () => ContentRepositoryImpl(FileContentDataSource()).load(),
      );
      results['repo.allCards'] = await median(repo.allCards);
      results['repo.attemptsSince(30 d)'] = await median(
        () => repo.attemptsSince(oneYearNow.subtract(const Duration(days: 30))),
      );
      results['repo.attemptsSince(90 d)'] = await median(
        () => repo.attemptsSince(oneYearNow.subtract(const Duration(days: 90))),
      );
      results['repo.speechStats'] = await median(repo.speechStats);
      results['repo.attemptsForItem'] = await median(
        () => repo.attemptsForItem('noun-kind'),
      );
      results['startup orphan scan'] = await median(
        () => repo.suspendOrphans(store.current.items.map((i) => i.id).toSet()),
      );

      TodayCubit today() => TodayCubit(
        repo: repo,
        curriculum: store,
        settings: () => sl<SettingsCubit>().state,
        clock: sl(),
      );
      final t = today();
      results['TodayCubit.load'] = await median(t.load);
      expect(t.state, isA<TodayReady>());
      await t.close();

      final p = sl<ProgressCubit>();
      results['ProgressCubit.load'] = await median(p.load);
      expect(p.state, isA<ProgressReady>());
      await p.close();

      final course = sl<CourseCubit>();
      results['CourseCubit.load'] = await median(course.load);
      expect(course.state, isA<CourseReady>());
      await course.close();

      final lib = sl<LibraryCubit>();
      results['LibraryCubit.load'] = await median(lib.load);
      results['LibraryCubit.setQuery (one keystroke)'] = await median(
        () async => lib.setQuery('ab'),
      );
      await lib.close();

      final build = sl<BuildSession>();
      var n = 0;
      results['BuildSession (general)'] = await median(
        () => build(
          curriculum: store.current,
          settings: sl<SettingsCubit>().state,
          kind: SessionKind.general,
          rng: Rng(1),
          sessionId: 'bench-build-${n++}',
        ),
      );

      // All tabs reload at once when a session finishes (W3).
      final tabs = [
        today(),
        sl<ProgressCubit>(),
        sl<CourseCubit>(),
        sl<LibraryCubit>(),
      ];
      results['all four tabs reload together'] = await median(
        () => Future.wait([
          (tabs[0] as TodayCubit).load(),
          (tabs[1] as ProgressCubit).load(),
          (tabs[2] as CourseCubit).load(),
          (tabs[3] as LibraryCubit).load(),
        ]),
      );
      for (final c in tabs) {
        await c.close();
      }

      // ignore: avoid_print
      print('\n1-year dataset: $cards cards, $logs review logs\n');
      for (final e in results.entries) {
        // ignore: avoid_print
        print('| ${e.key} | ${e.value.toStringAsFixed(1)} ms |');
      }
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
