import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/db/app_database.dart';
import 'package:stufe/features/srs/data/study_repository_impl.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';

/// 19:00 local on Tuesday 6 October 2026.
final _now = DateTime(2026, 10, 6, 19).toUtc();

AttemptLog _log(
  DateTime at, {
  bool first = true,
  Verdict verdict = Verdict.correct,
  String? session,
  Rating? rating,
}) => AttemptLog(
  itemId: 'noun-kind',
  exerciseType: 'E02',
  verdict: verdict,
  responseMs: 3000,
  reviewedAt: at,
  firstAttempt: first,
  sessionId: session,
  rating: rating,
);

/// A repository on a fresh in-memory database, closed after the test.
Future<StudyRepository> _repo() async {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  return StudyRepositoryImpl(db);
}

void main() {
  group('Today aggregates (SQL)', () {
    /// 10 answers on Monday, 9 on Sunday, a finished quick session on
    /// Saturday.
    Future<Map<DateTime, int>> studiedWeekend() async {
      final repo = await _repo();
      final mon = DateTime(2026, 10, 5, 12).toUtc();
      final sun = DateTime(2026, 10, 4, 12).toUtc();
      for (var i = 0; i < 10; i++) {
        await repo.logAttempt(_log(mon.add(Duration(minutes: i))));
      }
      for (var i = 0; i < 9; i++) {
        await repo.logAttempt(_log(sun.add(Duration(minutes: i))));
      }
      final sat = DateTime(2026, 10, 3, 9).toUtc();
      await repo.startSession(
        StudySession(id: 's1', kind: SessionKind.quick, startedAt: sat),
      );
      await repo.finishSession(
        's1',
        endedAt: sat.add(const Duration(minutes: 3)),
        itemsDone: 4,
        correctFirstTry: 4,
      );
      return (await repo.studiedDays(_now)).requireValue;
    }

    test('Given 10 answers on one day, 9 on another and a finished session '
        'on a third, then the first and third count as studied', () async {
      final days = await studiedWeekend();
      expect(days.keys.toSet(), {DateTime(2026, 10, 5), DateTime(2026, 10, 3)});
    });

    test(
      'Given 10 answers on a day, then the day counts its answers',
      () async {
        final days = await studiedWeekend();
        expect(days[DateTime(2026, 10, 5)], 10);
      },
    );

    test(
      'Given a Sound lab session only, then the day does not count',
      () async {
        final repo = await _repo();
        final at = DateTime(2026, 10, 5, 9).toUtc();
        await repo.startSession(
          StudySession(id: 'lab', kind: SessionKind.soundlab, startedAt: at),
        );
        await repo.finishSession(
          'lab',
          endedAt: at.add(const Duration(minutes: 2)),
          itemsDone: 6,
          correctFirstTry: 6,
        );
        expect((await repo.studiedDays(_now)).requireValue, isEmpty);
      },
    );

    test('Given answers at 23:59 and 00:01, then each counts for its own '
        'local day', () async {
      final repo = await _repo();
      final late = DateTime(2026, 10, 4, 23, 59).toUtc();
      final early = DateTime(2026, 10, 5, 0, 1).toUtc();
      for (var i = 0; i < 10; i++) {
        await repo.logAttempt(_log(late.subtract(Duration(seconds: i))));
        await repo.logAttempt(_log(early.add(Duration(seconds: i))));
      }
      final days = (await repo.studiedDays(_now)).requireValue;
      expect(days, {DateTime(2026, 10, 4): 10, DateTime(2026, 10, 5): 10});
    });

    test('Given practice today, then totals count answers, first attempts, '
        'right first time, catch-up and minutes', () async {
      final repo = await _repo();
      final start = DateTime(2026, 10, 6, 18).toUtc();
      await repo.startSession(
        StudySession(id: 'cu', kind: SessionKind.catchup, startedAt: start),
      );
      await repo.logAttempt(_log(start, session: 'cu'));
      await repo.logAttempt(_log(start, session: 'cu', verdict: Verdict.wrong));
      await repo.logAttempt(_log(start, session: 'cu', first: false));
      await repo.finishSession(
        'cu',
        endedAt: start.add(const Duration(minutes: 7)),
        itemsDone: 3,
        correctFirstTry: 1,
      );
      final yesterday = DateTime(2026, 10, 5, 18).toUtc();
      await repo.logAttempt(_log(yesterday));
      final t = (await repo.totalsSince(DateTime(2026, 10, 6).toUtc()))
          .requireValue;
      expect(
        (
          t.answers,
          t.firstAttempts,
          t.firstTryCorrect,
          t.catchUpFirstAttempts,
          t.minutes,
        ),
        (3, 2, 1, 2, 7),
      );
    });

    test('Given finished sessions with intros, then the pace samples give '
        'seconds, answers and intro cards, newest first', () async {
      final repo = await _repo();
      final s1 = DateTime(2026, 10, 4, 18).toUtc();
      final s2 = DateTime(2026, 10, 5, 18).toUtc();
      for (final (id, at, done) in [('a', s1, 20), ('b', s2, 4)]) {
        await repo.startSession(
          StudySession(id: id, kind: SessionKind.general, startedAt: at),
        );
        await repo.finishSession(
          id,
          endedAt: at.add(const Duration(minutes: 5)),
          itemsDone: done,
          correctFirstTry: done,
        );
      }
      await repo.markIntroduced(
        'noun-kind',
        s1.add(const Duration(minutes: 1)),
      );
      await repo.markIntroduced(
        'noun-hund',
        s1.add(const Duration(minutes: 2)),
      );
      final pace = (await repo.sessionPace(DateTime(2026, 9, 6).toUtc()))
          .requireValue;
      // Session b has fewer than 5 answers and is left out.
      expect(pace, [(seconds: 300, answers: 20, intros: 2)]);
    });

    test('Given first attempts, then the wrong ones are counted', () async {
      final repo = await _repo();
      final at = DateTime(2026, 10, 6, 9).toUtc();
      await repo.logAttempt(_log(at));
      await repo.logAttempt(_log(at, verdict: Verdict.wrong));
      await repo.logAttempt(_log(at, verdict: Verdict.wrong, first: false));
      await repo.logAttempt(_log(at, verdict: Verdict.override));
      final r = (await repo.firstAttemptsSince(DateTime(2026, 10, 1).toUtc()))
          .requireValue;
      expect((r.total, r.wrong), (3, 1));
    });

    group('due windows', () {
      late StudyRepository repo;

      setUp(() async {
        repo = await _repo();
        StudyCard c(String item, Duration inFuture, {bool suspended = false}) =>
            StudyCard(
              itemId: item,
              facet: const MeaningFacet(),
              state: CardState.review,
              due: _now.add(inFuture),
              createdAt: _now,
              stability: 10,
              suspended: suspended,
            );
        await repo.saveCards([
          c('noun-a', const Duration(hours: -1)),
          c('noun-b', const Duration(hours: 10)),
          c('noun-c', const Duration(days: 3)),
          c('noun-d', const Duration(days: 3), suspended: true),
        ]);
      });

      test('Given cards due in the next week, then they are counted without '
          'the overdue or suspended ones', () async {
        final n = await repo.dueCountBetween(
          _now,
          _now.add(const Duration(days: 7)),
        );
        expect(n.requireValue, 2);
      });

      test('Given cards due later, then the next due date is the '
          'earliest', () async {
        expect(
          (await repo.nextDueAfter(_now)).requireValue,
          _now.add(const Duration(hours: 10)),
        );
      });

      test('Given nothing due after a date, then no next due date', () async {
        final next = await repo.nextDueAfter(_now.add(const Duration(days: 9)));
        expect(next.requireValue, isNull);
      });
    });

    test('Given practice and cards, then the one-round-trip todayCounts '
        'agrees with the separate aggregates', () async {
      final repo = await _repo();
      final start = DateTime(2026, 10, 6, 18).toUtc();
      await repo.startSession(
        StudySession(id: 'cu', kind: SessionKind.catchup, startedAt: start),
      );
      await repo.logAttempt(_log(start, session: 'cu'));
      await repo.logAttempt(_log(start, verdict: Verdict.wrong));
      await repo.logAttempt(_log(DateTime(2026, 10, 1, 9).toUtc()));
      await repo.finishSession(
        'cu',
        endedAt: start.add(const Duration(minutes: 7)),
        itemsDone: 2,
        correctFirstTry: 1,
      );
      await repo.saveCards([
        StudyCard(
          itemId: 'noun-a',
          facet: const MeaningFacet(),
          state: CardState.review,
          due: _now.add(const Duration(hours: 10)),
          createdAt: _now,
          stability: 10,
        ),
      ]);
      final day = DateTime(2026, 10, 6).toUtc();
      final month = _now.subtract(const Duration(days: 30));
      final week = _now.add(const Duration(days: 7));
      final tomorrow = DateTime(2026, 10, 8).toUtc();
      final c = (await repo.todayCounts(
        nowUtc: _now,
        dayStartUtc: day,
        monthAgoUtc: month,
        weekEndUtc: week,
        tomorrowEndUtc: tomorrow,
      )).requireValue;
      final t = (await repo.totalsSince(day)).requireValue;
      final f = (await repo.firstAttemptsSince(month)).requireValue;
      expect(
        (
          c.answers,
          c.firstAttempts,
          c.firstTryCorrect,
          c.catchUpFirstAttempts,
          c.minutes,
        ),
        (
          t.answers,
          t.firstAttempts,
          t.firstTryCorrect,
          t.catchUpFirstAttempts,
          t.minutes,
        ),
      );
      expect((c.monthFirstAttempts, c.monthWrong), (f.total, f.wrong));
      expect(c.dueWeek, (await repo.dueCountBetween(_now, week)).requireValue);
      expect(
        c.dueTomorrow,
        (await repo.dueCountBetween(_now, tomorrow)).requireValue,
      );
      expect(c.nextDue, (await repo.nextDueAfter(_now)).requireValue);
      expect(c.nextDue, _now.add(const Duration(hours: 10)));
    });
  });
  group('XP (SQL)', () {
    test('Given one graded first attempt per verdict, a retry and a '
        'practice-only answer, then the SQL total matches xpFor for the '
        'graded ones only', () async {
      final repo = await _repo();
      final at = DateTime(2026, 10, 5, 12).toUtc();
      var expected = 0;
      for (final v in Verdict.values) {
        await repo.logAttempt(_log(at, verdict: v, rating: Rating.good));
        expected += xpFor(v, firstAttempt: true);
      }
      await repo.logAttempt(_log(at, first: false, rating: Rating.good));
      // Practice-only (no rating), e.g. a repeated topic session's extras.
      await repo.logAttempt(_log(at));

      final xp = (await repo.xpTotal()).requireValue;

      expect(xp, expected);
    });
  });
}
