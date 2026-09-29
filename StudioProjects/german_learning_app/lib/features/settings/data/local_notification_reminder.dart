import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:stufe/features/settings/domain/services/reminder_scheduler.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// The daily reminder through `flutter_local_notifications`. Inexact
/// scheduling: no exact-alarm permission is needed, and a few minutes'
/// drift does not matter for a study nudge.
final class LocalNotificationReminder implements ReminderScheduler {
  LocalNotificationReminder([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  static const _channel = MethodChannel('dev.yyn192.stufe/intents');
  static const _id = 1;

  // Neutral wording: an invitation, never a streak or a guilt trip.
  static const _title = 'Stufe';
  static const _body = 'Your German practice is ready whenever you are.';

  tz.Location? _location;

  Future<tz.Location> _init() async {
    final cached = _location;
    if (cached != null) {
      return cached;
    }
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    var location = tz.UTC;
    try {
      final id = await _channel.invokeMethod<String>('timeZoneId');
      if (id != null) {
        location = tz.getLocation(id);
      }
    } on Exception {
      // Unknown zone name: UTC keeps the reminder working, possibly an
      // hour off across daylight-saving changes.
    }
    tz.setLocalLocation(location);
    return _location = location;
  }

  @override
  Future<bool> requestPermission() async {
    await _init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? true;
  }

  @override
  Future<void> scheduleDaily({required int minutesOfDay}) async {
    final location = await _init();
    await _plugin.cancel(id: _id);
    await _plugin.zonedSchedule(
      id: _id,
      title: _title,
      body: _body,
      scheduledDate: nextInstance(tz.TZDateTime.now(location), minutesOfDay),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder',
          'Daily reminder',
          channelDescription: 'One optional reminder a day to practise.',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  @override
  Future<void> cancel() async {
    await _init();
    await _plugin.cancel(id: _id);
  }

  /// The next time the clock shows [minutesOfDay] (today or tomorrow).
  static tz.TZDateTime nextInstance(tz.TZDateTime now, int minutesOfDay) {
    var t = tz.TZDateTime(
      now.location,
      now.year,
      now.month,
      now.day,
      minutesOfDay ~/ 60,
      minutesOfDay % 60,
    );
    if (!t.isAfter(now)) {
      t = tz.TZDateTime(
        now.location,
        now.year,
        now.month,
        now.day + 1,
        minutesOfDay ~/ 60,
        minutesOfDay % 60,
      );
    }
    return t;
  }
}
