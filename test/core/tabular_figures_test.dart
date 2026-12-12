import 'dart:io';

// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Counters (XP, streak, sliders, axes) are set in Stufe Sans, whose default
/// figures are tabular: "1111" and "0000" must be equally wide, so a changing
/// number does not make its neighbours jitter.
void main() {
  testWidgets('Given Stufe Sans, then every digit has the same advance', (
    tester,
  ) async {
    await tester.runAsync(() async {
      for (final (name, file) in [
        ('Sans400', 'StufeSans-Regular'),
        ('Sans600', 'StufeSans-SemiBold'),
      ]) {
        final bytes = await File('assets/fonts/$file.ttf').readAsBytes();
        final loader = FontLoader(name)
          ..addFont(Future.value(ByteData.sublistView(bytes)));
        await loader.load();
      }
    });
    for (final family in ['Sans400', 'Sans600']) {
      double width(String s) {
        final p = TextPainter(
          text: TextSpan(
            text: s,
            style: TextStyle(fontFamily: family, fontSize: 40),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        return p.width;
      }

      final widths = {for (var d = 0; d < 10; d++) width('$d$d$d$d')};
      expect(widths.length, 1, reason: '$family digits differ: $widths');
    }
  });
}
