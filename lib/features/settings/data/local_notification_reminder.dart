import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:stufe/features/settings/domain/services/reminder_scheduler.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// The reminders through `flutter_local_notifications`: one-shot,
/// inexact (no exact-alarm permission; a few minutes' drift does not
/// matter for a study nudge), rescheduled whenever the data changes.
final class LocalNotificationReminder implements ReminderScheduler {
  LocalNotificationReminder([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  static const _channel = MethodChannel('dev.yyn192.stufe/intents');
  static const _id = 1;

  // The body says what is due (RefreshReminders); never a streak or a
  // guilt trip.
  static const _title = 'Stufe';

  tz.Location? _location;
  void Function()? _opened;
  Future<void>? _initialized;

  /// The plugin alone, without the time-zone database, so listening for
  /// taps at startup stays cheap.
  Future<void> _initPlugin() => _initialized ??= _plugin
      .initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
        onDidReceiveNotificationResponse: (_) => _opened?.call(),
      )
      .then(
        (_) {},
        // A failed start must not be cached: the next call tries again.
        onError: (Object e, StackTrace s) {
          _initialized = null;
          Error.throwWithStackTrace(e, s);
        },
      );

  Future<tz.Location> _init() async {
    final cached = _location;
    if (cached != null) {
      return cached;
    }
    tz_data.initializeTimeZones();
    await _initPlugin();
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

  /// The old daily repeating reminder (before 2026-10) and the one-shot
  /// reminders, one id per planned day.
  static const _ids = [_id, 100, 101, 102, 103, 104, 105, 106];

  @override
  Future<void> schedule(List<ScheduledReminder> reminders) async {
    final location = await _init();
    for (final id in _ids) {
      await _plugin.cancel(id: id);
    }
    for (final (i, r) in reminders.take(_ids.length - 1).indexed) {
      await _plugin.zonedSchedule(
        id: _ids[i + 1],
        title: _title,
        body: r.body,
        scheduledDate: tz.TZDateTime.from(r.atUtc, location),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'daily_reminder',
            'Daily reminder',
            channelDescription: 'One optional reminder a day to practise.',
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  @override
  Future<void> onOpened(void Function() handler) async {
    _opened = handler;
    try {
      await _initPlugin();
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        handler();
      }
    } on Exception {
      // Notifications unavailable: the app works without them, and the
      // next schedule() starts the plugin again.
    }
  }

  @override
  Future<void> cancel() async {
    await _init();
    for (final id in _ids) {
      await _plugin.cancel(id: id);
    }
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
