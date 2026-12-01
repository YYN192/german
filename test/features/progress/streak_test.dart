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
      expect(xpFor(Verdict.override, firstAttempt: true), 10);
      expect(xpFor(Verdict.almost, firstAttempt: true), 5);
      expect(xpFor(Verdict.wrong, firstAttempt: true), 2);
    });

    test('Given a retry, then no XP', () {
      expect(xpFor(Verdict.correct, firstAttempt: false), 0);
    });
  });
}
