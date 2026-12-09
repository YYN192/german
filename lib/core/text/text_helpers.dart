/// Small typographic helpers (docs/research/TYPOGRAPHY.md).
library;

const _nbsp = ' ';

/// Joins the last two words with a no-break space so a headline never ends
/// on a lone word.
String balanceTail(String text) {
  final i = text.lastIndexOf(' ');
  if (i <= 0) return text;
  return text.replaceRange(i, i + 1, _nbsp);
}

/// No-break space between a number and its label ("10 XP", "Step 1").
String nb(String text) => text.replaceAllMapped(
  RegExp(r'(?<=\d) (?=\S)|(?<=\S) (?=\d)'),
  (_) => _nbsp,
);

/// German quotation marks around a German string: „Abend“.
String germanQuoted(String text) => '„$text“';
