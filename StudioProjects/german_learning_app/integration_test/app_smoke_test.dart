import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stufe/features/content/data/datasources/asset_content_datasource.dart';

import '../test/helpers/fakes.dart';
import '../test/helpers/smoke_scenario.dart';

/// Run on the emulator:
/// `flutter test integration_test/app_smoke_test.dart`
///
/// Uses the bundled assets, an in-memory database and fake speech/share
/// services, so it is repeatable and leaves the installed app untouched.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Fresh install → session → 5 answers → summary → Progress → '
      'backup export', (tester) async {
    final app = (await tester.runAsync(
      () => setUpApp(content: AssetContentDataSource()),
    ))!;
    await runSmokeScenario(tester, app);
  });
}
