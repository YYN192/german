import 'dart:io';

import 'package:flutter/services.dart';

/// Loads the bundled fonts so a layout test measures the shipped glyphs
/// instead of the test font's 1 em squares (`.claude/rules/tests.md`).
Future<void> loadStufeFonts() async {
  const families = {
    'StufeSans': ['StufeSans-Regular', 'StufeSans-SemiBold'],
    'StufeSerifText': ['StufeSerifText-Regular', 'StufeSerifText-SemiBold'],
    'StufeSerifDisplay': [
      'StufeSerifDisplay-Medium',
      'StufeSerifDisplay-SemiBold',
    ],
  };
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final f in entry.value) {
      final bytes = File('assets/fonts/$f.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
}
