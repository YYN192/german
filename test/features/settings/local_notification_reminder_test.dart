import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stufe/features/settings/data/local_notification_reminder.dart';

class _Plugin extends Mock implements FlutterLocalNotificationsPlugin {}

void main() {
  setUpAll(
    () => registerFallbackValue(
      const InitializationSettings(
        android: AndroidInitializationSettings('icon'),
      ),
    ),
  );

  test('Given the plugin fails to start once, when the app listens for '
      'taps again, then it starts the plugin again instead of keeping the '
      'failure', () async {
    final plugin = _Plugin();
    var calls = 0;
    when(
      () => plugin.initialize(
        settings: any(named: 'settings'),
        onDidReceiveNotificationResponse: any(
          named: 'onDidReceiveNotificationResponse',
        ),
      ),
    ).thenAnswer((_) async {
      calls++;
      if (calls == 1) {
        throw StateError('not ready');
      }
      return true;
    });
    when(plugin.getNotificationAppLaunchDetails).thenAnswer((_) async => null);
    final reminder = LocalNotificationReminder(plugin);

    await expectLater(reminder.onOpened(() {}), throwsStateError);
    await reminder.onOpened(() {});

    expect(calls, 2);
  });
}
