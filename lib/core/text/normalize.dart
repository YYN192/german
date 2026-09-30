/// Text normalisation used by every answer evaluator (§4.6).
library;

const _combiningDiaeresis = 0x0308;
const _combiningAcute = 0x0301;
const _combiningGrave = 0x0300;
const _combiningCircumflex = 0x0302;

const Map<int, Map<String, String>> _compose = {
  _combiningDiaeresis: {
    'a': 'ä',
    'o': 'ö',
    'u': 'ü',
    'A': 'Ä',
    'O': 'Ö',
    'U': 'Ü',
    'e': 'ë',
    'i': 'ï',
    'E': 'Ë',
    'I': 'Ï',
    'y': 'ÿ',
  },
  _combiningAcute: {
    'a': 'á',
    'e': 'é',
    'i': 'í',
    'o': 'ó',
    'u': 'ú',
    'A': 'Á',
    'E': 'É',
    'I': 'Í',
    'O': 'Ó',
    'U': 'Ú',
  },
  _combiningGrave: {
    'a': 'à',
    'e': 'è',
    'i': 'ì',
    'o': 'ò',
    'u': 'ù',
    'A': 'À',
    'E': 'È',
    'I': 'Ì',
    'O': 'Ò',
    'U': 'Ù',
  },
  _combiningCircumflex: {
    'a': 'â',
    'e': 'ê',
    'i': 'î',
    'o': 'ô',
    'u': 'û',
    'A': 'Â',
    'E': 'Ê',
    'I': 'Î',
    'O': 'Ô',
    'U': 'Û',
  },
};

/// Composes the decomposed sequences that matter for German input
/// (base letter + combining mark) into their precomposed (NFC) form.
///
/// Dart has no built-in Unicode normaliser; some Android keyboards emit
/// `u + U+0308` instead of `ü`. This covers every character Stufe grades.
/// See docs/DECISIONS.md.
String toNfc(String input) {
  if (!input.runes.any(_compose.containsKey)) {
    return input;
  }
  final out = StringBuffer();
  final runes = input.runes.toList();
  for (var i = 0; i < runes.length; i++) {
    final current = String.fromCharCode(runes[i]);
    if (i + 1 < runes.length) {
      final table = _compose[runes[i + 1]];
      final composed = table?[current];
      if (composed != null) {
        out.write(composed);
        i++;
        continue;
      }
    }
    out.write(current);
  }
  return out.toString();
}

final _whitespace = RegExp(r'\s+');
final _trailingPunctuation = RegExp(r'[.,!?;:…]+$');
final _leadingPunctuation = RegExp(r'^[¡¿„“"]+');
final _sentencePunctuation = RegExp(r'[.,!?;:…„“”"«»‹›()\[\]]');

/// Base normalisation: NFC, unified apostrophes, trimmed, internal
/// whitespace collapsed.
String normalizeBasic(String input) {
  var s = toNfc(input);
  s = s
      .replaceAll('’', "'")
      .replaceAll('‘', "'")
      .replaceAll('`', "'")
      .replaceAll('´', "'")
      .replaceAll(' ', ' ');
  return s.trim().replaceAll(_whitespace, ' ');
}

/// Normalisation for a single word or short phrase (noun with article, verb
/// form): also strips surrounding punctuation.
String normalizeWord(String input) {
  final s = normalizeBasic(input)
      .replaceAll(_trailingPunctuation, '')
      .replaceAll(_leadingPunctuation, '');
  return s.trim();
}

/// Normalisation for a whole sentence: punctuation is removed (apostrophes
/// kept) and whitespace collapsed. Case is kept, because German noun
/// capitalisation is graded.
String normalizeSentence(String input) {
  final s = normalizeBasic(input).replaceAll(_sentencePunctuation, ' ');
  return s.trim().replaceAll(_whitespace, ' ');
}

/// Lowercase, punctuation-free comparison form (speech transcripts).
String looseForm(String input) => normalizeSentence(input).toLowerCase();

/// Replaces umlauts and ß with their ASCII transliterations.
String foldUmlauts(String input) {
  return input
      .replaceAll('ä', 'ae')
      .replaceAll('ö', 'oe')
      .replaceAll('ü', 'ue')
      .replaceAll('Ä', 'Ae')
      .replaceAll('Ö', 'Oe')
      .replaceAll('Ü', 'Ue')
      .replaceAll('ß', 'ss')
      .replaceAll('ẞ', 'SS');
}

const _umlautChars = {'ä', 'ö', 'ü', 'Ä', 'Ö', 'Ü', 'ß', 'ẞ'};

bool containsUmlaut(String s) => s.split('').any(_umlautChars.contains);

/// True when [input] is [expected] written with ae/oe/ue/ss instead of
/// ä/ö/ü/ß (fully or partly).
bool isTransliterationOf(String input, String expected) {
  if (input == expected || !containsUmlaut(expected)) {
    return false;
  }
  return foldUmlauts(input) == foldUmlauts(expected);
}

/// The first umlaut character of [expected] that is missing from [input].
String? firstMissingUmlaut(String input, String expected) {
  for (final ch in expected.split('')) {
    if (_umlautChars.contains(ch) && !input.contains(ch)) {
      return ch;
    }
  }
  return null;
}

/// Uppercases the first character.
String capitalize(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// Lowercases the first character.
String decapitalize(String s) =>
    s.isEmpty ? s : s[0].toLowerCase() + s.substring(1);

/// Splits a sentence into word tokens (punctuation removed).
List<String> tokenize(String sentence) {
  final s = normalizeSentence(sentence);
  if (s.isEmpty) {
    return const [];
  }
  return s.split(' ');
}
