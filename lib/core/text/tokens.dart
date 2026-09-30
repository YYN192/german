import 'package:equatable/equatable.dart';

/// A word inside a sentence, with its position.
final class TokenSpan extends Equatable {
  const TokenSpan(this.text, this.start, this.end);

  final String text;
  final int start;
  final int end;

  @override
  List<Object?> get props => [text, start, end];
}

bool _isWordChar(int code) {
  final ch = String.fromCharCode(code);
  if (ch == "'" || ch == '’' || ch == '-') {
    return true;
  }
  // Letters (incl. umlauts and accents) and digits.
  return ch.toLowerCase() != ch.toUpperCase() ||
      (code >= 0x30 && code <= 0x39) ||
      ch == 'ß';
}

/// Splits [sentence] into word tokens, keeping their offsets. Punctuation is
/// not part of any token. Unicode-safe (Dart's `\b` is ASCII-only).
List<TokenSpan> tokenSpans(String sentence) {
  final spans = <TokenSpan>[];
  final units = sentence.codeUnits;
  var i = 0;
  while (i < units.length) {
    if (!_isWordChar(units[i])) {
      i++;
      continue;
    }
    final start = i;
    while (i < units.length && _isWordChar(units[i])) {
      i++;
    }
    var end = i;
    // Hyphens/apostrophes at the edges are punctuation.
    while (end > start && "-'’".contains(sentence[end - 1])) {
      end--;
    }
    if (end > start) {
      spans.add(TokenSpan(sentence.substring(start, end), start, end));
    }
  }
  return spans;
}

/// The first token of [sentence] equal to [token], or null.
TokenSpan? findToken(String sentence, String token) {
  for (final span in tokenSpans(sentence)) {
    if (span.text == token) {
      return span;
    }
  }
  return null;
}
