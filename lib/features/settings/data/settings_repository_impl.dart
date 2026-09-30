import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:stufe/core/result/result.dart';
import 'package:stufe/db/app_database.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/settings/domain/repositories/settings_repository.dart';

/// Settings as a key-value table with JSON-encoded values (§6.4).
final class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<Result<Settings>> load() async {
    try {
      final rows = await _db.select(_db.settingsEntries).get();
      final map = <String, Object?>{};
      for (final r in rows) {
        try {
          map[r.key] = jsonDecode(r.value);
        } on FormatException {
          // A corrupt value falls back to its default.
        }
      }
      return Ok(Settings.fromMap(map));
    } on Exception catch (e) {
      return Err(StorageFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> save(Settings settings) async {
    try {
      await _db.batch((b) {
        b.insertAllOnConflictUpdate(_db.settingsEntries, [
          for (final e in settings.toMap().entries)
            SettingsEntriesCompanion(
              key: Value(e.key),
              value: Value(jsonEncode(e.value)),
            ),
        ]);
      });
      return const Ok(null);
    } on Exception catch (e) {
      return Err(StorageFailure(e.toString()));
    }
  }
}
