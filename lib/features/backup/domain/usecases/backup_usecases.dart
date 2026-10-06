import 'dart:isolate';

import 'package:stufe/core/result/result.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/features/backup/domain/entities/backup_document.dart';
import 'package:stufe/features/backup/domain/repositories/backup_repository.dart';
import 'package:stufe/features/backup/domain/services/backup_codec.dart';

/// Builds the backup file: `(fileName, json)`.
final class ExportBackup {
  const ExportBackup(
    this._repo,
    this._clock, [
    this._codec = const BackupCodec(),
  ]);
  final BackupRepository _repo;
  final Clock _clock;
  final BackupCodec _codec;

  Future<Result<({String fileName, String json})>> call({
    required String contentVersion,
  }) async {
    final now = _clock.nowUtc();
    final r = await _repo.exportText(
      exportedAt: now,
      contentVersion: contentVersion,
      encode: _codec.encode,
    );
    return switch (r) {
      Err(:final failure) => Err(failure),
      Ok(:final value) => Ok((
        fileName: BackupCodec.fileName(now),
        json: value,
      )),
    };
  }
}

/// Parses and validates a file before anything is replaced, on a
/// background isolate (a year of progress is ~11 MB of JSON).
final class ReadBackup {
  const ReadBackup([this._codec = const BackupCodec()]);
  final BackupCodec _codec;

  Future<Result<BackupDocument>> call(String text) {
    final codec = _codec;
    return Isolate.run(() => codec.decode(text));
  }
}

/// Replaces all progress with the backup file's [text] (after the learner
/// confirmed its preview), off the UI isolate.
final class RestoreBackup {
  const RestoreBackup(this._repo, [this._codec = const BackupCodec()]);
  final BackupRepository _repo;
  final BackupCodec _codec;

  Future<Result<void>> call(String text) =>
      _repo.restoreText(text, decode: _codec.decode);
}
