import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/features/today/domain/services/reminder_plan.dart';
import 'package:stufe/features/today/domain/services/today_planner.dart';

/// Tuesday 6 October 2026, 12:00 local; reminders at 19:00.
final _now = DateTime(2026, 10, 6, 12).toUtc();
const _pace = Pace(12, 0.15);

List<ReminderNote> _plan({
  DateTime? now,
  bool studiedToday = false,
  List<DateTime> due = const [],
  bool anyNewLeft = true,
  int introducedToday = 0,
  int budget = 40,
}) => planReminders(
  nowUtc: now ?? _now,
  minutesOfDay: 19 * 60,
  studiedToday: studiedToday,
  dueDatesUtc: due,
  newItemsPerDay: 10,
  introducedToday: introducedToday,
  anyNewLeft: anyNewLeft,
  maxReviewsPerSession: 150,
  budget: budget,
  pace: _pace,
);

DateTime _local(int day, int hour) => DateTime(2026, 10, day, hour).toUtc();

void main() {
  test('Given new material left, then seven reminders at 19:00, today '
      'first, and none after a week', () {
    final notes = _plan();
    expect(notes, hasLength(7));
    expect(notes.first.atUtc, _local(6, 19));
    expect(notes.last.atUtc, _local(12, 19));
    expect(notes.every((n) => n.kind == ReminderKind.newOnly), isTrue);
  });

  test('Given today already studied, then no reminder today', () {
    final notes = _plan(studiedToday: true);
    expect(notes.first.atUtc, _local(7, 19));
  });

  test("Given today's reminder time passed, then the first is tomorrow", () {
    final notes = _plan(now: _local(6, 20));
    expect(notes.first.atUtc, _local(7, 19));
  });

  test('Given nothing new and nothing due, then no reminders at all', () {
    expect(_plan(anyNewLeft: false), isEmpty);
  });

  test('Given cards falling due, then each day counts what is due by its '
      'reminder, assuming no practice in between', () {
    final notes = _plan(
      anyNewLeft: false,
      due: [_local(6, 9), _local(6, 20), _local(7, 18), _local(9, 9)],
    );
    expect([for (final n in notes) n.reviews], [1, 3, 3, 4, 4, 4, 4]);
    expect(notes.first.kind, ReminderKind.reviews);
    // One review: 1.15 screens × 12 s → about 1 minute.
    expect(notes.first.minutes, 1);
  });

  test('Given more than twice the budget due, then the backlog wording '
      "with today's part only", () {
    final notes = _plan(
      due: [for (var i = 0; i < 100; i++) _local(5, 9)],
      budget: 40,
    );
    expect(notes.first.kind, ReminderKind.backlog);
    expect(notes.first.reviews, 100);
    // 40 reviews × 1.15 × 12 s = 552 s → 9 minutes; new material waits.
    expect(notes.first.minutes, 9);
  });

  test('Given the October DST change, then the reminder stays at 19:00 '
      'local time', () {
    final notes = _plan(now: DateTime(2026, 10, 24, 12).toUtc());
    final local = [for (final n in notes) n.atUtc.toLocal().hour];
    expect(local, everyElement(19));
  });
}
