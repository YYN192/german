/// Today's next-action logic and its numbers (TODAY_DECISION.md →
/// "Next-action logic", "Re-entry after a break"). Pure Dart: every input
/// arrives in [TodayInputs], including the time.
library;

import 'dart:math' as math;

import 'package:stufe/core/time/clock.dart';
import 'package:stufe/features/today/domain/entities/today_inputs.dart';
import 'package:stufe/features/today/domain/entities/today_plan.dart';

/// Seconds per screen before there is any history.
const defaultSecondsPerScreen = 12.0;

/// Wrong share of first attempts before there is any history.
const defaultWrongShare = 0.15;

/// Daily catch-up budget without enough history (studied days).
const defaultBudget = 40;

/// The learner's pace: wall-clock seconds per screen (answers and intro
/// cards, feedback and Continue included) and how often a first attempt
/// is wrong (each wrong answer comes back once more).
final class Pace {
  const Pace(this.secondsPerScreen, this.wrongShare);

  final double secondsPerScreen;
  final double wrongShare;

  /// Screens a session of [reviews] reviews and [newItems] new items shows:
  /// a review is one answer, a new item an intro plus a first retrieval;
  /// wrong answers come back once.
  double screens(int reviews, int newItems) =>
      reviews * (1 + wrongShare) + newItems * (2 + wrongShare);

  /// "About N minutes", never 0.
  int minutes(int reviews, int newItems) {
    if (reviews == 0 && newItems == 0) {
      return 0;
    }
    final m = (screens(reviews, newItems) * secondsPerScreen / 60).round();
    return m < 1 ? 1 : m;
  }

  /// Reviews that fit in about five minutes ("Just 5 minutes").
  int get quickLimit {
    final n = (300 / (secondsPerScreen * (1 + wrongShare))).floor();
    return n < 5 ? 5 : n;
  }
}

double _median(List<double> xs) {
  final s = [...xs]..sort();
  final mid = s.length ~/ 2;
  return s.length.isOdd ? s[mid] : (s[mid - 1] + s[mid]) / 2;
}

/// Pace from the last finished sessions (wall seconds per screen, median,
/// clamped to 3–60 s). With fewer than 3 usable sessions: the median
/// time to answer plus 5 s for feedback, or 12 s without any attempt.
Pace estimatePace(TodayInputs i) {
  final usable = [
    for (final p in i.pace.take(10))
      if (p.answers >= 5 && p.seconds > 0) p.seconds / p.screens,
  ];
  final double sps;
  if (usable.length >= 3) {
    sps = _median(usable).clamp(3, 60).toDouble();
  } else if (i.medianResponseMs != null) {
    sps = (i.medianResponseMs! / 1000 + 5).clamp(3, 60).toDouble();
  } else {
    sps = defaultSecondsPerScreen;
  }
  final w = i.firstAttempts30 == 0
      ? defaultWrongShare
      : (i.wrongFirstAttempts30 / i.firstAttempts30).clamp(0, 0.5).toDouble();
  return Pace(sps, w);
}

/// Whole days strictly between the last studied day and today: 0 when
/// the learner studied today or yesterday. Calendar arithmetic, so DST
/// days (23 or 25 hours) count as one day.
int gapDays(Iterable<DateTime> studiedDays, DateTime today) {
  DateTime? last;
  for (final d in studiedDays) {
    if (!d.isAfter(today) && (last == null || d.isAfter(last))) {
      last = d;
    }
  }
  if (last == null) {
    return 0;
  }
  final days = _dayNumber(today) - _dayNumber(last) - 1;
  return days < 0 ? 0 : days;
}

int _dayNumber(DateTime localMidnight) =>
    DateTime.utc(
      localMidnight.year,
      localMidnight.month,
      localMidnight.day,
    ).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

/// The daily catch-up budget B: the reviews the learner usually gets
/// through in a day (median answers over the last 30 studied days before
/// today, re-asks removed), between 20 and min(80, the session cap).
/// Studied days, not calendar days, so a long break doesn't erase the
/// habit. Fewer than 3 studied days: 40.
int dailyBudget(TodayInputs i, Pace pace) {
  final today = localDay(i.nowUtc);
  final days = [
    for (final d in i.studiedDays.keys)
      if (d.isBefore(today)) d,
  ]..sort((a, b) => b.compareTo(a));
  final counts = [for (final d in days.take(30)) i.studiedDays[d]!.toDouble()];
  final upper = math.min(80, i.maxReviewsPerSession);
  final lower = math.min(20, upper);
  final raw = counts.length < 3
      ? defaultBudget
      : (_median(counts) / (1 + pace.wrongShare)).round();
  return raw.clamp(lower, upper);
}

/// The pace line of a catch-up plan.
CatchUpPace catchUpPace({
  required int due,
  required int budget,
  required int dueSoon7,
}) {
  final perDay = dueSoon7 / 7;
  if (budget <= perDay) {
    return const CatchUpSlow();
  }
  final days = ((due - 2 * budget) / (budget - perDay)).ceil();
  return days >= 2 && days <= 30 ? CaughtUpIn(days) : const NoPaceLine();
}

/// Local 22:00–04:59.
bool isLate(DateTime nowUtc) {
  final h = nowUtc.toLocal().hour;
  return h >= 22 || h < 5;
}

/// When the next reviews come. A load tomorrow that will be a catch-up
/// (more than twice the budget) is described as tomorrow's budget, so the
/// minutes never describe a session that won't happen.
NextReviews nextReviews(TodayInputs i, Pace pace, int budget) {
  if (i.tomorrowDue > 2 * budget) {
    return CatchUpTomorrow(budget, i.tomorrowDue);
  }
  if (i.tomorrowDue > 0) {
    final r = math.min(i.tomorrowDue, i.maxReviewsPerSession);
    return ReviewsTomorrow(i.tomorrowDue, pace.minutes(r, 0));
  }
  if (i.nextDue != null) {
    return ReviewsOn(localDay(i.nextDue!));
  }
  return const NothingScheduled();
}

