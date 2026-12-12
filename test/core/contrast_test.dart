import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';

double _ratio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// Text pairs (body size: 4.5:1), as `name: (foreground, background)`.
Map<String, (Color, Color)> _text(StufeTokens t) => {
  'ink on paper': (t.ink, t.paper),
  'ink on paperRaised': (t.ink, t.paperRaised),
  'ink on paperShade': (t.ink, t.paperShade),
  'inkMuted on paper': (t.inkMuted, t.paper),
  'inkMuted on paperRaised': (t.inkMuted, t.paperRaised),
  'inkMuted on paperShade': (t.inkMuted, t.paperShade),
  'accent on paper': (t.accent, t.paper),
  'inkMuted on accentContainer': (t.inkMuted, t.accentContainer),
  'ink on accentContainer': (t.ink, t.accentContainer),
  'der on derContainer': (t.der, t.derContainer),
  'die on dieContainer': (t.die, t.dieContainer),
  'das on dasContainer': (t.das, t.dasContainer),
  'plural on pluralContainer': (t.plural, t.pluralContainer),
  'ending on endingTint': (t.ending, t.endingTint),
  'vowelChange on vowelChangeTint': (t.vowelChange, t.vowelChangeTint),
  'correct on correctContainer': (t.correct, t.correctContainer),
  'almost on almostContainer': (t.almost, t.almostContainer),
  'wrong on wrongContainer': (t.wrong, t.wrongContainer),
  'correct on paper': (t.correct, t.paper),
  'wrong on paper': (t.wrong, t.paper),
  'almost on paper': (t.almost, t.paper),
};

/// Icon and graphic colours (3:1).
Map<String, (Color, Color)> _icons(StufeTokens t) => {
  'accent icon on paper': (t.accent, t.paper),
  // 4.22:1 in light, so no text uses it: the XP and streak chips set their
  // numbers in ink and keep the accent for the icon (docs/research/TYPOGRAPHY.md).
  'accent icon on accentContainer': (t.accent, t.accentContainer),
  'inkMuted icon on paper': (t.inkMuted, t.paper),
  'correct icon on paper': (t.correct, t.paper),
  'almost icon on paper': (t.almost, t.paper),
  'wrong icon on paper': (t.wrong, t.paper),
  'der icon on paper': (t.der, t.paper),
  'die icon on paper': (t.die, t.paper),
  'das icon on paper': (t.das, t.paper),
};

void main() {
  for (final entry in {
    'light': StufeTokens.light,
    'dark': StufeTokens.dark,
  }.entries) {
    final t = entry.value;
    test('Given the ${entry.key} tokens, then body text pairs reach 4.5:1', () {
      for (final p in _text(t).entries) {
        expect(
          _ratio(p.value.$1, p.value.$2),
          greaterThanOrEqualTo(4.5),
          reason: p.key,
        );
      }
    });

    test('Given the ${entry.key} tokens, then icon colours reach 3:1', () {
      for (final p in _icons(t).entries) {
        expect(
          _ratio(p.value.$1, p.value.$2),
          greaterThanOrEqualTo(3),
          reason: p.key,
        );
      }
    });
  }
}
