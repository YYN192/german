/// Plural patterns (§5 E05, §8.4 rule 2).
library;

import 'package:stufe/features/content/domain/entities/enums.dart';

const _umlauts = {'a': 'ä', 'o': 'ö', 'u': 'ü', 'A': 'Ä', 'O': 'Ö', 'U': 'Ü'};

/// Umlauts the last a/o/u (au → äu) of [word], or returns null when there is
/// nothing to umlaut.
String? umlautStem(String word) {
  var idx = -1;
  for (var i = word.length - 1; i >= 0; i--) {
    if (_umlauts.containsKey(word[i])) {
      idx = i;
      break;
    }
  }
  if (idx < 0) {
    return null;
  }
  if ((word[idx] == 'u' || word[idx] == 'U') &&
      idx > 0 &&
      (word[idx - 1] == 'a' || word[idx - 1] == 'A')) {
    idx--;
  }
  return word.replaceRange(idx, idx + 1, _umlauts[word[idx]]!);
}

/// Derives the plural pattern from a singular/plural pair.
PluralPattern derivePluralPattern(String singular, String plural) {
  if (plural == singular) {
    return PluralPattern.none;
  }
  if (plural == '${singular}e' ||
      (singular.endsWith('nis') && plural == '${singular}se')) {
    return PluralPattern.e;
  }
  if (plural == '${singular}er') {
    return PluralPattern.er;
  }
  if (plural == '${singular}s') {
    return PluralPattern.s;
  }
  if (singular.endsWith('in') && plural == '${singular}nen') {
    return PluralPattern.nen;
  }
  if (plural == '${singular}n' || plural == '${singular}en') {
    return PluralPattern.en;
  }
  final u = umlautStem(singular);
  if (u != null) {
    if (plural == u) {
      return PluralPattern.umlautOnly;
    }
    if (plural == '${u}e') {
      return PluralPattern.umlautE;
    }
    if (plural == '${u}er') {
      return PluralPattern.umlautEr;
    }
  }
  return PluralPattern.irregular;
}

/// Plausible but wrong plurals made by applying the *other* patterns to the
/// singular (§4.6: for Buch → Buche, Buchen, Buchs). Never returns a form in
/// [realForms].
List<String> alternativePlurals(String singular, Iterable<String> realForms) {
  final real = realForms.toSet()..add(singular);
  final u = umlautStem(singular);
  final endsInE = singular.endsWith('e');
  final candidates = <String>[
    if (!endsInE) '${singular}e',
    endsInE ? '${singular}n' : '${singular}en',
    '${singular}er',
    '${singular}s',
    if (u != null) ...['${u}e', '${u}er', u],
  ];
  final seen = <String>{};
  return [
    for (final c in candidates)
      if (!real.contains(c) && seen.add(c)) c,
  ];
}