List<TodayAction> _extras(TodayInputs i) => [
  if (i.leechItemIds.isNotEmpty) PractiseWeak(i.leechItemIds),
  if (i.nextGuideTopicId != null)
    ReadGuide(i.nextGuideTopicId!, i.nextGuideTopicTitle ?? ''),
  if (i.stepTopicId != null &&
      i.stepMastery < 1 &&
      i.anyNewLeft &&
      i.newToday.count == 0)
    PractiseTopic(i.stepTopicId!, i.stepTopicTitle ?? ''),
];

/// Today's plan (TODAY_DECISION.md → Next-action logic). Tie-breaks:
/// first run wins over everything; catch-up wins over continuing (a second
/// visit after a break keeps the day's budget); "finished" needs practice
/// today; "Just 5 minutes" only when it differs from the primary action.
TodayPlan planToday(TodayInputs i) {
  final pace = estimatePace(i);
  final today = localDay(i.nowUtc);
  final late = isLate(i.nowUtc);
  final gap = gapDays(i.studiedDays.keys, today);
  final q = pace.quickLimit;

  if (!i.hasHistory && i.introducedTotal == 0) {
    return TodayPlan(
      hero: FirstRunHero(
        newItems: i.newToday,
        minutes: pace.minutes(0, i.newToday.count),
      ),
      lines: const [],
      primary: i.newToday.count > 0 ? const StartGeneral() : null,
      late: late,
      reason: 'first run: nothing introduced, no attempts',
    );
  }

  final budget = dailyBudget(i, pace);
  if (i.dueCount > 2 * budget) {
    final take = math.min(budget - i.today.catchUpFirstAttempts, i.dueCount);
    if (take <= 0) {
      return TodayPlan(
        hero: FinishedHero(
          answers: i.today.firstAttempts,
          firstTryCorrect: i.today.firstTryCorrect,
          minutes: i.today.minutes,
          next: CatchUpTomorrow(budget, i.dueCount),
        ),
        lines: [PlanLine.reviews(i.today.firstAttempts, done: true)],
        extras: _extras(i),
        late: late,
        reason: "catch-up: today's budget ($budget) is used",
      );
    }
    final welcome = gap >= 3;
    final recall = welcome && i.meanRecall != null && i.reviewCards >= 20
        ? (i.meanRecall! * 10).round().clamp(1, 10)
        : null;
    return TodayPlan(
      hero: CatchUpHero(
        welcome: welcome,
        take: take,
        due: i.dueCount,
        minutes: pace.minutes(take, 0),
        pace: catchUpPace(
          due: i.dueCount,
          budget: budget,
          dueSoon7: i.dueSoon7,
        ),
        recallTenths: recall,
      ),
      lines: [PlanLine.catchUp(take, i.dueCount)],
      primary: StartCatchUp(take),
      secondary: q < take ? StartCatchUp(q) : null,
      late: late,
      reason: 'catch-up: ${i.dueCount} due > 2 × budget $budget, gap $gap days',
    );
  }

  final r = math.min(i.dueCount, i.maxReviewsPerSession);
  final n = i.newToday.count;
  if (r == 0 && n == 0) {
    final next = nextReviews(i, pace, budget);
    if (i.today.answers > 0) {
      final reviewed = i.today.firstAttempts - i.introducedToday;
      return TodayPlan(
        hero: FinishedHero(
          answers: i.today.firstAttempts,
          firstTryCorrect: i.today.firstTryCorrect,
          minutes: i.today.minutes,
          next: next,
        ),
        lines: [
          if (reviewed > 0) PlanLine.reviews(reviewed, done: true),
          if (i.introducedToday > 0)
            PlanLine.newItems(i.introducedToday, null, done: true),
        ],
        extras: _extras(i),
        late: late,
        reason: 'nothing left today, studied today',
      );
    }
    return TodayPlan(
      hero: NothingDueHero(next: next),
      lines: const [],
      extras: _extras(i),
      late: late,
      reason: 'nothing due and nothing new, not studied today',
    );
  }

  final minutes = pace.minutes(r, n);
  final lines = [
    if (r > 0) PlanLine.reviews(r),
    if (n > 0) PlanLine.newItems(n, i.newToday.topicTitle),
  ];
  final secondary = r > q ? StartQuick(q) : null;
  if (i.today.answers > 0) {
    return TodayPlan(
      hero: ContinueHero(
        done: i.today.firstAttempts,
        left: r + n,
        minutes: minutes,
      ),
      lines: lines,
      primary: const StartGeneral(),
      secondary: secondary,
      welcomeBack: false,
      late: late,
      reason: 'continuing: ${i.today.firstAttempts} done, ${r + n} left',
    );
  }
  final note = switch ((r > 0, n > 0)) {
    (true, true) => PlanNote.none,
    (true, false) =>
      i.anyNewLeft ? PlanNote.capReached : PlanNote.courseIntroduced,
    _ => PlanNote.newOnly,
  };
  return TodayPlan(
    hero: PlanHero(
      reviews: r,
      newItems: i.newToday,
      minutes: minutes,
      note: note,
      cap: i.newItemsPerDay,
    ),
    lines: lines,
    primary: const StartGeneral(),
    secondary: secondary,
    welcomeBack: gap >= 3,
    late: late,
    reason: 'plan: $r reviews, $n new, gap $gap days',
  );
}
