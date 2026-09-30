import 'package:flutter_test/flutter_test.dart';

/// Pumps until [finder] shows up (real async DB work runs in between).
Future<void> pumpUntil(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 100; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) {
      return;
    }
  }
  fail('Timed out waiting for $finder');
}

/// Pumps until [condition] holds.
Future<void> pumpUntilTrue(WidgetTester tester, bool Function() condition) =>
    pumpUntil(tester, find.byWidgetPredicate((_) => condition()));
