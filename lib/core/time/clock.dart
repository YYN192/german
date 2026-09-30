/// Source of the current time. Domain code never calls `DateTime.now()`.
abstract interface class Clock {
  DateTime nowUtc();
}

final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime nowUtc() => DateTime.now().toUtc();
}

/// A controllable clock for tests and the "simulate days" debug action.
final class FakeClock implements Clock {
  FakeClock(DateTime start) : _now = start.toUtc();

  DateTime _now;

  @override
  DateTime nowUtc() => _now;

  void set(DateTime value) => _now = value.toUtc();

  void advance(Duration by) => _now = _now.add(by);
}

/// Local calendar day (midnight in local time) for a UTC instant. Used for
/// "new items today" and the study calendar, which follow the learner's day.
DateTime localDay(DateTime utc) {
  final local = utc.toLocal();
  return DateTime(local.year, local.month, local.day);
}
