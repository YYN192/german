import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/result/result.dart';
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
    expect(back, isA<Ok<List<StudyCard>>>());
    expect(back.requireValue, [reviewed]);
    expect(back.requireValue.single.due.isAfter(now), isTrue);
  });
}
