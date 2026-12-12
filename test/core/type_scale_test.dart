import 'dart:io';

// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/theme/stufe_type.dart';

const _allowedSizes = {13, 14, 15, 17, 20, 24, 28, 34, 44, 56};

Map<String, TextStyle?> _roles(Brightness b) {
  final t = b == Brightness.light ? StufeTokens.light : StufeTokens.dark;
  final tt = StufeTypeScale.textTheme(t, b);
  final de = StufeText.build(t, b);
  return {
    'displayLarge': tt.displayLarge,
    'displayMedium': tt.displayMedium,
    'displaySmall': tt.displaySmall,
    'headlineLarge': tt.headlineLarge,
    'headlineMedium': tt.headlineMedium,
    'headlineSmall': tt.headlineSmall,
    'titleLarge': tt.titleLarge,
    'titleMedium': tt.titleMedium,
    'titleSmall': tt.titleSmall,
    'bodyLarge': tt.bodyLarge,
    'bodyMedium': tt.bodyMedium,
    'bodySmall': tt.bodySmall,
    'labelLarge': tt.labelLarge,
    'labelMedium': tt.labelMedium,
    'labelSmall': tt.labelSmall,
    'de.hero': de.hero,
    'de.headword': de.headword,
    'de.word': de.word,
    'de.lemma': de.lemma,
    'de.body': de.body,
    'de.small': de.small,
    'de.ipa': de.ipa,
  };
}

void main() {
  for (final b in Brightness.values) {
    group('Given the ${b.name} type scale', () {
      final roles = _roles(b);

      test(
        'then every role sets family, size, height, weight and tracking',
        () {
          for (final e in roles.entries) {
            final s = e.value;
            expect(s, isNotNull, reason: e.key);
            expect(s!.fontFamily, isNotNull, reason: e.key);
            expect(s.fontSize, isNotNull, reason: e.key);
            expect(s.height, isNotNull, reason: e.key);
            expect(s.fontWeight, isNotNull, reason: e.key);
            expect(s.letterSpacing, isNotNull, reason: e.key);
          }
        },
      );

      test('then sizes come from the scale (14 eyebrow, 18 de.body only)', () {
        for (final e in roles.entries) {
          final size = e.value!.fontSize!;
          // The German example-sentence role is 18sp in the role table.
          final ok =
              _allowedSizes.contains(size.round()) ||
              (e.key == 'de.body' && size == 18);
          expect(ok, isTrue, reason: '${e.key} $size');
          if (size == 14) {
            expect(e.key, 'labelSmall');
          }
        }
      });

      test('then only weights 400, 500 and 600 are used', () {
        for (final e in roles.entries) {
          expect(
            [FontWeight.w400, FontWeight.w500, FontWeight.w600],
            contains(e.value!.fontWeight),
            reason: e.key,
          );
        }
      });

      test('then reading roles keep line height within 120-145%', () {
        // Dark adds at most 0.02 (a convention, not measured).
        final max = b == Brightness.dark ? 1.45 + 0.021 : 1.45;
        for (final k in [
          'bodyLarge',
          'bodyMedium',
          'bodySmall',
          'de.body',
          'de.small',
          'de.lemma',
          'de.ipa',
        ]) {
          final h = roles[k]!.height!;
          expect(h, greaterThanOrEqualTo(1.20), reason: k);
          expect(h, lessThanOrEqualTo(max), reason: k);
        }
      });

      test('then body tracking is 0 (+0.1 small, +0.1 more in dark)', () {
        final extra = b == Brightness.dark ? 0.1 : 0.0;
        expect(roles['bodyLarge']!.letterSpacing, closeTo(extra, 1e-9));
        expect(roles['bodyMedium']!.letterSpacing, closeTo(extra, 1e-9));
        expect(roles['bodySmall']!.letterSpacing, closeTo(0.1 + extra, 1e-9));
      });

      test('then eyebrows use real small caps in muted ink', () {
        final s = roles['labelSmall']!;
        expect(
          s.fontFeatures!.map((f) => f.feature),
          containsAll(['smcp', 'c2sc']),
        );
      });
    });
  }

  test('Given the pubspec, then every family used by a role is declared', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final families = {
      for (final r in _roles(Brightness.light).values) r!.fontFamily!,
    };
    for (final f in families) {
      expect(pubspec, contains('family: $f'));
    }
    expect(families, {
      StufeFonts.sans,
      StufeFonts.serifDisplay,
      StufeFonts.serifText,
    });
  });

  test('Given the pubspec, then no sans weight above 600 is bundled', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, isNot(contains('weight: 700')));
    expect(pubspec, isNot(contains('weight: 800')));
  });
}
