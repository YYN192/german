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
      return Ok(await _read(_db, exportedAt, contentVersion));
    } on Exception catch (e) {
      return Err(BackupFailure('Could not read your progress: $e'));
    }
  }

  @override
  Future<Result<String>> exportText({
    required DateTime exportedAt,
    required String contentVersion,
    required String Function(BackupDocument) encode,
  }) async {
    try {
      // A short-lived isolate with its own handle on the same database:
      // mapping ~40k rows and encoding them never touches the UI isolate,
      // only the finished text comes back.
      return Ok(
        await _db.computeWithDatabase(
          computation: (AppDatabase db) async =>
              encode(await _read(db, exportedAt, contentVersion)),
          connect: AppDatabase.new,
        ),
      );
    } on Exception catch (e) {
      return Err(BackupFailure('Could not read your progress: $e'));
    }
  }

  static Future<BackupDocument> _read(
    AppDatabase db,
    DateTime exportedAt,
    String contentVersion,
  ) async {
    List<BackupRow> rows<D extends DataClass>(List<D> list) => [
      for (final r in list) r.toJson(serializer: _serializer),
    ];
    final settings = await db.select(db.settingsEntries).get();
    return BackupDocument(
      exportedAt: exportedAt.toUtc(),
      contentVersion: contentVersion,
      cards: rows(await db.select(db.studyCards).get()),
      reviewLogs: rows(await db.select(db.reviewLogs).get()),
      notes: rows(await db.select(db.itemNotes).get()),
      sessions: rows(await db.select(db.sessions).get()),
      topicProgress: rows(await db.select(db.topicProgress).get()),
      introductions: rows(await db.select(db.itemIntros).get()),
      speechAttempts: rows(await db.select(db.speechAttempts).get()),
      userItems: rows(await db.select(db.userItems).get()),
      settings: {for (final s in settings) s.key: _decode(s.value)},
    );
  }

  static Object? _decode(String value) {
    try {
      return jsonDecode(value);
    } on FormatException {
      return null;
    }
  }

  @override
  Future<Result<void>> restore(BackupDocument d) => _restore(_db, d);

  @override
  Future<Result<void>> restoreText(
    String text, {
    required Result<BackupDocument> Function(String) decode,
  }) async {
    try {
      return await _db.computeWithDatabase(
        computation: (AppDatabase db) async => switch (decode(text)) {
          Err(:final failure) => Err(failure),
          Ok(:final value) => await _restore(db, value),
        },
        connect: AppDatabase.new,
      );
    } on Exception catch (e) {
      return Err(BackupFailure('Could not restore the backup: $e'));
    }
  }

  static Future<Result<void>> _restore(AppDatabase db, BackupDocument d) async {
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
      await db.transaction(() async {
        for (final table in db.allTables) {
          await db.delete(table).go();
        }
        await db.batch((b) {
          b
            ..insertAll(db.studyCards, cards)
            ..insertAll(db.reviewLogs, logs)
            ..insertAll(db.itemNotes, notes)
            ..insertAll(db.sessions, sessions)
            ..insertAll(db.topicProgress, progress)
            ..insertAll(db.itemIntros, intros)
            ..insertAll(db.speechAttempts, speech)
            ..insertAll(db.userItems, userItems)
            ..insertAll(db.settingsEntries, [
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
