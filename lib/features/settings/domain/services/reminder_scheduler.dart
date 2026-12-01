/// One reminder at a fixed instant, with its text.
typedef ScheduledReminder = ({DateTime atUtc, String body});

/// The optional daily reminder (§3.6, TODAY_DECISION.md → Beyond the
/// screen): local one-shot notifications with honest content, off by
/// default.
abstract interface class ReminderScheduler {
  /// Asks for the notification permission where Android requires it;
  /// false when refused.
  Future<bool> requestPermission();

  /// Replaces every scheduled reminder with [reminders] (empty: none).
  Future<void> schedule(List<ScheduledReminder> reminders);

  Future<void> cancel();

  /// Calls [handler] when the learner taps a reminder, also when the tap
  /// started the app, so the tap can open a session directly (Hooked,
  /// ch. 3: the fewer steps from trigger to action, the better).
  Future<void> onOpened(void Function() handler);
}

/// Does nothing (tests, and platforms without notifications).
final class NoReminders implements ReminderScheduler {
  const NoReminders();

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> schedule(List<ScheduledReminder> reminders) async {}

  @override
  Future<void> cancel() async {}

  @override
  Future<void> onOpened(void Function() handler) async {}
}
