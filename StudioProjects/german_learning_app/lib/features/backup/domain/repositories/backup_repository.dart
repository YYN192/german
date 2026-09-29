import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/backup/domain/entities/backup_document.dart';

abstract interface class BackupRepository {
  /// Reads every progress table.
  Future<Result<BackupDocument>> snapshot({
    required DateTime exportedAt,
    required String contentVersion,
  });

  /// Validates every row, then replaces all progress in one transaction.
  /// Nothing changes when a row is invalid.
  Future<Result<void>> restore(BackupDocument document);
}
