// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';
import '../helpers/smoke_scenario.dart';

void main() {
  testWidgets('Given a fresh install, when 5 items are answered, then the '
      'summary shows 5, Progress shows the reviews and a backup exports '
      '(§11 smoke test, headless)', (tester) async {
    tester.view.physicalSize =
        const Size(390, 844) * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    final app = (await tester.runAsync(setUpApp))!;
    await runSmokeScenario(tester, app);
  });
}
