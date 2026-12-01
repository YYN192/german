import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/features/progress/domain/services/streak.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';

/// Monday 2026-11-30 to Sunday 2026-12-06; the week before starts 11-23.
DateTime _d(int month, int day) => DateTime(2026, month, day);

void main() {
  group('streak', () {
    final wed = _d(12, 2);

    test('Given no studied days, then no streak', () {
      expect(streak(today: wed, studiedDays: const []), StreakInfo.none);
    });

    test(
      'Given Monday to Wednesday studied, then a streak of 3 done today',
      () {
        final s = streak(today: wed, studiedDays: [_d(12, 1), _d(11, 30), wed]);
        expect(s.current, 3);
        expect(s.todayDone, isTrue);
        expect(s.forgiven, isEmpty);
      },
    );

    test('Given Monday and Tuesday studied and today not yet, then the streak '
        'stays 2 and today is open', () {
      final s = streak(today: wed, studiedDays: [_d(11, 30), _d(12, 1)]);
      expect(s.current, 2);
      expect(s.todayDone, isFalse);
    });

    test('Given one missed day in a week, then it is forgiven and the run '
        'goes on', () {
      final s = streak(today: wed, studiedDays: [_d(11, 30), wed]);
      expect(s.current, 2);
      expect(s.forgiven, {_d(12, 1)});
    });

    test('Given two missed days in the same week, then the run restarts', () {
      final s = streak(
        today: _d(12, 4),
        studiedDays: [_d(11, 30), _d(12, 3), _d(12, 4)],
      );
      expect(s.current, 2);
      expect(s.longest, 2);
      expect(s.forgiven, isEmpty);
    });

    test('Given a missed Sunday and a missed Monday, then the run restarts: '
        'two missed days in a row are never forgiven, even across weeks', () {
      final s = streak(
        today: wed,
        studiedDays: [_d(11, 27), _d(11, 28), _d(12, 1), wed],
      );
      expect(s.current, 2);
      expect(s.forgiven, isEmpty);
    });

    test(
      'Given one missed day in each of two weeks, then both are forgiven',
      () {
        final s = streak(
          today: wed,
          studiedDays: [
            for (var d = 23; d <= 29; d++)
              if (d != 25) _d(11, d),
            _d(11, 30),
            wed,
          ],
        );
        expect(s.current, 8);
        expect(s.forgiven, {_d(11, 25), _d(12, 1)});
      },
    );

    test('Given an old run of 5 and a new run of 2, then longest is 5', () {
      final s = streak(
        today: wed,
        studiedDays: [for (var d = 16; d <= 20; d++) _d(11, d), _d(12, 1), wed],
      );
      expect(s.current, 2);
      expect(s.longest, 5);
    });
  });

  group('xpFor', () {
    test('Given first attempts, then correct 10, almost 5, wrong 2', () {
      expect(xpFor(Verdict.correct, firstAttempt: true), 10);
      expect(xpFor(Verdict.almost, firstAttempt: true), 5);
      expect(xpFor(Verdict.wrong, firstAttempt: true), 2);
    });

    test('Given "I knew it", then it earns what a wrong answer earns, so '
        'pressing it never pays', () {
      expect(
        xpFor(Verdict.override, firstAttempt: true),
        xpFor(Verdict.wrong, firstAttempt: true),
      );
    });

    test('Given a retry, then no XP', () {
      expect(xpFor(Verdict.correct, firstAttempt: false), 0);
    });
  });

  group('milestones', () {
    StreakInfo s(int current, int longest, {bool today = true}) => StreakInfo(
      current: current,
      longest: longest,
      todayDone: today,
      forgiven: const {},
    );

    test('Given nothing new, then no milestone', () {
      expect(
        milestones(before: s(3, 5), after: s(3, 5), xpBefore: 40, xpAfter: 60),
        isEmpty,
      );
    });

    test('Given today was not counted before and is now, then today counts '
        'comes first', () {
      expect(
        milestones(
          before: s(3, 5, today: false),
          after: s(4, 5),
          xpBefore: 0,
          xpAfter: 0,
        ),
        [const TodayCounts()],
      );
    });

    test('Given the streak passes 7 and its old best, then the 7-day mark '
        'and the new best', () {
      expect(
        milestones(
          before: s(6, 6, today: false),
          after: s(7, 7),
          xpBefore: 0,
          xpAfter: 0,
        ),
        [const TodayCounts(), const StreakMilestone(7), const NewBestStreak(7)],
      );
    });

    test('Given a streak of 1, then it is not called a new best', () {
      expect(
        milestones(
          before: StreakInfo.none,
          after: s(1, 1),
          xpBefore: 0,
          xpAfter: 0,
        ),
        [const TodayCounts()],
      );
    });

    test('Given XP crosses 2,000, then the 2,000 mark', () {
      expect(
        milestones(
          before: s(2, 9),
          after: s(2, 9),
          xpBefore: 1990,
          xpAfter: 2030,
        ),
        [const XpMilestone(2000)],
      );
    });
  });
}
