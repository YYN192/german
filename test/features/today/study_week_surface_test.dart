import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/features/content/domain/entities/course.dart';
import 'package:stufe/features/today/domain/services/study_week.dart';
import 'package:stufe/features/today/domain/services/today_surface.dart';

const _surface = TodaySurface(
  weekdayItemIds: [
    'noun-montag',
    'noun-dienstag',
    'noun-mittwoch',
    'noun-donnerstag',
    'noun-freitag',
    'noun-samstag',
    'noun-sonntag',
  ],
  monthItemIds: [
    'noun-januar',
    'noun-februar',
    'noun-maerz',
    'noun-april',
    'noun-mai',
    'noun-juni',
    'noun-juli',
    'noun-august',
    'noun-september',
    'noun-oktober',
    'noun-november',
    'noun-dezember',
  ],
  greetings: [
    SurfaceGreeting(
      fromMinute: 5 * 60,
      toMinute: 11 * 60,
      german: 'Guten Morgen!',
      requires: ['phrase-guten-morgen'],
    ),
    SurfaceGreeting(
      fromMinute: 17 * 60,
      toMinute: 22 * 60,
      german: 'Guten Abend!',
      requires: ['noun-abend', 'phrase-guten-tag'],
    ),
  ],
);

String? _lemma(String id) => switch (id) {
  'noun-dienstag' => 'Dienstag',
  'noun-oktober' => 'Oktober',
  'noun-montag' => 'Montag',
  _ => null,
};

