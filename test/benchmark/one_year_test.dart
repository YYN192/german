@Tags(['benchmark'])
library;

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/core/result/result.dart';
import 'package:stufe/db/app_database.dart';
import 'package:stufe/features/backup/domain/usecases/backup_usecases.dart';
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
      // Totals every graded first attempt on each Today/Progress load.
      results['repo.xpTotal'] = await median(repo.xpTotal);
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
        unlocker: sl(),
        scheduler: sl(),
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

  test('Given one year of daily use and SQL on a background isolate (as in '
      'the app), then each screen load is timed: wall time and the longest '
      'UI-isolate stall (the part that can drop frames)', () async {
    final dir = Directory.systemTemp.createTempSync('stufe_bench');
    addTearDown(() => dir.deleteSync(recursive: true));
    final app = await setUpApp(
      now: oneYearNow,
      database: AppDatabase(
        NativeDatabase.createInBackground(File('${dir.path}/bench.db')),
      ),
    );
    addTearDown(app.db.close);
    await seedOneYear(app.db);
    final repo = sl<StudyRepository>();
    final store = sl<CurriculumStore>();
    final loads = <String, Future<void> Function()>{};

    final today = TodayCubit(
      repo: repo,
      curriculum: store,
      settings: () => sl<SettingsCubit>().state,
      clock: sl(),
      unlocker: sl(),
      scheduler: sl(),
    );
    final progress = sl<ProgressCubit>();
    final course = sl<CourseCubit>();
    final library = sl<LibraryCubit>();
    loads['TodayCubit.load'] = today.load;
    loads['ProgressCubit.load'] = progress.load;
    loads['CourseCubit.load'] = course.load;
    loads['LibraryCubit.load'] = library.load;
    // The export as Settings runs it: snapshot every table, encode JSON.
    loads['backup export (snapshot + JSON)'] = () async {
      final r = await sl<ExportBackup>()(contentVersion: '1.3.0');
      expect(r.requireValue.json.length, greaterThan(1000000));
    };
    final exported = (await sl<ExportBackup>()(contentVersion: '1.3.0'))
        .requireValue
        .json;
    loads['backup import: read the file'] = () async {
      expect(await sl<ReadBackup>()(exported), isA<Ok<Object?>>());
    };
    loads['backup import: restore'] = () async {
      expect(await sl<RestoreBackup>()(exported), isA<Ok<void>>());
    };
    loads['all four tabs reload together'] = () => Future.wait([
      today.load(),
      progress.load(),
      course.load(),
      library.load(),
    ]);

    final rows = <String>[];
    for (final e in loads.entries) {
      final wall = await median(e.value);
      final stall = await medianStall(e.value);
      rows.add(
        '| ${e.key} | ${wall.toStringAsFixed(1)} ms '
        '| ${stall.toStringAsFixed(1)} ms |',
      );
    }
    expect(progress.state, isA<ProgressReady>());
    for (final c in [today, progress, course, library]) {
      await c.close();
    }
    // ignore: avoid_print
    print('\n| load (background SQL) | wall | longest UI stall |');
    for (final r in rows) {
      // ignore: avoid_print
      print(r);
    }
  }, timeout: const Timeout(Duration(minutes: 5)));
}
