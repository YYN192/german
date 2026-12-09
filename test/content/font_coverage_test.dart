import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

/// The bundled fonts are subset (docs/DECISIONS.md, "Fonts"): this checks
/// that nothing the app shows went missing.

/// Used by the UI but absent from Stufe Sans: Android draws them with a
/// system font. (Measured 2026-12-09: arrows, ≥, ▶ and ✓ are present.)
const _systemFallback = '⇄＋🎤🐢';

/// The typographic marks the UI uses (docs/research/TYPOGRAPHY.md).
const _marks = '„“‚‘’–—·…';

/// What a learner may type into their own cards: ASCII, accented Latin,
/// German, and Cyrillic (Yavor's own language).
final _typedByLearner = {
  for (var c = 0x20; c <= 0x7E; c++) c,
  for (var c = 0xC0; c <= 0x17F; c++)
    if (c != 0xD7 && c != 0xF7) c,
  for (var c = 0x410; c <= 0x44F; c++) c,
  0x1E9E, // ẞ
};

/// Every character in the course content and the Dart source.
Set<int> _usedCodePoints() {
  final files =
      [
        ...Directory('assets/content').listSync(recursive: true),
        ...Directory('lib').listSync(recursive: true),
      ].whereType<File>().where(
        (f) =>
            f.path.endsWith('.json') ||
            (f.path.endsWith('.dart') && !f.path.endsWith('.g.dart')),
      );
  return {
    for (final f in files)
      for (final c in f.readAsStringSync().runes)
        if (c >= 0x20) c,
  }..removeAll(_systemFallback.runes);
}

/// The code points a TrueType font maps, from its `cmap` table
/// (formats 4 and 12, which every font here uses).
Set<int> _cmap(Uint8List bytes) {
  final d = ByteData.sublistView(bytes);
  final numTables = d.getUint16(4);
  var cmap = -1;
  for (var i = 0; i < numTables; i++) {
    final rec = 12 + 16 * i;
    if (String.fromCharCodes(bytes.sublist(rec, rec + 4)) == 'cmap') {
      cmap = d.getUint32(rec + 8);
    }
  }
  expect(cmap, isNot(-1), reason: 'no cmap table');
  final points = <int>{};
  for (var i = 0; i < d.getUint16(cmap + 2); i++) {
    final sub = cmap + d.getUint32(cmap + 4 + 8 * i + 4);
    switch (d.getUint16(sub)) {
      case 4:
        final segX2 = d.getUint16(sub + 6);
        final ends = sub + 14;
        final starts = ends + segX2 + 2;
        final deltas = starts + segX2;
        final ranges = deltas + segX2;
        for (var s = 0; s < segX2 ~/ 2; s++) {
          final start = d.getUint16(starts + 2 * s);
          final end = d.getUint16(ends + 2 * s);
          final delta = d.getUint16(deltas + 2 * s);
          final rangeAt = ranges + 2 * s;
          final rangeOffset = d.getUint16(rangeAt);
          for (var c = start; c <= end && c != 0xFFFF; c++) {
            final glyph = rangeOffset == 0
                ? (c + delta) & 0xFFFF
                : d.getUint16(rangeAt + rangeOffset + 2 * (c - start));
            if (glyph != 0) {
              points.add(c);
            }
          }
        }
      case 12:
        for (var g = 0; g < d.getUint32(sub + 12); g++) {
          final at = sub + 16 + 12 * g;
          for (var c = d.getUint32(at); c <= d.getUint32(at + 4); c++) {
            points.add(c);
          }
        }
    }
  }
  return points;
}

String _describe(Iterable<int> points) => [
  for (final p in points)
    'U+${p.toRadixString(16).toUpperCase().padLeft(4, '0')} '
        '${String.fromCharCode(p)}',
].join(', ');

/// The OpenType feature tags in a font's GSUB table.
Set<String> _gsubFeatures(Uint8List bytes) {
  final d = ByteData.sublistView(bytes);
  final numTables = d.getUint16(4);
  for (var i = 0; i < numTables; i++) {
    final rec = 12 + 16 * i;
    if (String.fromCharCodes(bytes.sublist(rec, rec + 4)) == 'GSUB') {
      final gsub = d.getUint32(rec + 8);
      final list = gsub + d.getUint16(gsub + 6);
      return {
        for (var f = 0; f < d.getUint16(list); f++)
          String.fromCharCodes(
            bytes.sublist(list + 2 + 6 * f, list + 6 + 6 * f),
          ),
      };
    }
  }
  return {};
}

const _sans = ['Regular', 'SemiBold', 'Italic'];
const _serif = [
  'Text-Regular',
  'Text-Italic',
  'Text-SemiBold',
  'Display-Medium',
  'Display-SemiBold',
];

void main() {
  final used = _usedCodePoints();

  for (final style in _sans) {
    test('Given the subset StufeSans-$style, then it has every character '
        'the content and UI use, the typographic marks, and what a learner '
        'may type', () {
      final cmap = _cmap(
        File('assets/fonts/StufeSans-$style.ttf').readAsBytesSync(),
      );
      final missing = {
        ...used,
        ..._typedByLearner,
        ..._marks.runes,
      }.difference(cmap);
      expect(missing, isEmpty, reason: 'missing: ${_describe(missing)}');
    });
  }

  // The serif sets German only (IPA, arrows and Cyrillic come from the sans).
  final germanNeeds = {
    for (var c = 0x20; c <= 0x7E; c++) c,
    ...'ÄÖÜäöüß'.runes,
    0x1E9E,
    ..._marks.runes,
  };
  for (final style in _serif) {
    test('Given SourceSerif4$style, then it has the German letters and the '
        'typographic marks', () {
      final cmap = _cmap(
        File('assets/fonts/SourceSerif4$style.ttf').readAsBytesSync(),
      );
      final missing = germanNeeds.difference(cmap);
      expect(missing, isEmpty, reason: 'missing: ${_describe(missing)}');
    });
  }

  test('Given the upright serif and sans files, then they carry the '
      'features the type system uses (small caps, figures, case)', () {
    // Stufe Sans has no tnum tag: its default figures are already tabular
    // lining figures. The serif has tnum for aligned numbers.
    for (final f in [
      for (final s in _sans.where((s) => s != 'Italic')) 'StufeSans-$s',
      for (final s in _serif.where((s) => !s.contains('Italic')))
        'SourceSerif4$s',
    ]) {
      final tags = _gsubFeatures(File('assets/fonts/$f.ttf').readAsBytesSync());
      expect(tags, containsAll(['smcp', 'c2sc', 'case']), reason: f);
      if (f.startsWith('SourceSerif4')) {
        expect(tags, contains('tnum'), reason: f);
      }
    }
  });
}