void main() {
  group('studyWeek', () {
    final tuesday = DateTime(2026, 10, 6);

    StudyWeek mondayStudied() => studyWeek(
      today: tuesday,
      studiedDays: [DateTime(2026, 10, 5)],
      target: 5,
    );

    test('Given today Tuesday, then the week runs Monday to Sunday', () {
      final w = mondayStudied();
      expect(
        (w.days.first, w.days.last),
        (DateTime(2026, 10, 5), DateTime(2026, 10, 11)),
      );
    });

    test('Given Monday studied and today Tuesday, then Monday is studied, '
        'today open and the rest of the week ahead', () {
      expect(mondayStudied().marks, [
        WeekDayMark.studied,
        WeekDayMark.today,
        ...List.filled(5, WeekDayMark.future),
      ]);
    });

    test('Given one day studied of a target of 5, then 1 studied and the '
        'goal not reached', () {
      final w = mondayStudied();
      expect((w.studied, w.goalReached), (1, false));
    });

    group('a new week', () {
      StudyWeek fresh() => studyWeek(
        today: DateTime(2026, 10, 12),
        studiedDays: [for (var d = 5; d <= 11; d++) DateTime(2026, 10, d)],
        target: 5,
      );

      test('Given last week studied every day, then this week counts 0', () {
        expect(fresh().studied, 0);
      });

      test('Given today Monday, then the week starts with today', () {
        expect(fresh().marks.first, WeekDayMark.today);
      });
    });

    test('Given a missed past day, then it is a rest day, never a miss', () {
      final w = studyWeek(
        today: DateTime(2026, 10, 8),
        studiedDays: [DateTime(2026, 10, 5)],
        target: 5,
      );
      expect(w.marks.take(4), [
        WeekDayMark.studied,
        WeekDayMark.rest,
        WeekDayMark.rest,
        WeekDayMark.today,
      ]);
    });

    test('Given the target reached, then goalReached', () {
      final w = studyWeek(
        today: DateTime(2026, 10, 9),
        studiedDays: [for (var d = 5; d <= 9; d++) DateTime(2026, 10, d)],
        target: 5,
      );
      expect(w.goalReached, isTrue);
    });

    test('Given the week of the October DST change, then seven calendar '
        'days', () {
      final w = studyWeek(
        today: DateTime(2026, 10, 25),
        studiedDays: const [],
        target: 5,
      );
      expect(w.days, [for (var d = 19; d <= 25; d++) DateTime(2026, 10, d)]);
    });
  });

  group('pageNumber', () {
    test('Given no studied day, then page 1', () {
      expect(pageNumber(today: DateTime(2026, 10, 6), studiedDays: []), 1);
    });

    /// The page on each of 60 days, studying two days out of three.
    List<int> pages() {
      final studied = <DateTime>[];
      return [
        for (var d = 0; d < 60; d++)
          () {
            final day = DateTime(2026, 9, 1 + d);
            final page = pageNumber(today: day, studiedDays: studied);
            if (d % 3 != 0) {
              studied.add(day);
            }
            return page;
          }(),
      ];
    }

    test('Given 60 days with gaps, then the page never decreases', () {
      final p = pages();
      for (var i = 1; i < p.length; i++) {
        expect(p[i], greaterThanOrEqualTo(p[i - 1]), reason: 'day $i');
      }
    });

    test('Given 40 studied days before day 60, then page 40', () {
      expect(pages().last, 40);
    });

    test('Given today studied, then today keeps the same page', () {
      final today = DateTime(2026, 10, 6);
      expect(
        pageNumber(today: today, studiedDays: [DateTime(2026, 10, 5), today]),
        2,
      );
    });
  });

  group('local day boundaries', () {
    for (final (name, local) in [
      ('23:59', DateTime(2026, 10, 6, 23, 59)),
      ('00:01', DateTime(2026, 10, 7, 0, 1)),
      ('noon on the March DST day', DateTime(2026, 3, 29, 12)),
      ('23:30 on the October DST day', DateTime(2026, 10, 25, 23, 30)),
    ]) {
      test('Given an answer at $name, then it falls on its own calendar '
          'day', () {
        expect(
          localDay(local.toUtc()),
          DateTime(local.year, local.month, local.day),
        );
      });
    }
  });

  group('surfaceText', () {
    final evening = DateTime(2026, 10, 6, 19);

    test('Given the weekday and month introduced, then the German date', () {
      final s = surfaceText(
        local: evening,
        surface: _surface,
        introduced: {'noun-dienstag', 'noun-oktober'},
        lemmaOf: _lemma,
      );
      expect(s.germanDate, 'Dienstag, 6. Oktober');
    });

    test('Given the greeting words not introduced, then no German '
        'greeting', () {
      final s = surfaceText(
        local: evening,
        surface: _surface,
        introduced: {'noun-dienstag', 'noun-oktober'},
        lemmaOf: _lemma,
      );
      expect(s.germanGreeting, isNull);
    });

    test('Given only the weekday introduced, then English, never mixed', () {
      final s = surfaceText(
        local: evening,
        surface: _surface,
        introduced: {'noun-dienstag'},
        lemmaOf: _lemma,
      );
      expect(s.germanDate, isNull);
    });

    test('Given every word of the greeting introduced, then German', () {
      final s = surfaceText(
        local: evening,
        surface: _surface,
        introduced: {'noun-abend', 'phrase-guten-tag'},
        lemmaOf: _lemma,
      );
      expect(s.germanGreeting, 'Guten Abend!');
    });

    test('Given late at night, then no German greeting', () {
      final s = surfaceText(
        local: DateTime(2026, 10, 6, 23),
        surface: _surface,
        introduced: {'noun-abend', 'phrase-guten-tag'},
        lemmaOf: _lemma,
      );
      expect((s.slot, s.germanGreeting), (GreetingSlot.late, null));
    });

    test('Given no surface block in the course, then English only', () {
      final s = surfaceText(
        local: evening,
        surface: null,
        introduced: {'noun-dienstag', 'noun-oktober'},
        lemmaOf: _lemma,
      );
      expect(s.anyGerman, isFalse);
    });

    for (final (hour, slot) in [
      (4, GreetingSlot.late),
      (5, GreetingSlot.morning),
      (11, GreetingSlot.day),
      (17, GreetingSlot.evening),
      (22, GreetingSlot.late),
    ]) {
      test('Given $hour:00, then $slot', () {
        expect(greetingSlot(DateTime(2026, 10, 6, hour)), slot);
      });
    }
  });
}
