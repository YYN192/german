/// The daily reminder's content (TODAY_DECISION.md → Beyond the screen):
/// up to seven one-shot notes with the real projected load, computed when
/// the app starts and after every session. After seven days without the
/// app there are none left: the reminders stop instead of nagging.
library;

import 'dart:math' as math;

import 'package:equatable/equatable.dart';

import 'package:stufe/features/today/domain/services/today_planner.dart';

/// One scheduled reminder.
final class ReminderNote extends Equatable {
  const ReminderNote({
    required this.atUtc,
    required this.kind,
    required this.reviews,
    required this.minutes,
  });

  final DateTime atUtc;
  final ReminderKind kind;

  /// Reviews due by then (0 for [ReminderKind.newOnly]).
  final int reviews;
  final int minutes;

  @override
  List<Object?> get props => [atUtc, kind, reviews, minutes];
}

enum ReminderKind {
  /// "{n} reviews ready. About {m} minutes."
  reviews,

  /// More than twice the daily budget: "Today's part takes about {m}".
  backlog,

  /// Nothing to review, new material waiting.
  newOnly,
}

/// How many days ahead reminders are planned.
const reminderHorizonDays = 7;

/// Plans the next reminders at local [minutesOfDay] for the next
/// [reminderHorizonDays] days. A day gets no reminder when nothing would
/// be due and nothing new is left, or (today) when the learner has
/// already studied or the time has passed. Counts assume no practice in
/// between; every session reschedules them.
List<ReminderNote> planReminders({
  required DateTime nowUtc,
  required int minutesOfDay,
  required bool studiedToday,
  required Iterable<DateTime> dueDatesUtc,
  required int newItemsPerDay,
  required int introducedToday,
  required bool anyNewLeft,
  required int maxReviewsPerSession,
  required int budget,
  required Pace pace,
}) {
  final now = nowUtc.toLocal();
  final due = [for (final d in dueDatesUtc) d.toUtc()]..sort();
  final notes = <ReminderNote>[];
  for (var k = 0; k < reminderHorizonDays; k++) {
    final at = DateTime(
      now.year,
      now.month,
      now.day + k,
      minutesOfDay ~/ 60,
      minutesOfDay % 60,
    ).toUtc();
    if (!at.isAfter(nowUtc) || (k == 0 && studiedToday)) {
      continue;
    }
    final n = _countAtOrBefore(due, at);
    final fresh = !anyNewLeft
        ? 0
        : k == 0
        ? math.max(0, newItemsPerDay - introducedToday)
        : newItemsPerDay;
    if (n == 0 && fresh == 0) {
      continue;
    }
    final backlog = n > 2 * budget;
    final reviews = backlog ? budget : math.min(n, maxReviewsPerSession);
    notes.add(
      ReminderNote(
        atUtc: at,
        kind: n == 0
            ? ReminderKind.newOnly
            : backlog
            ? ReminderKind.backlog
            : ReminderKind.reviews,
        reviews: n,
        minutes: pace.minutes(reviews, backlog ? 0 : fresh),
      ),
    );
  }
  return notes;
}

/// Due dates (sorted) at or before [at].
int _countAtOrBefore(List<DateTime> sorted, DateTime at) {
  var lo = 0;
  var hi = sorted.length;
  while (lo < hi) {
    final mid = (lo + hi) >> 1;
    if (sorted[mid].isAfter(at)) {
      hi = mid;
    } else {
      lo = mid + 1;
    }
  }
  return lo;
}
