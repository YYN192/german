import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The German rule (docs/research/TYPOGRAPHY.md): every German string is set
/// in the serif through `GermanText`. A plain `Text(` whose first argument
/// is German content (`item.display`, `.de`, `example.de`, a lemma ...)
/// would render it in the sans.
void main() {
  test('Given lib/, then no plain Text( shows a German field first', () {
    final plainText = RegExp(
      r'(?<![A-Za-z_.])Text\(\s*'
      r'(?:[\w.?!]*\.(?:de|display|lemma|german|infinitive|plural|spokenName)|item\.display)'
      r'\s*[,)]',
    );
    final hits = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final src = f.readAsStringSync();
      for (final m in plainText.allMatches(src)) {
        final line = '\n'.allMatches(src.substring(0, m.start)).length + 1;
        hits.add('${f.path}:$line: ${m.group(0)!.replaceAll('\n', ' ')}');
      }
    }
    expect(hits, isEmpty);
  });
}
