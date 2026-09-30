import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:stufe/db/app_database.dart';
import 'package:stufe/features/content/data/datasources/asset_content_datasource.dart';

import '../test/helpers/fakes.dart';
import '../test/helpers/one_year_seed.dart';
import '../test/helpers/perf_scenario.dart';

/// Frame benchmark on a device, in profile mode, with one year of data:
///
///   python3 tool/perf_frames.py DEVICE_ID      (3 runs, medians)
///
/// or once by hand:
///
///   flutter drive --profile --no-dds --endless-trace-buffer -d DEVICE_ID \
///     --driver=test_driver/perf_driver.dart \
///     --target=integration_test/perf_session_test.dart
///   cat build/session_timeline.timeline_summary.json
///
/// Uses its own database file in the temp directory, so the installed
/// app's data is untouched.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized()
    // Frames are scheduled by the framework and the engine, as in the app.
    // The default policy only draws the frames the test pumps, which skips
    // animations and the frames of async reloads.
    ..framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.benchmarkLive;

  testWidgets('session, summary, tabs and Library at 1-year scale', (
    tester,
  ) async {
    final app = (await tester.runAsync(() async {
      // SQL on a background isolate, like `driftDatabase()` in the app;
      // an in-memory database would run it on the UI isolate.
      final file = File('${(await getTemporaryDirectory()).path}/perf.db');
      if (file.existsSync()) {
        file.deleteSync();
      }
      return setUpApp(
        now: oneYearNow,
        content: AssetContentDataSource(),
        database: AppDatabase(NativeDatabase.createInBackground(file)),
      );
    }))!;
    await tester.runAsync(() => seedOneYear(app.db));
    await runPerfScenario(
      tester,
      trace: (body) => binding.traceAction(
        body,
        reportKey: 'session_timeline',
        // Not 'all': the VM's API stream logs every string conversion and
        // overflows the ring buffer, so only the last second survived.
        streams: const ['Dart', 'Embedder', 'GC'],
      ),
    );
  });
}
