import 'package:stufe/features/settings/domain/entities/settings.dart';

/// The optional daily reminder (§3.6): one local notification, neutral
/// wording, off by default.
abstract interface class ReminderScheduler {
  /// Asks for the notification permission where Android requires it;
  /// false when refused.
  Future<bool> requestPermission();

  /// (Re)schedules the reminder every day at [minutesOfDay] local time.
  Future<void> scheduleDaily({required int minutesOfDay});

  Future<void> cancel();
}

/// Does nothing (tests, and platforms without notifications).
final class NoReminders implements ReminderScheduler {
  const NoReminders();

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> scheduleDaily({required int minutesOfDay}) async {}

  @override
  Future<void> cancel() async {}
}

/// Makes the scheduled reminder match [settings]. Safe to call repeatedly
/// (startup, after a settings change, after a backup import).
Future<void> applyReminder(ReminderScheduler r, Settings settings) =>
    settings.reminderEnabled
    ? r.scheduleDaily(minutesOfDay: settings.reminderMinutes)
    : r.cancel();
