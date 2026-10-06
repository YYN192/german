import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/backup/domain/entities/backup_document.dart';

abstract interface class BackupRepository {
  /// Reads every progress table.
  Future<Result<BackupDocument>> snapshot({
    required DateTime exportedAt,
    required String contentVersion,
  });

  /// Reads every progress table and turns it into the file's text with
  /// [encode], off the UI isolate: a year of progress is ~11 MB of JSON.
  Future<Result<String>> exportText({
    required DateTime exportedAt,
    required String contentVersion,
    required String Function(BackupDocument) encode,
  });

  /// Validates every row, then replaces all progress in one transaction.
  /// Nothing changes when a row is invalid.
  Future<Result<void>> restore(BackupDocument document);

  /// [restore] from the file's text, decoded with [decode], all off the UI
  /// isolate: only the text is copied, not 40k rows.
  Future<Result<void>> restoreText(
    String text, {
    required Result<BackupDocument> Function(String) decode,
  });
}
