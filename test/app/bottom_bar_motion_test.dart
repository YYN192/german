// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/app.dart';
import 'package:stufe/features/today/presentation/pages/today_page.dart';

import '../helpers/fakes.dart';
import '../helpers/pump.dart';

/// The bottom bar swaps outlined for filled icons with a short pop and ticks
/// once per tab change (#77).
void main() {
  late List<String> haptics;

  Future<void> openApp(WidgetTester tester) async {
    haptics = [];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.runAsync(setUpApp);
    await tester.pumpWidget(const StufeApp());
    await pumpUntil(tester, find.byKey(TodayPage.primaryKey));
  }

  Finder inBar(IconData icon) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.byIcon(icon),
  );

  Duration? indicatorDuration(WidgetTester tester) => tester
      .widget<NavigationBar>(find.byType(NavigationBar))
      .animationDuration;

  testWidgets('Given Today is open, when Learn is tapped, then Today goes '
      'back to outlined, Learn turns filled and the bar ticks once', (
    tester,
  ) async {
    await openApp(tester);
    expect(inBar(Icons.wb_sunny), findsOneWidget);
    expect(inBar(Icons.stairs_outlined), findsOneWidget);

    await tester.tap(inBar(Icons.stairs_outlined));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(inBar(Icons.stairs), findsOneWidget);
    expect(inBar(Icons.stairs_outlined), findsNothing);
    expect(inBar(Icons.wb_sunny_outlined), findsOneWidget);
    expect(inBar(Icons.wb_sunny), findsNothing);
    expect(haptics, ['HapticFeedbackType.selectionClick']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Given Learn is open, when Learn is tapped again, then there '
      'is no second tick', (tester) async {
    await openApp(tester);
    await tester.tap(inBar(Icons.stairs_outlined));
    await tester.pump(const Duration(milliseconds: 400));
    haptics.clear();

    await tester.tap(find.byType(NavigationDestination).at(1));
    await tester.pump(const Duration(milliseconds: 400));

    expect(haptics, isEmpty);
  });

  testWidgets('Given animations are on, when a tab is tapped, then both icons '
      'exist mid-swap', (tester) async {
    await openApp(tester);
    await tester.tap(inBar(Icons.stairs_outlined));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    expect(inBar(Icons.stairs_outlined), findsOneWidget);
    expect(inBar(Icons.stairs), findsOneWidget);
    expect(indicatorDuration(tester), const Duration(milliseconds: 250));
  });

  testWidgets('Given the system turns animations off, when a tab is tapped, '
      'then the icon swaps at once', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await openApp(tester);

    await tester.tap(inBar(Icons.stairs_outlined));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));

    expect(inBar(Icons.stairs), findsOneWidget);
    expect(inBar(Icons.stairs_outlined), findsNothing);
    expect(indicatorDuration(tester), Duration.zero);
  });
}
