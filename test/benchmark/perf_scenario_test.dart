@Tags(['benchmark'])
library;

// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';
import '../helpers/one_year_seed.dart';
import '../helpers/perf_scenario.dart';

/// Proves the device frame benchmark's path works (headless, no timings):
/// integration_test/perf_session_test.dart runs the same scenario.
void main() {
  testWidgets('Given one year of data, the frame benchmark path runs '
      'end to end', (tester) async {
    tester.view.physicalSize =
        const Size(390, 844) * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    final app = (await tester.runAsync(() => setUpApp(now: oneYearNow)))!;
    addTearDown(() => tester.runAsync(app.db.close));
    await tester.runAsync(() => seedOneYear(app.db));
    await runPerfScenario(tester, trace: (body) => body());
  });
}
