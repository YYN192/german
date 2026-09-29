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
    final r = await _repo.snapshot(
      exportedAt: now,
      contentVersion: contentVersion,
    );
    return switch (r) {
      Err(:final failure) => Err(failure),
      Ok(:final value) => Ok((
        fileName: BackupCodec.fileName(now),
        json: _codec.encode(value),
      )),
    };
  }
}

/// Parses and validates a file before anything is replaced.
final class ReadBackup {
  const ReadBackup([this._codec = const BackupCodec()]);
  final BackupCodec _codec;

  Result<BackupDocument> call(String text) => _codec.decode(text);
}

/// Replaces all progress with the backup (after the learner confirmed).
final class RestoreBackup {
  const RestoreBackup(this._repo);
  final BackupRepository _repo;

  Future<Result<void>> call(BackupDocument document) => _repo.restore(document);
}
