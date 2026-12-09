import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Visible English text uses curly quotes, one real ellipsis and one space
/// after a full stop (docs/research/TYPOGRAPHY.md).
void main() {
  final literal = RegExp(r'''(['"])((?:\\.|(?!\1).)*)\1''');

  test('Given the UI strings, then none has a straight quote, three dots, '
      'a double hyphen or a double space', () {
    final bad = <String>[];
    final lines = File('lib/core/l10n/strings.dart').readAsLinesSync();
    for (var i = 0; i < lines.length; i++) {
      if (lines[i].trimLeft().startsWith('//')) continue;
      for (final m in literal.allMatches(lines[i])) {
        // Code inside ${...} is not text.
        final text = m.group(2)!.replaceAll(RegExp(r'\$\{[^}]*\}'), '');
        final quote = m.group(1)!;
        final other = quote == "'" ? '"' : "'";
        if (text.contains(r"\'") ||
            text.contains(r'\"') ||
            text.contains(other) ||
            text.contains('...') ||
            text.contains('--') ||
            text.contains('  ')) {
          bad.add('${i + 1}: ${lines[i].trim()}');
        }
      }
    }
    expect(bad, isEmpty, reason: bad.join('\n'));
  });
}
