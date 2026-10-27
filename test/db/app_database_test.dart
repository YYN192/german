import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/db/app_database.dart';
import 'package:stufe/features/srs/data/fsrs_scheduler_adapter.dart';
import 'package:stufe/features/srs/data/study_repository_impl.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  final due = DateTime.utc(2026, 9, 29, 16, 3, 12, 345, 678);

  Future<StudyCardRow> insertAndRead() async {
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
    return db.select(db.studyCards).getSingle();
  }

  test('Given a UTC timestamp with microseconds, '
      'when a card is stored and read back, '
      'then the timestamp round-trips exactly', () async {
    final row = await insertAndRead();
    expect(row.due, due);
  });

  test('Given a UTC timestamp, when a card is stored and read back, then '
      'it stays UTC', () async {
    final row = await insertAndRead();
    expect(row.due.isUtc, isTrue);
  });

  test('Given a card inserted with only the required columns, then it is '
      'active with no lapses', () async {
    final row = await insertAndRead();
    expect((row.suspended, row.lapses), (false, 0));
  });

  test('Given a reviewed card in a database file, when the app restarts '
      '(the file is closed and opened again), then the card and its '
      'schedule come back exactly', () async {
    final dir = Directory.systemTemp.createTempSync('stufe_restart');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/stufe.sqlite');
    final now = DateTime.utc(2026, 10, 1, 8);
    final reviewed = FsrsSchedulerAdapter(enableFuzzing: false)
        .review(
          StudyCard(
            itemId: 'noun-kind',
            facet: const MeaningFacet(),
            state: CardState.learning,
            due: now,
            createdAt: now,
          ),
          Rating.good,
          now,
        )
        .card;

    final first = AppDatabase(NativeDatabase(file));
    await StudyRepositoryImpl(first).saveCards([reviewed]);
    await first.close();

    final second = AppDatabase(NativeDatabase(file));
    addTearDown(second.close);
    final back = await StudyRepositoryImpl(second).cardsForItem('noun-kind');
    expect(back.requireValue, [reviewed]);
  });
}
