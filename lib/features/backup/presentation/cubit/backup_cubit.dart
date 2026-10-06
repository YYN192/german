import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/backup/domain/entities/backup_document.dart';
import 'package:stufe/features/backup/domain/services/backup_files.dart';
import 'package:stufe/features/backup/domain/usecases/backup_usecases.dart';

enum BackupStatus { idle, working, preview, done, failed }

final class BackupState extends Equatable {
  const BackupState({
    this.status = BackupStatus.idle,
    this.preview,
    this.message,
  });

  final BackupStatus status;

  /// A validated backup waiting for "Replace".
  final BackupDocument? preview;

  /// What to tell the learner (done or failed).
  final String? message;

  @override
  List<Object?> get props => [status, preview, message];
}

/// Export, import (with a confirmation step) and "Reset progress".
class BackupCubit extends Cubit<BackupState> {
  BackupCubit({
    required this._export,
    required this._read,
    required this._restore,
    required this._files,
    required this._contentVersion,
    required this._resetProgress,
    required this._afterChange,
  }) : super(const BackupState());

  final ExportBackup _export;
  final ReadBackup _read;
  final RestoreBackup _restore;

  /// The previewed file's text, restored on confirm (it is decoded again
  /// off the UI isolate rather than sending the parsed rows back).
  String? _pendingText;
  final BackupFiles _files;
  final String Function() _contentVersion;
  final Future<Result<void>> Function() _resetProgress;

  /// Reloads settings, schedules and screens after progress changed.
  final Future<void> Function() _afterChange;

  /// The course version of this app (compared with a backup's).
  String get contentVersion => _contentVersion();

  bool get _busy => state.status == BackupStatus.working;

  void _fail(String message) =>
      emit(BackupState(status: BackupStatus.failed, message: message));

  void _done(String message) =>
      emit(BackupState(status: BackupStatus.done, message: message));

  Future<void> _exportWith(
    Future<String?> Function(String fileName, String json) deliver,
  ) async {
    if (_busy) {
      return;
    }
    emit(const BackupState(status: BackupStatus.working));
    final r = await _export(contentVersion: _contentVersion());
    switch (r) {
      case Err(:final failure):
        _fail(failure.message);
      case Ok(:final value):
        try {
          final message = await deliver(value.fileName, value.json);
          message == null ? emit(const BackupState()) : _done(message);
        } on Exception catch (e) {
          _fail('Could not write the backup: $e');
        }
    }
  }

  /// Through the share sheet (Files, Drive, e-mail … the learner chooses).
  Future<void> share() => _exportWith((name, json) async {
    await _files.share(name, json);
    return null;
  });

  /// Through the system "save as" dialog.
  Future<void> saveToDevice() => _exportWith(
    (name, json) async =>
        await _files.saveToDevice(name, json) ? 'Saved $name.' : null,
  );

  /// Picks a file and validates it; the learner then confirms or cancels.
  Future<void> pickForImport() async {
    if (_busy) {
      return;
    }
    emit(const BackupState(status: BackupStatus.working));
    final String? text;
    try {
      text = await _files.pick();
    } on Exception catch (e) {
      _fail('Could not open the file: $e');
      return;
    }
    if (text == null) {
      emit(const BackupState());
      return;
    }
    switch (await _read(text)) {
      case Err(:final failure):
        _fail(failure.message);
      case Ok(:final value):
        _pendingText = text;
        emit(BackupState(status: BackupStatus.preview, preview: value));
    }
  }

  void cancelImport() {
    _pendingText = null;
    emit(const BackupState());
  }

  /// Replaces all progress with the previewed backup.
  Future<void> confirmImport() async {
    final text = _pendingText;
    if (state.preview == null || text == null) {
      return;
    }
    _pendingText = null;
    emit(const BackupState(status: BackupStatus.working));
    switch (await _restore(text)) {
      case Err(:final failure):
        _fail(failure.message);
      case Ok():
        await _afterChange();
        _done('Progress restored.');
    }
  }

  /// Deletes all progress (after the double confirmation in the UI).
  /// Settings and the learner's own cards stay.
  Future<void> resetProgress() async {
    if (_busy) {
      return;
    }
    emit(const BackupState(status: BackupStatus.working));
    switch (await _resetProgress()) {
      case Err(:final failure):
        _fail(failure.message);
      case Ok():
        await _afterChange();
        _done('All progress was reset.');
    }
  }
}
