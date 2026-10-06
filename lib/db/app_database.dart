import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// One schedulable facet of one content item, with its FSRS state stored as
/// real columns so SQL can query due cards (§4.8, §6.4).
@TableIndex(name: 'idx_cards_suspended_due', columns: {#suspended, #due})
@TableIndex(name: 'idx_cards_item', columns: {#itemId})
@DataClassName('StudyCardRow')
class StudyCards extends Table {
  /// `"$itemId|${facet.key}"`.
  TextColumn get id => text()();
  TextColumn get itemId => text()();
  TextColumn get facetKey => text()();

  /// `CardState.index`.
  IntColumn get state => integer()();
  DateTimeColumn get due => dateTime()();
  RealColumn get stability => real().nullable()();
  RealColumn get difficulty => real().nullable()();
  IntColumn get step => integer().nullable()();
  DateTimeColumn get lastReview => dateTime().nullable()();
  IntColumn get lapses => integer().withDefault(const Constant(0))();
  IntColumn get reps => integer().withDefault(const Constant(0))();
  BoolColumn get suspended => boolean().withDefault(const Constant(false))();
  TextColumn get lastExerciseType => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  /// When the one-off "Make it stick" sheet was shown (§4.7).
  DateTimeColumn get leechPromptedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Every attempt, graded or not.
@TableIndex(name: 'idx_logs_card', columns: {#cardId})
@TableIndex(name: 'idx_logs_reviewed_at', columns: {#reviewedAt})
@DataClassName('ReviewLogRow')
class ReviewLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get cardId => text().nullable()();
  TextColumn get itemId => text()();

  /// `Rating.index`, or null when the attempt did not rate FSRS (retry,
  /// practice-only exercise).
  IntColumn get rating => integer().nullable()();
  TextColumn get exerciseType => text()();

  /// correct / almost / wrong / override.
  TextColumn get evaluation => text()();
  IntColumn get responseMs => integer()();
  DateTimeColumn get reviewedAt => dateTime()();
  TextColumn get sessionId => text().nullable()();

  /// `CardState.index` before this review (for true retention).
  IntColumn get stateBefore => integer().nullable()();

  /// False for retry-queue repeats within a session.
  BoolColumn get firstAttempt => boolean().withDefault(const Constant(true))();
}

@DataClassName('ItemNoteRow')
class ItemNotes extends Table {
  TextColumn get itemId => text()();
  TextColumn get mnemonic => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {itemId};
}

@DataClassName('SessionRow')
class Sessions extends Table {
  TextColumn get id => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();

  /// `SessionKind.name`: general / topic / quick / soundlab / catchup / weak.
  TextColumn get kind => text()();
  IntColumn get itemsDone => integer().withDefault(const Constant(0))();
  IntColumn get correctFirstTry => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Speaking results: statistics only, never fed into FSRS.
@DataClassName('SpeechAttemptRow')
class SpeechAttempts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get itemId => text()();
  TextColumn get transcript => text()();
  BoolColumn get matched => boolean()();
  DateTimeColumn get at => dateTime()();
}

/// Key-value settings; values are JSON-encoded.
@DataClassName('SettingsRow')
class SettingsEntries extends Table {
  @override
  String get tableName => 'settings';

  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DataClassName('TopicProgressRow')
class TopicProgress extends Table {
  TextColumn get topicId => text()();
  DateTimeColumn get guideOpenedAt => dateTime().nullable()();
  DateTimeColumn get introCompletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {topicId};
}

/// When each item was first introduced; drives the daily new-item cap.
@DataClassName('ItemIntroRow')
class ItemIntros extends Table {
  TextColumn get itemId => text()();
  DateTimeColumn get introducedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {itemId};
}

/// Learner-made cards (§6.6), stored as the same JSON shape as content.
@DataClassName('UserItemRow')
class UserItems extends Table {
  TextColumn get id => text()();
  TextColumn get json => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    StudyCards,
    ReviewLogs,
    ItemNotes,
    Sessions,
    SpeechAttempts,
    SettingsEntries,
    TopicProgress,
    ItemIntros,
    UserItems,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// The on-device database.
  factory AppDatabase.open() => AppDatabase(driftDatabase(name: 'stufe'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // Future schema versions add their steps here, e.g.
      // if (from < 2) { await m.addColumn(studyCards, studyCards.x); }
    },
  );
}
