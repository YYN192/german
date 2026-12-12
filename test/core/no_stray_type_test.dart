import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Type lives in lib/core/theme (docs/research/TYPOGRAPHY.md, RUI-23).
/// Each allow-list entry says why it may set a size or a family itself.
const _allow = <String, String>{
  // Maps a German style to the serif family by size (the German rule).
  'lib/core/widgets/markup_text.dart': 'fontFamily',
  // The badge scales its own label with the text scaler (slotWidth).
  'lib/core/widgets/gender_badge.dart': 'fontSize',
  // The developer "Glyph test" page is a font specimen.
  'lib/features/settings/presentation/pages/settings_pages.dart':
      'fontSize+fontFamily',
};

List<File> _dartFiles() =>
    Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where((f) => !f.path.startsWith('lib/core/theme/'))
        .toList();

List<String> _hits(Pattern p, {Set<String> skip = const {}}) {
  final out = <String>[];
  for (final f in _dartFiles()) {
    if (skip.contains(f.path)) continue;
    final lines = f.readAsLinesSync();
    for (var i = 0; i < lines.length; i++) {
      final l = lines[i].trim();
      if (l.startsWith('//')) continue;
      if (l.contains(p)) out.add('${f.path}:${i + 1}: $l');
    }
  }
  return out;
}

void main() {
  test('Given lib/, then fontSize is set only where allow-listed', () {
    final skip = {
      for (final e in _allow.entries)
        if (e.value.contains('fontSize')) e.key,
    };
    expect(_hits('fontSize:', skip: skip), isEmpty);
  });

  test('Given lib/, then fontFamily is set only where allow-listed', () {
    final skip = {
      for (final e in _allow.entries)
        if (e.value.contains('fontFamily')) e.key,
    };
    expect(_hits('fontFamily:', skip: skip), isEmpty);
  });

  test('Given lib/, then no weight above 600 is used', () {
    expect(_hits(RegExp(r'FontWeight\.(w[789]00|bold)')), isEmpty);
  });

  test('Given lib/, then no visible text is upper-cased in code', () {
    // Domain and grading code compares letters; widgets must not shout.
    final hits = _hits('toUpperCase()')
        .where(
          (h) =>
              h.contains('/presentation/') || h.contains('lib/core/widgets/'),
        )
        // The capitalisation exercise shows a German word capitalised: that
        // is the lesson, not display styling.
        .where((h) => !h.contains('sentence_exercises.dart'))
        .toList();
    expect(hits, isEmpty);
  });

  test('Given lib/, then no text is justified', () {
    expect(_hits('TextAlign.justify'), isEmpty);
  });
}
