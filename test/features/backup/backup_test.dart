import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/result/result.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/db/app_database.dart';
import 'package:stufe/features/backup/data/backup_repository_impl.dart';
import 'package:stufe/features/backup/domain/entities/backup_document.dart';
import 'package:stufe/features/backup/domain/services/backup_codec.dart';
import 'package:stufe/features/backup/domain/usecases/backup_usecases.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/settings/data/settings_repository_impl.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/srs/data/study_repository_impl.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

final _now = DateTime.utc(2026, 10, 1, 8, 30);

/// Fills [db] with a bit of everything a learner produces.
Future<void> seed(AppDatabase db) async {
  final repo = StudyRepositoryImpl(db);
  final cards = [
    StudyCard(
      itemId: 'noun-kind',
      facet: const MeaningFacet(),
      state: CardState.review,
      due: DateTime.utc(2026, 10, 9, 7, 12, 3, 456, 789),
      createdAt: DateTime.utc(2026, 9, 1),
      stability: 8.25,
      difficulty: 5.1,
      reps: 4,
      lapses: 1,
      lastReview: DateTime.utc(2026, 9, 30, 18, 1, 2, 3, 4),
      lastExerciseType: 'E02',
    ),
    StudyCard(
      itemId: 'verb-lesen',
      facet: const FormFacet(Person.du),
      state: CardState.learning,
      due: DateTime.utc(2026, 10, 1, 8, 40, 0, 0, 1),
      createdAt: DateTime.utc(2026, 10, 1),
      step: 1,
      suspended: true,
    ),
  ];
  await repo.saveCards(cards);
  await repo.saveReview(
    cards.first,
    AttemptLog(
      itemId: 'noun-kind',
      cardId: cards.first.id,
      exerciseType: 'E02',
      verdict: Verdict.correct,
      rating: Rating.good,
      responseMs: 2300,
      reviewedAt: DateTime.utc(2026, 9, 30, 18, 1, 2, 3, 4),
      sessionId: 's1',
      stateBefore: CardState.review,
    ),
  );
  await repo.logAttempt(
    AttemptLog(
      itemId: 'mp-zahlen-zaehlen',
      exerciseType: 'E11',
      verdict: Verdict.wrong,
      responseMs: 1500,
      reviewedAt: _now,
      firstAttempt: false,
    ),
  );
  await repo.setMnemonic('noun-kind', 'a KIND child', _now);
  await repo.markGuideOpened('gender_der', _now);
  await repo.markIntroduced('noun-kind', DateTime.utc(2026, 9, 1));
  await repo.startSession(
    StudySession(id: 's1', kind: SessionKind.topic, startedAt: _now),
  );
  await repo.finishSession(
    's1',
    endedAt: _now.add(const Duration(minutes: 7)),
    itemsDone: 12,
    correctFirstTry: 10,
  );
  // The Today redesign's session kinds (TODAY_DECISION.md).
  for (final kind in [SessionKind.catchup, SessionKind.weak]) {
    await repo.startSession(
      StudySession(id: kind.name, kind: kind, startedAt: _now),
    );
    await repo.finishSession(
      kind.name,
      endedAt: _now.add(const Duration(minutes: 3)),
      itemsDone: 5,
      correctFirstTry: 4,
    );
  }
  await repo.logSpeechAttempt(
    itemId: 'noun-kind',
    transcript: 'das Kind',
    matched: true,
    atUtc: _now,
  );
  await SettingsRepositoryImpl(db).save(
    const Settings(
      newItemsPerDay: 14,
      typingStrictness: TypingStrictness.strict,
      weeklyTarget: 4,
      reminderOfferShown: true,
    ),
  );
}

