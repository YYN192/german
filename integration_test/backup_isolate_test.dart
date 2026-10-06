import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/core/result/result.dart';
import 'package:stufe/db/app_database.dart';
import 'package:stufe/features/backup/domain/usecases/backup_usecases.dart';
import 'package:stufe/features/content/data/datasources/asset_content_datasource.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';

import '../test/helpers/fakes.dart';
import '../test/helpers/one_year_seed.dart';

/// The backup round trip with the app's own database setup
/// (`driftDatabase`, a drift isolate), where export and restore run in a
/// short-lived isolate via `computeWithDatabase`. Emulator only:
///
///   flutter drive -d emulator-5554 --android-project-arg stufe-perf=true \
///     --driver=test_driver/perf_screens_driver.dart \
///     --target=integration_test/backup_isolate_test.dart
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a year of progress exports and restores with identical due '
      'dates', (tester) async {
    await tester.runAsync(() async {
      final app = await setUpApp(
        now: oneYearNow,
        content: AssetContentDataSource(),
        database: AppDatabase(driftDatabase(name: 'backup_isolate_check')),
      );
      await app.db.transaction(() async {
        for (final t in app.db.allTables) {
          await app.db.delete(t).go();
        }
      });
      await seedOneYear(app.db);
      final repo = sl<StudyRepository>();
      final before = (await repo.allCards()).requireValue;

      final json = (await sl<ExportBackup>()(contentVersion: 'check'))
          .requireValue
          .json;
      expect(json.length, greaterThan(1000000));
      expect(await sl<ReadBackup>()(json), isA<Ok<Object?>>());

      await app.db.transaction(() async {
        for (final t in app.db.allTables) {
          await app.db.delete(t).go();
        }
      });
      expect((await repo.allCards()).requireValue, isEmpty);

      expect(await sl<RestoreBackup>()(json), isA<Ok<void>>());
      final after = (await repo.allCards()).requireValue;
      expect(after.length, before.length);
      final dueBefore = {for (final c in before) c.id: c.due};
      for (final c in after) {
        expect(c.due, dueBefore[c.id], reason: c.id);
      }
      await app.db.close();
    });
  });
}
