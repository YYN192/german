/// The page count and this week (TODAY_DECISION.md → Consistency and
/// motivation, Variant W). Nothing here can go down after a missed day.
library;

import 'package:equatable/equatable.dart';

enum WeekDayMark {
  /// Studied (filled disc with a check).
  studied,

  /// Today, not studied yet (outlined ring).
  today,

  /// A past day without practice: blank paper, never a "miss".
  rest,

  /// Later this week.
  future,
}

final class StudyWeek extends Equatable {
  const StudyWeek({
    required this.days,
    required this.marks,
    required this.studied,
    required this.target,
  });

  /// Monday to Sunday of the current local week (local midnights).
  final List<DateTime> days;
  final List<WeekDayMark> marks;

  /// Days studied this week.
  final int studied;

  /// Days a week the learner chose (Settings → Days a week).
  final int target;

  bool get goalReached => studied >= target;

  @override
  List<Object?> get props => [days, marks, studied, target];
}

DateTime _addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// Monday to Sunday around [today] (a local midnight). The week restarts
/// every Monday, so a gap never follows the learner into a new week.
StudyWeek studyWeek({
  required DateTime today,
  required Iterable<DateTime> studiedDays,
  required int target,
}) {
  final monday = _addDays(today, -(today.weekday - DateTime.monday));
  final studied = studiedDays.toSet();
  final days = [for (var i = 0; i < 7; i++) _addDays(monday, i)];
  final marks = [
    for (final d in days)
      if (studied.contains(d))
        WeekDayMark.studied
      else if (d == today)
        WeekDayMark.today
      else if (d.isBefore(today))
        WeekDayMark.rest
      else
        WeekDayMark.future,
  ];
  return StudyWeek(
    days: days,
    marks: marks,
    studied: marks.where((m) => m == WeekDayMark.studied).length,
    target: target,
  );
}

/// "Page N": the days studied before today, plus today's page. It never
/// decreases: a missed day adds nothing and takes nothing away.
int pageNumber({
  required DateTime today,
  required Iterable<DateTime> studiedDays,
}) => studiedDays.where((d) => d.isBefore(today)).toSet().length + 1;
