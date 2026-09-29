import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:stufe/core/result/result.dart';
import 'package:stufe/db/app_database.dart';
import 'package:stufe/features/backup/domain/entities/backup_document.dart';
import 'package:stufe/features/backup/domain/repositories/backup_repository.dart';

/// Timestamps as ISO-8601 UTC strings with microseconds, so a restored
/// card has exactly the due date it was exported with.
final class _UtcSerializer extends ValueSerializer {
  const _UtcSerializer();

  static const _inner = ValueSerializer.defaults(
    serializeDateTimeValuesAsString: true,
  );

  @override
  T fromJson<T>(dynamic json) {
    final v = _inner.fromJson<T>(json);
    return v is DateTime ? v.toUtc() as T : v;
  }

  @override
  dynamic toJson<T>(T value) =>
      value is DateTime ? value.toUtc().toIso8601String() : value;
}

const _serializer = _UtcSerializer();

final class BackupRepositoryImpl implements BackupRepository {
  BackupRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<Result<BackupDocument>> snapshot({
    required DateTime exportedAt,
    required String contentVersion,
  }) async {
    try {
      List<BackupRow> rows<D extends DataClass>(List<D> list) => [
        for (final r in list) r.toJson(serializer: _serializer),
      ];
      final settings = await _db.select(_db.settingsEntries).get();
      return Ok(
        BackupDocument(
          exportedAt: exportedAt.toUtc(),
          contentVersion: contentVersion,
          cards: rows(await _db.select(_db.studyCards).get()),
          reviewLogs: rows(await _db.select(_db.reviewLogs).get()),
          notes: rows(await _db.select(_db.itemNotes).get()),
          sessions: rows(await _db.select(_db.sessions).get()),
          topicProgress: rows(await _db.select(_db.topicProgress).get()),
          introductions: rows(await _db.select(_db.itemIntros).get()),
          speechAttempts: rows(await _db.select(_db.speechAttempts).get()),
          userItems: rows(await _db.select(_db.userItems).get()),
          settings: {for (final s in settings) s.key: _decode(s.value)},
        ),
      );
    } on Exception catch (e) {
      return Err(BackupFailure('Could not read your progress: $e'));
    }
  }

  static Object? _decode(String value) {
    try {
      return jsonDecode(value);
    } on FormatException {
      return null;
    }
  }

  @override
  Future<Result<void>> restore(BackupDocument d) async {
    // Parse everything first: a damaged row must not leave a half-empty
    // database behind.
    final List<StudyCardRow> cards;
    final List<ReviewLogRow> logs;
    final List<ItemNoteRow> notes;
    final List<SessionRow> sessions;
    final List<TopicProgressRow> progress;
    final List<ItemIntroRow> intros;
    final List<SpeechAttemptRow> speech;
    final List<UserItemRow> userItems;
    try {
      const s = _serializer;
      cards = [
        for (final j in d.cards) StudyCardRow.fromJson(j, serializer: s),
      ];
      logs = [
        for (final j in d.reviewLogs) ReviewLogRow.fromJson(j, serializer: s),
      ];
      notes = [for (final j in d.notes) ItemNoteRow.fromJson(j, serializer: s)];
      sessions = [
        for (final j in d.sessions) SessionRow.fromJson(j, serializer: s),
      ];
      progress = [
        for (final j in d.topicProgress)
          TopicProgressRow.fromJson(j, serializer: s),
      ];
      intros = [
        for (final j in d.introductions)
          ItemIntroRow.fromJson(j, serializer: s),
      ];
      speech = [
        for (final j in d.speechAttempts)
          SpeechAttemptRow.fromJson(j, serializer: s),
      ];
      userItems = [
        for (final j in d.userItems) UserItemRow.fromJson(j, serializer: s),
      ];
    } on Object catch (_) {
      return const Err(
        BackupFailure('The backup is damaged: some rows could not be read.'),
      );
    }
    try {
      await _db.transaction(() async {
        for (final table in _db.allTables) {
          await _db.delete(table).go();
        }
        await _db.batch((b) {
          b
            ..insertAll(_db.studyCards, cards)
            ..insertAll(_db.reviewLogs, logs)
            ..insertAll(_db.itemNotes, notes)
            ..insertAll(_db.sessions, sessions)
            ..insertAll(_db.topicProgress, progress)
            ..insertAll(_db.itemIntros, intros)
            ..insertAll(_db.speechAttempts, speech)
            ..insertAll(_db.userItems, userItems)
            ..insertAll(_db.settingsEntries, [
              for (final e in d.settings.entries)
                SettingsRow(key: e.key, value: jsonEncode(e.value)),
            ]);
        });
      });
      return const Ok(null);
    } on Exception catch (e) {
      return Err(BackupFailure('Could not restore the backup: $e'));
    }
  }
}