void main() {
  // Export from one database, import into another: two instances with
  // separate executors are the point of this file, not a leak.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase source;
  late AppDatabase target;

  setUp(() async {
    source = AppDatabase(NativeDatabase.memory());
    target = AppDatabase(NativeDatabase.memory());
    await seed(source);
  });

  tearDown(() async {
    await source.close();
    await target.close();
  });

  Future<String> export(AppDatabase db) async {
    final r = await ExportBackup(BackupRepositoryImpl(db), FakeClock(_now))(
      contentVersion: '1.0.0',
    );
    return r.requireValue.json;
  }

  Future<Result<void>> import(AppDatabase db, String json) async {
    expect(await const ReadBackup()(json), isA<Ok<BackupDocument>>());
    return RestoreBackup(BackupRepositoryImpl(db))(json);
  }

  test(
    'Given a backup from one install, when it is imported on a fresh '
    'install, then every card has the identical due date (M6 acceptance)',
    () async {
      final json = await export(source);
      expect((await import(target, json)), isA<Ok<void>>());

      final before = await StudyRepositoryImpl(source).allCards();
      final after = await StudyRepositoryImpl(target).allCards();
      expect(after.requireValue, before.requireValue);
      for (final (i, c) in after.requireValue.indexed) {
        expect(c.due, before.requireValue[i].due);
        expect(c.due.isUtc, isTrue);
        expect(c.due.microsecond, before.requireValue[i].due.microsecond);
      }
    },
  );

  test(
    'Given an imported backup, when exported again, then the file is the '
    'same: logs, notes, sessions, guides, intros, settings all survive',
    () async {
      final first = await export(source);
      await import(target, first);
      expect(await export(target), first);
      final settings = await SettingsRepositoryImpl(target).load();
      expect(settings.requireValue.newItemsPerDay, 14);
      expect(settings.requireValue.typingStrictness, TypingStrictness.strict);
      expect(settings.requireValue.weeklyTarget, 4);
      expect(settings.requireValue.reminderOfferShown, isTrue);
      final kinds = {
        for (final s in (await StudyRepositoryImpl(
          target,
        ).sessions()).requireValue)
          s.kind,
      };
      expect(kinds, containsAll([SessionKind.catchup, SessionKind.weak]));
      final notes = await StudyRepositoryImpl(target).mnemonics();
      expect(notes.requireValue, {'noun-kind': 'a KIND child'});
    },
  );

  test('Given existing progress, when a backup is imported, then it is '
      'replaced, not merged', () async {
    await StudyRepositoryImpl(target).setMnemonic('noun-tag', 'old', _now);
    await import(target, await export(source));
    final notes = await StudyRepositoryImpl(target).mnemonics();
    expect(notes.requireValue.keys, ['noun-kind']);
  });

  test('Given the file name, then it follows stufe-backup-YYYYMMDD-HHMM', () {
    expect(
      BackupCodec.fileName(DateTime(2026, 3, 4, 5, 6)),
      'stufe-backup-20260304-0506.json',
    );
  });

  test('Given a summary, then it counts cards and reviews', () async {
    final doc = (await const ReadBackup()(await export(source))).requireValue;
    expect(doc.summary.cards, 2);
    expect(doc.summary.reviews, 2);
    expect(doc.summary.contentVersion, '1.0.0');
  });

  group('validation', () {
    String text(Object json) => json is String ? json : jsonEncode(json);
    Future<Result<BackupDocument>> read(Object json) =>
        const ReadBackup()(text(json));

    test('Given something that is not JSON, then it is rejected', () async {
      expect(await read('hello'), isA<Err<BackupDocument>>());
    });

    test(
      'Given another format or a newer version, then it is rejected',
      () async {
        final ok = jsonDecode(await export(source)) as Map<String, Object?>;
        expect(
          await read({...ok, 'format': 'anki'}),
          isA<Err<BackupDocument>>(),
        );
        final newer = await read({...ok, 'version': 2});
        expect(newer, isA<Err<BackupDocument>>());
        expect((newer as Err).failure.message, contains('newer version'));
      },
    );

    test('Given a missing table, then it is rejected', () async {
      final ok = jsonDecode(await export(source)) as Map<String, Object?>;
      expect(await read({...ok}..remove('cards')), isA<Err<BackupDocument>>());
    });

    test('Given a damaged row, then nothing is replaced', () async {
      await StudyRepositoryImpl(target).setMnemonic('noun-tag', 'keep', _now);
      final ok = jsonDecode(await export(source)) as Map<String, Object?>;
      final cards = [...(ok['cards']! as List)];
      cards[0] = {...(cards[0] as Map<String, Object?>), 'due': 42.5};
      final damaged = text({...ok, 'cards': cards});
      expect(await read(damaged), isA<Ok<BackupDocument>>());
      final r = await RestoreBackup(BackupRepositoryImpl(target))(damaged);
      expect(r, isA<Err<void>>());
      final notes = await StudyRepositoryImpl(target).mnemonics();
      expect(notes.requireValue, {'noun-tag': 'keep'});
    });
  });
}
