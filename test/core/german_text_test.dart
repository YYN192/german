// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/theme/app_theme.dart';
import 'package:stufe/core/theme/stufe_type.dart';
import 'package:stufe/core/widgets/markup_text.dart';

Future<TextStyle> _styleOf(
  WidgetTester tester,
  TextStyle? style, {
  GermanRole? role,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Material(
        child: GermanText('Abend', style: style, role: role),
      ),
    ),
  );
  return tester.widget<Text>(find.text('Abend')).style!;
}

void main() {
  for (final c in [
    (15.0, StufeFonts.serifText),
    (20.0, StufeFonts.serifText),
    (28.0, StufeFonts.serifDisplay),
    (56.0, StufeFonts.serifDisplay),
  ]) {
    testWidgets('Given a ${c.$1}sp style, then GermanText uses ${c.$2}', (
      tester,
    ) async {
      final s = await _styleOf(tester, TextStyle(fontSize: c.$1));
      expect(s.fontFamily, c.$2);
      expect(s.fontSize, c.$1);
    });
  }

  testWidgets('Given a colour, then it passes through', (tester) async {
    final s = await _styleOf(
      tester,
      const TextStyle(fontSize: 20, color: Color(0xFF123456)),
    );
    expect(s.color, const Color(0xFF123456));
  });

  testWidgets('Given text weights, then the text cut maps to 400 or 600', (
    tester,
  ) async {
    final bold = await _styleOf(
      tester,
      const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
    );
    final light = await _styleOf(
      tester,
      const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
    );
    expect(bold.fontWeight, FontWeight.w600);
    expect(light.fontWeight, FontWeight.w400);
  });

  testWidgets('Given display weights, then they map to 500 or 600', (
    tester,
  ) async {
    final med = await _styleOf(
      tester,
      const TextStyle(fontSize: 44, fontWeight: FontWeight.w400),
    );
    final bold = await _styleOf(
      tester,
      const TextStyle(fontSize: 44, fontWeight: FontWeight.w700),
    );
    expect(med.fontWeight, FontWeight.w500);
    expect(bold.fontWeight, FontWeight.w600);
  });

  testWidgets('Given a role, then its serif style applies', (tester) async {
    final s = await _styleOf(tester, null, role: GermanRole.lemma);
    expect(s.fontFamily, StufeFonts.serifText);
    expect(s.fontSize, 20);
  });

  testWidgets('Given the hero role at 2.0 text scale, then it stops at 1.3', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Material(child: GermanText('Abend', role: GermanRole.hero)),
        ),
      ),
    );
    final t = tester.widget<Text>(find.text('Abend'));
    expect(t.textScaler!.scale(10), closeTo(13, 1e-9));
  });
}
