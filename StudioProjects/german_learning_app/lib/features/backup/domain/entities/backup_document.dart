import 'package:equatable/equatable.dart';

/// One JSON row of a table, as written in the backup file.
typedef BackupRow = Map<String, Object?>;

/// A full copy of the learner's progress (§6.5). Rows are kept as plain JSON
/// maps: the domain never needs to look inside them, and the data layer
/// validates every row before anything is replaced.
final class BackupDocument extends Equatable {
  const BackupDocument({
    required this.exportedAt,
    required this.contentVersion,
    this.version = currentVersion,
    this.cards = const [],
    this.reviewLogs = const [],
    this.notes = const [],
    this.sessions = const [],
    this.topicProgress = const [],
    this.introductions = const [],
    this.speechAttempts = const [],
    this.userItems = const [],
    this.settings = const {},
  });

  static const format = 'stufe-backup';
  static const currentVersion = 1;

  final int version;
  final DateTime exportedAt;

  /// The content version the progress was made with.
  final String contentVersion;
  final List<BackupRow> cards;
  final List<BackupRow> reviewLogs;
  final List<BackupRow> notes;
  final List<BackupRow> sessions;
  final List<BackupRow> topicProgress;

  /// When each item was introduced (drives the daily new-item cap).
  final List<BackupRow> introductions;
  final List<BackupRow> speechAttempts;

  /// Learner-made cards (§6.6).
  final List<BackupRow> userItems;

  /// Setting key → decoded JSON value.
  final Map<String, Object?> settings;

  BackupSummary get summary => BackupSummary(
    cards: cards.length,
    reviews: reviewLogs.length,
    notes: notes.length,
    userItems: userItems.length,
    exportedAt: exportedAt,
    contentVersion: contentVersion,
  );

  @override
  List<Object?> get props => [
    version,
    exportedAt,
    contentVersion,
    cards,
    reviewLogs,
    notes,
    sessions,
    topicProgress,
    introductions,
    speechAttempts,
    userItems,
    settings,
  ];
}

/// What the import dialog shows before replacing anything.
final class BackupSummary extends Equatable {
  const BackupSummary({
    required this.cards,
    required this.reviews,
    required this.notes,
    required this.userItems,
    required this.exportedAt,
    required this.contentVersion,
  });

  final int cards;
  final int reviews;
  final int notes;
  final int userItems;
  final DateTime exportedAt;
  final String contentVersion;

  @override
  List<Object?> get props => [
    cards,
    reviews,
    notes,
    userItems,
    exportedAt,
    contentVersion,
  ];
}
