import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

String _plain(String s) => s.replaceAll(' ', ' ');

/// A `Text` whose string equals [text], ignoring no-break spaces. The UI
/// joins numbers to their labels and headline tails with U+00A0
/// (`nb`, `balanceTail`), which `find.text` would not match.
Finder findText(String text) => find.byWidgetPredicate(
  (w) => w is Text && w.data != null && _plain(w.data!) == text,
  description: 'Text "$text" (nbsp-insensitive)',
);

/// Like [findText] but matches a substring.
Finder findTextContaining(String part) => find.byWidgetPredicate(
  (w) => w is Text && w.data != null && _plain(w.data!).contains(part),
  description: 'Text containing "$part" (nbsp-insensitive)',
);
