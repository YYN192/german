import 'package:flutter_test/flutter_test.dart';

/// Pumps until [finder] shows up (real async DB work runs in between).
Future<void> pumpUntil(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 100; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) {
      // Lets widgets that just mounted start their animations
      // (flutter_animate schedules a zero-length timer to do it; only a pump
      // with a duration advances fake time far enough to run it).
      await tester.pump(Duration.zero);
      return;
    }
  }
  fail('Timed out waiting for $finder');
}

/// Pumps until [condition] holds.
Future<void> pumpUntilTrue(WidgetTester tester, bool Function() condition) =>
    pumpUntil(tester, find.byWidgetPredicate((_) => condition()));
