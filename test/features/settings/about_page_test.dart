import 'dart:convert';
import 'dart:io';

// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/theme/app_theme.dart';
import 'package:stufe/features/settings/presentation/pages/settings_pages.dart';

/// A tall screen, so the lazy list builds the whole page.
Future<void> pumpAbout(WidgetTester t) async {
  t.view.physicalSize = const Size(800, 2400);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(theme: AppTheme.light(), home: const AboutPage()),
  );
}

void main() {
  testWidgets('Given the About page, then it shows the subtitle', (t) async {
    await pumpAbout(t);

    expect(find.text(S.subtitle), findsOneWidget);
  });

  testWidgets('Given the About page, then it says speech may go online', (
    t,
  ) async {
    await pumpAbout(t);

    expect(find.text(S.privacyPoints), findsOneWidget);
    expect(S.privacyPoints, contains('online service'));
  });

  testWidgets('Given the About page, then it shows the GPL notice', (t) async {
    await pumpAbout(t);

    expect(find.text(S.copyright), findsOneWidget);
    expect(find.text(S.licenceNotice), findsOneWidget);
  });

  testWidgets('Given the About page, then the source address is selectable', (
    t,
  ) async {
    await pumpAbout(t);

    expect(
      find.byWidgetPredicate(
        (w) => w is SelectableText && w.data == S.sourceUrl,
      ),
      findsOneWidget,
    );
  });

  testWidgets('Given the About page, when Licences is tapped, then the '
      'licence page opens', (t) async {
    await pumpAbout(t);

    await t.tap(find.widgetWithText(TextButton, S.licences));
    await t.pump();
    await t.pump(const Duration(seconds: 1));

    expect(find.byType(LicensePage), findsOneWidget);
  });

  // The test binding skips licence registration, so read the file the app's
  // licence page is filled from.
  testWidgets('Given the app bundle, then the GPL text is listed as "stufe"', (
    t,
  ) async {
    final notices = await t.runAsync(() async {
      final data = await rootBundle.load('NOTICES.Z');
      return utf8.decode(gzip.decode(Uint8List.sublistView(data)));
    });

    final own = notices!
        .split('\n${'-' * 80}\n')
        .singleWhere((section) => section.startsWith('stufe\n\n'));
    expect(own, contains('GNU GENERAL PUBLIC LICENSE'));
    expect(own, contains('TERMS AND CONDITIONS'));
  });
}
