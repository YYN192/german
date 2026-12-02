import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/features/today/domain/entities/today_inputs.dart';
import 'package:stufe/features/today/domain/entities/today_plan.dart';
import 'package:stufe/features/today/domain/services/today_planner.dart';

/// Tuesday 6 October 2026, 19:00 local time.
final _now = DateTime(2026, 10, 6, 19).toUtc();
final _today = DateTime(2026, 10, 6);

DateTime _daysAgo(int n) => DateTime(2026, 10, 6 - n);

/// Studied on [days] consecutive days ending [lastAgo] days ago, with
/// [answers] answers each.
Map<DateTime, int> _studied({
  int days = 20,
  int lastAgo = 1,
  int answers = 50,
}) => {for (var k = 0; k < days; k++) _daysAgo(lastAgo + k): answers};

const _pace = [
  PaceSample(seconds: 600, answers: 50, intros: 0),
  PaceSample(seconds: 600, answers: 50, intros: 0),
  PaceSample(seconds: 600, answers: 50, intros: 0),
];

TodayInputs _inputs({
  DateTime? now,
  int due = 12,
  int newCount = 5,
  bool anyNewLeft = true,
  int introducedTotal = 100,
  int introducedToday = 0,
  bool hasHistory = true,
  TodayTotals today = const TodayTotals(),
  Map<DateTime, int>? studied,
  List<PaceSample> pace = _pace,
  int firstAttempts30 = 100,
  int wrongFirstAttempts30 = 15,
  int dueSoon7 = 140,
  int tomorrowDue = 18,
  List<String> leeches = const [],
  String? guideTopic,
  double stepMastery = 0.38,
  double? meanRecall,
  int reviewCards = 400,
  int maxReviews = 150,
}) => TodayInputs(
  nowUtc: now ?? _now,
  newItemsPerDay: 10,
  maxReviewsPerSession: maxReviews,
  dueCount: due,
  newToday: NewItemsInfo(
    count: newCount,
    topicId: 'gender_die',
    topicTitle: 'Which nouns are die',
    nounOne: 'noun',
    nounOther: 'nouns',
  ),
  anyNewLeft: anyNewLeft,
  introducedTotal: introducedTotal,
  introducedToday: introducedToday,
  hasHistory: hasHistory,
  today: today,
  studiedDays: studied ?? _studied(),
  pace: pace,
  firstAttempts30: firstAttempts30,
  wrongFirstAttempts30: wrongFirstAttempts30,
  dueSoon7: dueSoon7,
  tomorrowDue: tomorrowDue,
  leechItemIds: leeches,
  nextGuideTopicId: guideTopic,
  nextGuideTopicTitle: guideTopic == null ? null : 'Which nouns are das',
  stepTopicId: 'gender_die',
  stepTopicTitle: 'Which nouns are die',
  stepMastery: stepMastery,
  meanRecall: meanRecall,
  reviewCards: reviewCards,
);

