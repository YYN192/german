import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/db/app_database.dart';
import 'package:stufe/features/srs/data/study_repository_impl.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

final _now = DateTime.utc(2026, 10, 1, 8);
final _dayAgo = _now.subtract(const Duration(days: 1));

AttemptLog log(
  String item,
  int minutesAgo, {
  Rating? rating = Rating.good,
  CardState? before = CardState.review,
  int ms = 3000,
  bool first = true,
}) => AttemptLog(
  itemId: item,
  exerciseType: 'E02',
  verdict: rating == Rating.again ? Verdict.wrong : Verdict.correct,
  rating: rating,
  responseMs: ms,
  reviewedAt: _now.subtract(Duration(minutes: minutesAgo)),
  stateBefore: before,
  firstAttempt: first,
);

/// The Progress screen's SQL aggregates on an in-memory database.
void main() {
  late AppDatabase db;
  late StudyRepositoryImpl repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = StudyRepositoryImpl(db);
  });

  tearDown(() => db.close());

  Future<void> store(List<AttemptLog> logs) async {
    for (final l in logs) {
      await repo.logAttempt(l);
    }
  }

  group('medianResponseMsSince', () {
    test('Given first attempts, retries and a two-minute answer, then the '
        'median uses plausible first attempts only', () async {
      await store([
        log('a', 1, ms: 1000),
        log('a', 1, ms: 3000),
        log('a', 1, ms: 2000),
        log('a', 1, ms: 9000, first: false),
        log('a', 1, ms: 500000),
      ]);

      final median = await repo.medianResponseMsSince(_dayAgo);

      expect(median.requireValue, 2000);
    });

    test('Given an even count, then it is the mean of the middle two, '
        'rounded', () async {
      // (2000 + 2001) / 2 = 2000.5 → 2001.
      await store([
        log('a', 1, ms: 1000),
        log('a', 1, ms: 2000),
        log('a', 1, ms: 2001),
        log('a', 1, ms: 3000),
      ]);

      final median = await repo.medianResponseMsSince(_dayAgo);

      expect(median.requireValue, 2001);
    });

    test('Given no attempts, then there is no median', () async {
      final median = await repo.medianResponseMsSince(DateTime.utc(2000));

      expect(median.requireValue, isNull);
    });
  });

  test('Given several items, when paced, then each gets its own median over '
      'plausible first attempts only', () async {
    await store([
      log('a', 1, ms: 2000),
      log('a', 1, ms: 4000),
      log('a', 1, ms: 9000, first: false),
      log('b', 1, ms: 9000),
      log('b', 1, ms: 7000),
      log('b', 1, ms: 1000),
      log('c', 1, ms: 500000),
    ]);

    final pace = (await repo.itemPaceSince(_dayAgo)).requireValue;

    expect(
      {for (final p in pace) p.itemId: (p.medianMs, p.attempts)},
      {'a': (3000, 2), 'b': (7000, 3)},
    );
  });

  test('Given attempts around local midnight, then SQL groups them into '
      'the same local days as Dart does', () async {
    // Every 37 minutes for two days: crosses both midnights at uneven
    // offsets, so a day boundary off by any whole or half hour shows.
    final times = [
      for (var m = 0; m < 60 * 48; m += 37) _now.subtract(Duration(minutes: m)),
    ];
    await store([
      for (final t in times) log('a', _now.difference(t).inMinutes),
    ]);
    final expected = <DateTime, int>{};
    for (final t in times) {
      final d = localDay(t);
      expected[d] = (expected[d] ?? 0) + 1;
    }

    final perDay = await repo.attemptsPerLocalDaySince(
      _now.subtract(const Duration(days: 3)),
    );

    expect(perDay.requireValue, expected);
  });

  test('Given review answers, then retention counts only first attempts on '
      'Review cards inside the window, and Again as not correct', () async {
    await store([
      log('a', 1),
      log('b', 1, rating: Rating.hard),
      log('c', 1, rating: Rating.again),
      log('d', 1, before: CardState.learning),
      log('e', 1, first: false),
      log('f', 1, rating: null),
      log('g', 60 * 24 * 100),
    ]);

    final r = await repo.retentionSince(
      _now.subtract(const Duration(days: 90)),
    );

    expect(r.requireValue, (total: 3, correct: 2));
  });
}
