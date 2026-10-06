import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/db/app_database.dart';
import 'package:stufe/features/content/data/datasources/asset_content_datasource.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';

import '../test/helpers/fakes.dart';
import '../test/helpers/grammar_scenario.dart';
import '../test/helpers/one_year_seed.dart';

/// Frame benchmark of the grammar exercises (E28, E29) on a device, in
/// profile mode, with one year of data: the accusative and Perfekt topic
/// sessions from the Learn tab.
///
///   python3 tool/perf_frames.py DEVICE_ID 3 \
///     --target integration_test/perf_grammar_test.dart
///
/// Uses its own database file in the temp directory.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized()
    ..framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.benchmarkLive;

  testWidgets('accusative and Perfekt topic sessions at 1-year scale', (
    tester,
  ) async {
    final app = (await tester.runAsync(() async {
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
    await runGrammarScenario(
      tester,
      curriculum: sl<CurriculumStore>().current,
      trace: (body) => binding.traceAction(
        body,
        reportKey: 'session_timeline',
        streams: const ['Dart', 'Embedder', 'GC'],
      ),
    );
  });
}
