@Tags(['benchmark'])
library;

// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';
import '../helpers/one_year_seed.dart';
import '../helpers/pump.dart';
import '../helpers/screen_scenario.dart';

/// Proves the device per-screen benchmark's path works (headless, no
/// timings): integration_test/perf_screens_test.dart runs the same scenario.
void main() {
  testWidgets('Given one year of data, the per-screen benchmark path runs '
      'end to end', (tester) async {
    tester.view.physicalSize =
        const Size(390, 844) * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    final app = (await tester.runAsync(() => setUpApp(now: oneYearNow)))!;
    addTearDown(() => tester.runAsync(app.db.close));
    await tester.runAsync(() => seedOneYear(app.db));
    final steps = <String>[];
    await runScreenScenario(
      tester,
      measure: (name, act, ready) async {
        await act();
        await pumpUntilTrue(tester, ready);
        steps.add(name);
      },
    );
    expect(steps, hasLength(16));
  });
}
