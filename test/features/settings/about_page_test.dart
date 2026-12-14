// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/theme/app_theme.dart';
import 'package:stufe/features/settings/presentation/pages/settings_pages.dart';

void main() {
  testWidgets('Given the About page, then it shows the subtitle', (t) async {
    await t.pumpWidget(
      MaterialApp(theme: AppTheme.light(), home: const AboutPage()),
    );

    expect(find.text(S.subtitle), findsOneWidget);
  });
}
