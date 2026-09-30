import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stufe/features/content/data/datasources/asset_content_datasource.dart';

import '../test/helpers/fakes.dart';
import '../test/helpers/one_year_seed.dart';
import '../test/helpers/perf_scenario.dart';

/// Frame benchmark on a device, in profile mode, with one year of data:
///
///   flutter drive --profile -d DEVICE_ID \
///     --driver=test_driver/perf_driver.dart \
///     --target=integration_test/perf_session_test.dart
///   cat build/session_timeline.timeline_summary.json
///
/// Uses an in-memory database, so the installed app's data is untouched.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('session, summary, tabs and Library at 1-year scale', (
    tester,
  ) async {
    final app = (await tester.runAsync(
      () => setUpApp(now: oneYearNow, content: AssetContentDataSource()),
    ))!;
    await tester.runAsync(() => seedOneYear(app.db));
    await runPerfScenario(
      tester,
      trace: (body) => binding.traceAction(body, reportKey: 'session_timeline'),
    );
  });
}
