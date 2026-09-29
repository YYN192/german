import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/db/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  test('Given a UTC timestamp with microseconds, '
      'when a card is stored and read back, '
      'then the timestamp round-trips exactly and stays UTC', () async {
    final due = DateTime.utc(2026, 9, 29, 16, 3, 12, 345, 678);
    await db
        .into(db.studyCards)
        .insert(
          StudyCardsCompanion.insert(
            id: 'noun-kind|meaning',
            itemId: 'noun-kind',
            facetKey: 'meaning',
            state: 0,
            due: due,
            createdAt: due,
          ),
        );
    final row = await db.select(db.studyCards).getSingle();
    expect(row.due, due);
    expect(row.due.isUtc, isTrue);
    expect(row.suspended, isFalse);
    expect(row.lapses, 0);
  });
}
