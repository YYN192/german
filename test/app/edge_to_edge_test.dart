// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/app.dart';
import 'package:stufe/features/today/presentation/pages/today_page.dart';

import '../helpers/fakes.dart';
import '../helpers/pump.dart';

/// Android 15+ draws apps edge to edge: pages pushed over the tabs scroll
/// behind the system navigation bar, so the end of each list must stop
/// above it, or its last row is hidden and partly untappable.
void main() {
  const screen = Size(390, 844);
  const navBar = 48.0; // 3-button navigation

  Future<void> start(WidgetTester tester) async {
    final dpr = tester.view.devicePixelRatio;
    tester.view.physicalSize = screen * dpr;
    tester.view.padding = FakeViewPadding(top: 24 * dpr, bottom: navBar * dpr);
    addTearDown(tester.view.reset);
    await tester.runAsync(setUpApp);
    await tester.pumpWidget(const StufeApp());
    await pumpUntil(tester, find.byKey(TodayPage.primaryKey));
  }

  Future<void> expectAboveNavBar(
    WidgetTester tester,
    Finder last, {
    Finder? scrollable,
  }) async {
    // Lazy lists only know their real end once the last rows are built,
    // so drag until the position stops changing.
    final target = scrollable ?? find.byType(Scrollable).last;
    double? before;
    for (var i = 0; i < 5; i++) {
      await tester.drag(target, const Offset(0, -20000));
      await tester.pumpAndSettle();
      final now = tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: target,
                  matching: find.byType(Scrollable),
                  matchRoot: true,
                )
                .first,
          )
          .position
          .pixels;
      if (now == before) {
        break;
      }
      before = now;
    }
    expect(
      tester.getRect(last).bottom,
      lessThanOrEqualTo(screen.height - navBar),
      reason: 'the last row ends under the navigation bar',
    );
  }

  testWidgets('Given a navigation bar, when Settings is scrolled to the end, '
      'then its last row is fully above the bar', (tester) async {
    await start(tester);
    await tester.tap(find.byTooltip('Settings'));
    await pumpUntil(tester, find.text('New items per day'));
    // The last tile (debug builds add rows after "Licences").
    await expectAboveNavBar(tester, find.byType(ListTile).last);
  });

  testWidgets('Given a navigation bar, when a word page is scrolled to the '
      'end, then its last line is fully above the bar', (tester) async {
    await start(tester);
    await tester.tap(find.text('Library').last);
    await pumpUntil(tester, find.textContaining('entries'));
    await tester.enterText(find.byType(TextField), 'Kind');
    await tester.pump();
    await tester.tap(find.text('Kind').last);
    await pumpUntil(tester, find.text('Your memory hook'));
    await expectAboveNavBar(tester, find.textContaining('Not studied yet'));
  });

  testWidgets('Given a navigation bar, when the alphabet table is scrolled '
      'to the end, then its last letter is fully above the bar', (
    tester,
  ) async {
    await start(tester);
    await tester.tap(find.text('Library').last);
    await pumpUntil(tester, find.textContaining('entries'));
    await tester.tap(find.text('Tables'));
    await pumpUntil(tester, find.text('Alphabet'));
    await expectAboveNavBar(
      tester,
      // The whole tile: its IPA line is the part that ends up hidden.
      find
          .ancestor(
            of: find.text('Eszett'),
            matching: find.byWidgetPredicate(
              (w) => w is Semantics && (w.properties.button ?? false),
            ),
          )
          .first,
      scrollable: find.byType(GridView),
    );
  });
}
