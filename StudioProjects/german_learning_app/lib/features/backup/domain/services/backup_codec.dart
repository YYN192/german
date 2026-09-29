import 'dart:convert';

import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/backup/domain/entities/backup_document.dart';

/// Reads and writes the backup file format (§6.5).
final class BackupCodec {
  const BackupCodec();

  /// `stufe-backup-YYYYMMDD-HHMM.json`, in local time.
  static String fileName(DateTime now) {
    final t = now.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return 'stufe-backup-${t.year}${two(t.month)}${two(t.day)}-'
        '${two(t.hour)}${two(t.minute)}.json';
  }

  String encode(BackupDocument d) => const JsonEncoder.withIndent(' ').convert({
    'format': BackupDocument.format,
    'version': d.version,
    'exportedAt': d.exportedAt.toUtc().toIso8601String(),
    'contentVersion': d.contentVersion,
    'cards': d.cards,
    'reviewLogs': d.reviewLogs,
    'notes': d.notes,
    'sessions': d.sessions,
    'settings': d.settings,
    'topicProgress': d.topicProgress,
    'introductions': d.introductions,
    'speechAttempts': d.speechAttempts,
    'userItems': d.userItems,
  });

  /// Validates the format and version first; never throws.
  Result<BackupDocument> decode(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      return const Err(BackupFailure('This file is not a Stufe backup.'));
    }
    if (json is! Map<String, Object?> ||
        json['format'] != BackupDocument.format) {
      return const Err(BackupFailure('This file is not a Stufe backup.'));
    }
    final map = json;
    final version = map['version'];
    if (version is! int || version < 1) {
      return const Err(BackupFailure('The backup has no valid version.'));
    }
    if (version > BackupDocument.currentVersion) {
      return const Err(
        BackupFailure(
          'This backup was made by a newer version of Stufe. '
          'Update the app first.',
        ),
      );
    }
    final exportedAt = DateTime.tryParse('${map['exportedAt']}');
    if (exportedAt == null) {
      return const Err(BackupFailure('The backup has no export date.'));
    }
    List<BackupRow>? rows(String key, {bool required = false}) {
      final v = map[key];
      if (v == null && !required) {
        return const [];
      }
      if (v is! List || v.any((Object? r) => r is! Map<String, Object?>)) {
        return null;
      }
      return [for (final r in v) r as BackupRow];
    }

    const requiredKeys = [
      'cards',
      'reviewLogs',
      'notes',
      'sessions',
      'topicProgress',
    ];
    for (final k in requiredKeys) {
      if (rows(k, required: true) == null) {
        return Err(BackupFailure('The backup is damaged ("$k" is missing).'));
      }
    }
    for (final k in ['introductions', 'speechAttempts', 'userItems']) {
      if (rows(k) == null) {
        return Err(BackupFailure('The backup is damaged ("$k").'));
      }
    }
    final settings = map['settings'];
    if (settings is! Map<String, Object?>) {
      return const Err(
        BackupFailure('The backup is damaged ("settings" is missing).'),
      );
    }
    return Ok(
      BackupDocument(
        version: version,
        exportedAt: exportedAt.toUtc(),
        contentVersion: '${map['contentVersion'] ?? ''}',
        cards: rows('cards')!,
        reviewLogs: rows('reviewLogs')!,
        notes: rows('notes')!,
        sessions: rows('sessions')!,
        topicProgress: rows('topicProgress')!,
        introductions: rows('introductions')!,
        speechAttempts: rows('speechAttempts')!,
        userItems: rows('userItems')!,
        settings: settings,
      ),
    );
  }
}