void main() {
  group('planToday: one case per row of the States table', () {
    final cases =
        <
          ({
            String name,
            TodayInputs input,
            void Function(TodayPlan p) expectThat,
          })
        >[
          (
            name:
                'Given a fresh install, then it is the first run and Begin '
                'starts a general session',
            input: _inputs(
              due: 0,
              newCount: 10,
              introducedTotal: 0,
              hasHistory: false,
              studied: {},
              pace: const [],
              firstAttempts30: 0,
            ),
            expectThat: (p) {
              expect(p.hero, isA<FirstRunHero>());
              expect((p.hero as FirstRunHero).newItems.count, 10);
              expect(p.primary, const StartGeneral());
              expect(p.secondary, isNull);
              expect(p.lines, isEmpty);
            },
          ),
          (
            name:
                'Given reviews and new items, then the plan has both lines '
                'and Start',
            input: _inputs(due: 12, newCount: 5),
            expectThat: (p) {
              final h = p.hero as PlanHero;
              expect(
                (h.reviews, h.newItems.count, h.note),
                (12, 5, PlanNote.none),
              );
              expect(p.lines, [
                const PlanLine.reviews(12),
                const PlanLine.newItems(5, 'Which nouns are die'),
              ]);
              expect(p.primary, const StartGeneral());
            },
          ),
          (
            name:
                "Given reviews and today's new items used up, then it says "
                'the cap is reached',
            input: _inputs(due: 14, newCount: 0, introducedToday: 10),
            expectThat: (p) {
              expect((p.hero as PlanHero).note, PlanNote.capReached);
              expect(p.lines, [const PlanLine.reviews(14)]);
            },
          ),
          (
            name:
                'Given reviews and every item introduced, then it says the '
                'course is introduced',
            input: _inputs(due: 14, newCount: 0, anyNewLeft: false),
            expectThat: (p) =>
                expect((p.hero as PlanHero).note, PlanNote.courseIntroduced),
          ),
          (
            name:
                'Given only new items, then it says there is nothing to '
                'review and offers no 5-minute option',
            input: _inputs(due: 0, newCount: 5),
            expectThat: (p) {
              expect((p.hero as PlanHero).note, PlanNote.newOnly);
              expect(p.secondary, isNull);
            },
          ),
          (
            name:
                'Given answers today and more still planned, then it '
                'continues',
            input: _inputs(
              due: 8,
              newCount: 0,
              introducedToday: 10,
              today: const TodayTotals(answers: 14, firstAttempts: 12),
            ),
            expectThat: (p) {
              expect(p.hero, const ContinueHero(done: 12, left: 8, minutes: 2));
              expect(p.primary, const StartGeneral());
            },
          ),
          (
            name:
                'Given a backlog after 10 days away, then catch-up with a '
                'welcome',
            input: _inputs(
              due: 274,
              studied: _studied(lastAgo: 11),
              meanRecall: 0.82,
            ),
            expectThat: (p) {
              final h = p.hero as CatchUpHero;
              expect(h.welcome, isTrue);
              expect(h.take, 43);
              expect(h.recallTenths, 8);
              expect(p.primary, const StartCatchUp(43));
              expect(p.lines, [const PlanLine.catchUp(43, 274)]);
            },
          ),
          (
            name:
                'Given a backlog without a break, then catch-up without a '
                'welcome (overloaded)',
            input: _inputs(due: 312, meanRecall: 0.9),
            expectThat: (p) {
              final h = p.hero as CatchUpHero;
              expect(h.welcome, isFalse);
              expect(h.recallTenths, isNull);
              expect(p.primary, const StartCatchUp(43));
            },
          ),
          (
            name:
                'Given a small gap and a normal load, then the normal plan '
                'with "Welcome back."',
            input: _inputs(due: 30, studied: _studied(lastAgo: 4)),
            expectThat: (p) {
              expect(p.hero, isA<PlanHero>());
              expect(p.welcomeBack, isTrue);
            },
          ),
          (
            name:
                'Given everything done today, then finished with crossed-off '
                'lines and tomorrow',
            input: _inputs(
              due: 0,
              newCount: 0,
              introducedToday: 5,
              today: const TodayTotals(
                answers: 34,
                firstAttempts: 31,
                firstTryCorrect: 27,
                minutes: 9,
              ),
              leeches: ['noun-wein'],
              guideTopic: 'gender_das',
            ),
            expectThat: (p) {
              final h = p.hero as FinishedHero;
              expect((h.answers, h.firstTryCorrect, h.minutes), (31, 27, 9));
              expect(h.next, isA<ReviewsTomorrow>());
              expect(p.lines, [
                const PlanLine.reviews(26, done: true),
                const PlanLine.newItems(5, null, done: true),
              ]);
              expect(p.primary, isNull);
              expect(p.extras, [
                const PractiseWeak(['noun-wein']),
                const ReadGuide('gender_das', 'Which nouns are das'),
                const PractiseTopic('gender_die', 'Which nouns are die'),
              ]);
            },
          ),
          (
            name:
                'Given nothing due and no practice today, then nothing due '
                '(never "done" without practice)',
            input: _inputs(due: 0, newCount: 0, tomorrowDue: 0),
            expectThat: (p) {
              expect(p.hero, const NothingDueHero(next: NothingScheduled()));
            },
          ),
        ];
    for (final c in cases) {
      test(c.name, () => c.expectThat(planToday(c.input)));
    }
  });

  group('planToday: tie-breaks', () {
    test('Given catch-up and answers today, then catch-up wins and keeps '
        "the day's budget", () {
      final p = planToday(
        _inputs(
          due: 274,
          studied: _studied(lastAgo: 11),
          today: const TodayTotals(
            answers: 25,
            firstAttempts: 20,
            catchUpFirstAttempts: 20,
          ),
        ),
      );
      expect((p.hero as CatchUpHero).take, 23);
    });

    test("Given today's catch-up budget used, then finished, with the next "
        'catch-up tomorrow', () {
      final p = planToday(
        _inputs(
          due: 231,
          today: const TodayTotals(
            answers: 50,
            firstAttempts: 43,
            catchUpFirstAttempts: 43,
            minutes: 9,
          ),
        ),
      );
      expect((p.hero as FinishedHero).next, const CatchUpTomorrow(43, 231));
      expect(p.primary, isNull);
    });

    test('Given reviews within five minutes, then no "Just 5 minutes"', () {
      final p = planToday(_inputs(due: 8, newCount: 0));
      expect(p.secondary, isNull);
    });

    test('Given more reviews than five minutes hold, then "Just 5 minutes" '
        'with the quick limit', () {
      final p = planToday(_inputs(due: 40));
      // 12 s a screen (600 s / 50), 15 % wrong: 300 / 13.8 = 21.
      expect(p.secondary, const StartQuick(21));
    });

    test('Given a first run with due cards from an imported backup, then it '
        'is not a first run', () {
      final p = planToday(
        _inputs(introducedTotal: 0, hasHistory: true, due: 5, newCount: 0),
      );
      expect(p.hero, isNot(isA<FirstRunHero>()));
    });
  });

  group('late overlay', () {
    for (final (hour, late) in [
      (21, false),
      (22, true),
      (4, true),
      (5, false),
    ]) {
      test('Given $hour:00 local, then late is $late', () {
        final p = planToday(_inputs(now: DateTime(2026, 10, 6, hour).toUtc()));
        expect(p.late, late);
      });
    }
  });

  group('re-entry pacing (the worked examples, U = 50, w = 0.15, f = 20)', () {
    // B = round(50 / 1.15) = 43; 2B = 86.
    final rows =
        <
          ({
            int away,
            int due,
            Type hero,
            bool? welcome,
            int? take,
            CatchUpPace? pace,
          })
        >[
          (
            away: 0,
            due: 30,
            hero: PlanHero,
            welcome: null,
            take: null,
            pace: null,
          ),
          (
            away: 1,
            due: 60,
            hero: PlanHero,
            welcome: null,
            take: null,
            pace: null,
          ),
          (
            away: 3,
            due: 95,
            hero: CatchUpHero,
            welcome: true,
            take: 43,
            pace: const NoPaceLine(),
          ),
          (
            away: 10,
            due: 274,
            hero: CatchUpHero,
            welcome: true,
            take: 43,
            pace: const CaughtUpIn(9),
          ),
          (
            away: 30,
            due: 610,
            hero: CatchUpHero,
            welcome: true,
            take: 43,
            pace: const CaughtUpIn(23),
          ),
          (
            away: 45,
            due: 900,
            hero: CatchUpHero,
            welcome: true,
            take: 43,
            pace: const NoPaceLine(),
          ),
          (
            away: 2,
            due: 1000,
            hero: CatchUpHero,
            welcome: false,
            take: 43,
            pace: const NoPaceLine(),
          ),
        ];
    for (final r in rows) {
      test('Given ${r.away} days away and ${r.due} due, then ${r.hero}'
          '${r.take == null ? '' : ' of ${r.take}'}', () {
        // "Away" counts the days without practice before today.
        final p = planToday(
          _inputs(
            due: r.due,
            studied: _studied(lastAgo: r.away + 1),
          ),
        );
        expect(p.hero.runtimeType, r.hero);
        if (p.hero case final CatchUpHero h) {
          expect(h.welcome, r.welcome);
          expect(h.take, r.take);
          expect(h.pace, r.pace);
          expect(p.primary, StartCatchUp(r.take!));
        }
      });
    }

    test('Given fewer daily slots than cards falling due, then "this will '
        'take a while"', () {
      expect(
        catchUpPace(due: 500, budget: 40, dueSoon7: 300),
        const CatchUpSlow(),
      );
    });

    test('Given fewer than 3 studied days, then the budget is 40', () {
      final i = _inputs(studied: _studied(days: 2));
      expect(dailyBudget(i, estimatePace(i)), 40);
    });

    test('Given a heavy usual day, then the budget is capped at 80', () {
      final i = _inputs(studied: _studied(answers: 300));
      expect(dailyBudget(i, estimatePace(i)), 80);
    });

    test('Given a session cap below 20, then the budget follows the cap', () {
      final i = _inputs(maxReviews: 15);
      expect(dailyBudget(i, estimatePace(i)), 15);
    });

    test('Given a 30-day break, then the usual day still comes from studied '
        'days, not calendar days', () {
      final i = _inputs(studied: _studied(lastAgo: 31));
      expect(dailyBudget(i, estimatePace(i)), 43);
    });
  });

  group('minute estimate', () {
    test('Given no history, then 12 s a screen and 15 % wrong', () {
      final pace = estimatePace(
        _inputs(pace: const [], firstAttempts30: 0, hasHistory: false),
      );
      expect((pace.secondsPerScreen, pace.wrongShare), (12.0, 0.15));
      // 10 new items: 10 × 2.15 screens × 12 s = 258 s → 4 min.
      expect(pace.minutes(0, 10), 4);
    });

    test(
      'Given fewer than 3 sessions, then the median answer time plus 5 s',
      () {
        final pace = estimatePace(
          TodayInputs(
            nowUtc: _now,
            newItemsPerDay: 10,
            maxReviewsPerSession: 150,
            dueCount: 0,
            newToday: const NewItemsInfo(count: 0),
            anyNewLeft: true,
            introducedTotal: 1,
            introducedToday: 0,
            hasHistory: true,
            medianResponseMs: 4000,
          ),
        );
        expect(pace.secondsPerScreen, 9);
      },
    );

    test('Given sessions with intro cards, then intros count as screens', () {
      final pace = estimatePace(
        _inputs(
          pace: const [
            PaceSample(seconds: 300, answers: 20, intros: 5),
            PaceSample(seconds: 300, answers: 20, intros: 5),
            PaceSample(seconds: 300, answers: 20, intros: 5),
          ],
        ),
      );
      expect(pace.secondsPerScreen, 12);
    });

    test('Given an outlier pace, then it is clamped to 3–60 s', () {
      final slow = estimatePace(
        _inputs(
          pace: const [
            PaceSample(seconds: 9000, answers: 10, intros: 0),
            PaceSample(seconds: 9000, answers: 10, intros: 0),
            PaceSample(seconds: 9000, answers: 10, intros: 0),
          ],
        ),
      );
      expect(slow.secondsPerScreen, 60);
    });

    test('Given one quick review, then 1 minute, never "0 minutes"', () {
      expect(const Pace(3, 0).minutes(1, 0), 1);
    });

    test('Given nothing to do, then 0 minutes', () {
      expect(const Pace(3, 0).minutes(0, 0), 0);
    });

    test('Given half the first attempts wrong or more, then the share is '
        'capped at 0.5', () {
      final pace = estimatePace(
        _inputs(firstAttempts30: 10, wrongFirstAttempts30: 9),
      );
      expect(pace.wrongShare, 0.5);
    });
  });

  group('gapDays', () {
    test('Given practice today, then 0', () {
      expect(gapDays([_today], _today), 0);
    });

    test('Given practice yesterday, then 0', () {
      expect(gapDays([_daysAgo(1)], _today), 0);
    });

    test('Given the last practice on Friday and today Tuesday, then 3', () {
      expect(gapDays([DateTime(2026, 10, 2)], _today), 3);
    });

    test('Given no practice ever, then 0', () {
      expect(gapDays(const [], _today), 0);
    });

    test('Given a gap across the October DST change, then whole days', () {
      // 25 October 2026 is 25 hours long in Europe/Sofia.
      expect(gapDays([DateTime(2026, 10, 24)], DateTime(2026, 10, 27)), 2);
    });

    test('Given a gap across the March DST change, then whole days', () {
      // 29 March 2026 is 23 hours long in Europe/Sofia.
      expect(gapDays([DateTime(2026, 3, 28)], DateTime(2026, 3, 31)), 2);
    });
  });
}
