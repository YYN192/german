/// Grading of typed German answers (§4.6). Pure functions; every rule has
/// unit tests in `test/features/practice/typed_answer_evaluator_test.dart`.
library;

import 'package:stufe/core/text/damerau_levenshtein.dart';
import 'package:stufe/core/text/diff.dart';
import 'package:stufe/core/text/normalize.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/content/domain/services/conjugation.dart';
import 'package:stufe/features/practice/domain/entities/evaluation.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

/// How letter case is judged for a single word.
enum CaseMode {
  /// Case never matters (verb forms, most small words).
  insensitive,

  /// The target is a noun: a lowercase answer is "almost".
  nounCapital,

  /// Sentence-initial word: a lowercase answer is "almost".
  sentenceStart,

  /// Case carries meaning (formal Sie): a case error is wrong.
  exact,
}

typedef Range = ({int start, int end});

/// Reasons shown in feedback. English UI strings for grading live here.
abstract final class GradingText {
  static String umlaut(String ch) =>
      'Use $ch, not a spelled-out version: tap '
      'the key row.';
  static const nounCapital = 'German nouns are always capitalised.';
  static const sentenceCapital = 'Start the sentence with a capital letter.';
  static const formalSie = 'Formal Sie (and Ihnen) always has a capital S.';
  static const onlyNounsCapital =
      'Only nouns, names and formal Sie take a capital letter here.';
  static const typo = 'Close: check the spelling.';
  static const protectedEdit =
      'The ending (or the changed vowel) is exactly what this practises.';
  static String missingArticle(String expected) =>
      'Always give the article: $expected.';
  static String wrongArticle(String expected) => 'It is $expected.';
  static const pluralArticle = 'In the plural the article is always die.';
  static const wordOrder =
      'Word order: in a statement the conjugated verb comes second.';
  static String articleToken(String expected) => 'Article: $expected.';
  static String verbEnding(String form) => 'Verb ending: it is $form here.';
  static String verbStem(String form) =>
      'Verb form: the stem changes here, it is $form.';
}

const _articles = {'der', 'die', 'das'};
const _allArticles = {'der', 'die', 'das', 'den', 'dem', 'des'};
const _formalPronouns = {'Sie', 'Ihnen', 'Ihr', 'Ihre'};
const _allPronouns = {'ich', 'du', 'er', 'sie', 'es', 'wir', 'ihr'};

int _rank(Evaluation e) => switch (e) {
  Correct() => 2,
  Almost() => 1,
  Wrong() => 0,
};

Evaluation _best(List<Evaluation> results) {
  var best = results.first;
  for (final r in results.skip(1)) {
    if (_rank(r) > _rank(best)) {
      best = r;
    }
  }
  return best;
}

bool _startsUpper(String s) =>
    s.isNotEmpty && s[0] != s[0].toLowerCase() && s[0] == s[0].toUpperCase();

bool _startsLower(String s) =>
    s.isNotEmpty && s[0] == s[0].toLowerCase() && s[0] != s[0].toUpperCase();

bool _typoAllowed(String a, String g, TypingStrictness strictness) {
  if (strictness == TypingStrictness.strict || a.length <= 4) {
    return false;
  }
  final d = damerauLevenshtein(a, g);
  if (d == 1) {
    return true;
  }
  return strictness == TypingStrictness.lenient && d == 2 && a.length >= 8;
}

bool _touchesAny(String expected, String actual, List<Range> ranges) {
  for (final r in ranges) {
    if (r.start < r.end && editTouches(expected, actual, r.start, r.end)) {
      return true;
    }
  }
  return false;
}

/// Grades one word or short fixed string against the accepted answers.
///
/// [protect] returns ranges of an accepted answer where no typo is allowed
/// (article, plural suffix, verb ending, changed stem vowel).
Evaluation evaluateWord(
  String given,
  List<String> accepted, {
  required TypingStrictness strictness,
  CaseMode caseMode = CaseMode.insensitive,
  List<Range> Function(String accepted)? protect,
  String? wrongReason,
  String? caseReason,
}) {
  final g = normalizeWord(given);
  final canonical = normalizeWord(accepted.first);
  final results = <Evaluation>[];
  for (final raw in accepted) {
    final a = normalizeWord(raw);
    results.add(
      _evaluateOne(
        g,
        a,
        strictness: strictness,
        caseMode: caseMode,
        protect: protect,
        caseReason: caseReason,
      ),
    );
  }
  final best = _best(results);
  if (best is Wrong) {
    return Wrong(
      expected: canonical,
      reason: best.reason ?? wrongReason,
      diff: diffChars(canonical, g),
    );
  }
  return best;
}

Evaluation _evaluateOne(
  String g,
  String a, {
  required TypingStrictness strictness,
  required CaseMode caseMode,
  required List<Range> Function(String accepted)? protect,
  required String? caseReason,
}) {
  if (g == a) {
    return Correct(expected: a);
  }
  final gl = g.toLowerCase();
  final al = a.toLowerCase();
  final diff = diffChars(a, g);
  if (gl == al) {
    return switch (caseMode) {
      CaseMode.insensitive => Correct(expected: a),
      CaseMode.nounCapital => Almost(
        expected: a,
        reason: caseReason ?? GradingText.nounCapital,
        diff: diff,
      ),
      CaseMode.sentenceStart => Almost(
        expected: a,
        reason: caseReason ?? GradingText.sentenceCapital,
        diff: diff,
      ),
      CaseMode.exact => Wrong(
        expected: a,
        reason: caseReason ?? GradingText.formalSie,
        diff: diff,
      ),
    };
  }
  final caseSensitive = caseMode == CaseMode.exact;
  final gc = caseSensitive ? g : gl;
  final ac = caseSensitive ? a : al;
  if (isTransliterationOf(gc, ac)) {
    final ch = firstMissingUmlaut(gc, ac) ?? 'ä';
    final reason = GradingText.umlaut(ch);
    return strictness == TypingStrictness.strict
        ? Wrong(expected: a, reason: reason, diff: diff)
        : Almost(expected: a, reason: reason, diff: diff);
  }
  if (_typoAllowed(ac, gc, strictness)) {
    final ranges = protect?.call(a) ?? const <Range>[];
    if (_touchesAny(ac, gc, ranges)) {
      return Wrong(expected: a, reason: GradingText.protectedEdit, diff: diff);
    }
    return Almost(expected: a, reason: GradingText.typo, diff: diff);
  }
  return Wrong(expected: a, reason: null, diff: diff);
}

/// Splits a leading article off: `("das", "Kind")` or `(null, "Kind")`.
({String? article, String rest}) splitArticle(String input) {
  final s = normalizeWord(input);
  final space = s.indexOf(' ');
  if (space > 0) {
    final first = s.substring(0, space).toLowerCase();
    if (_articles.contains(first)) {
      return (article: first, rest: s.substring(space + 1).trim());
    }
  }
  return (article: null, rest: s);
}

/// Noun production with article (E03, E20b/c, E21, E24): the article is
/// never a typo; a wrong or missing article is "Not quite", rated Hard, and
/// brings the gender card forward (§4.6).
Evaluation evaluateNounWithArticle(
  String given,
  Noun noun, {
  required TypingStrictness strictness,
  String? ruleTag,
}) {
  final expected = noun.withArticle;
  final parts = splitArticle(given);
  final lemma = evaluateWord(
    parts.rest,
    [noun.lemma],
    strictness: strictness,
    caseMode: CaseMode.nounCapital,
  );
  final shown = normalizeWord(given);
  if (lemma is Wrong) {
    return Wrong(
      expected: expected,
      reason: lemma.reason,
      diff: diffChars(expected, shown),
    );
  }
  if (parts.article == null) {
    return Wrong(
      expected: expected,
      reason: GradingText.missingArticle(expected),
      diff: diffChars(expected, shown),
      rating: Rating.hard,
      bringForward: const [GenderFacet()],
    );
  }
  if (parts.article != noun.article) {
    final tag = ruleTag == null ? '' : ' $ruleTag';
    return Wrong(
      expected: expected,
      reason: '${GradingText.wrongArticle(expected)}$tag',
      diff: diffChars(expected, shown),
      rating: Rating.hard,
      bringForward: const [GenderFacet()],
    );
  }
  return switch (lemma) {
    Correct() => Correct(expected: expected),
    Almost(:final reason) => Almost(
      expected: expected,
      reason: reason,
      diff: diffChars(expected, shown),
    ),
    Wrong() => throw StateError('unreachable'),
  };
}

/// Protected plural region: from where singular and plural first differ,
/// and at least the last two letters.
List<Range> pluralProtection(String singular, String plural) {
  var prefix = 0;
  while (prefix < singular.length &&
      prefix < plural.length &&
      singular[prefix] == plural[prefix]) {
    prefix++;
  }
  final start = prefix < plural.length - 2 ? prefix : plural.length - 2;
  return [(start: start < 0 ? 0 : start, end: plural.length)];
}

/// E05: the plural, with an optional `die`. Strict on umlaut and ending.
Evaluation evaluatePlural(
  String given,
  Noun noun, {
  required TypingStrictness strictness,
}) {
  final parts = splitArticle(given);
  final expected = 'die ${noun.plural}';
  if (parts.article != null && parts.article != 'die') {
    return Wrong(
      expected: expected,
      reason: GradingText.pluralArticle,
      diff: diffChars(expected, normalizeWord(given)),
    );
  }
  final e = evaluateWord(
    parts.rest,
    noun.allPlurals,
    strictness: strictness,
    caseMode: CaseMode.nounCapital,
    protect: (a) => pluralProtection(noun.lemma, a),
  );
  final shown = normalizeWord(given);
  final withArticle = parts.article == null ? 'die $shown' : shown;
  return switch (e) {
    Correct() => Correct(expected: expected),
    Almost(:final reason) => Almost(
      expected: expected,
      reason: reason,
      diff: diffChars(expected, withArticle),
    ),
    Wrong(:final reason) => Wrong(
      expected: expected,
      reason: reason,
      diff: diffChars(expected, withArticle),
    ),
  };
}

/// Verb-form protection: the last three letters and a changed stem vowel.
List<Range> verbProtection(Verb verb, Person person, String form) {
  final a = analyseForm(verb, person, form);
  return [
    (start: form.length >= 3 ? form.length - 3 : 0, end: form.length),
    if (a.vowelStart != null) (start: a.vowelStart!, end: a.vowelEnd!),
  ];
}

/// Strips a leading pronoun that fits [person] ("du liest" → "liest").
String stripPronoun(String given, Person person) {
  final s = normalizeWord(given);
  final space = s.indexOf(' ');
  if (space > 0) {
    final first = s.substring(0, space);
    if (person.pronouns.contains(first) ||
        person.pronouns.contains(first.toLowerCase())) {
      return s.substring(space + 1).trim();
    }
  }
  return s;
}

/// E14 / E13 cells: one verb form; the pronoun is optional.
Evaluation evaluateVerbForm(
  String given,
  Verb verb,
  Person person, {
  required TypingStrictness strictness,
  String? wrongReason,
}) {
  final form = stripPronoun(given, person);
  return evaluateWord(
    form,
    verb.accepted(person),
    strictness: strictness,
    protect: (a) => verbProtection(verb, person, a),
    wrongReason: wrongReason,
  );
}

/// Sentence dictation (E08): every word is marked right, almost or wrong.
Evaluation evaluateWordByWord(
  String given,
  String expected, {
  required TypingStrictness strictness,
}) {
  final e = _tokens(expected);
  final g = _tokens(given);
  final parts = <PartResult>[];
  final diff = diffWords(e.join(' '), g.join(' '));
  if (e.length == g.length) {
    for (var i = 0; i < e.length; i++) {
      final r = _evaluateOne(
        g[i],
        e[i],
        strictness: strictness,
        caseMode: i == 0 ? CaseMode.insensitive : CaseMode.nounCapital,
        protect: null,
        caseReason: null,
      );
      parts.add(
        PartResult(
          label: '',
          given: g[i],
          expected: e[i],
          verdict: switch (r) {
            Correct() => PartVerdict.correct,
            Almost() => PartVerdict.almost,
            Wrong() => PartVerdict.wrong,
          },
          reason: r is Correct ? null : r.reason,
        ),
      );
    }
  } else {
    // Different word counts: mark expected words found in order.
    var j = 0;
    for (final word in e) {
      final k = g.indexWhere((x) => x.toLowerCase() == word.toLowerCase(), j);
      final found = k >= 0;
      if (found) {
        j = k + 1;
      }
      parts.add(
        PartResult(
          label: '',
          given: found ? g[k] : '',
          expected: word,
          verdict: found ? PartVerdict.correct : PartVerdict.wrong,
        ),
      );
    }
  }
  if (parts.every((p) => p.verdict == PartVerdict.correct) &&
      e.length == g.length) {
    // Case differences in the first word are fine.
    return Correct(expected: expected, parts: parts);
  }
  if (parts.every((p) => p.verdict != PartVerdict.wrong) &&
      e.length == g.length) {
    return Almost(
      expected: expected,
      reason: parts.firstWhere((p) => p.reason != null).reason,
      diff: diff,
      parts: parts,
    );
  }
  return Wrong(expected: expected, reason: null, diff: diff, parts: parts);
}

/// What a typed sentence is compared against.
final class SentenceTarget {
  const SentenceTarget({
    required this.accepted,
    this.almost = const [],
    this.mistakes = const [],
    this.verb,
  });

  /// Canonical first.
  final List<String> accepted;

  /// `(text, reason)` graded "almost".
  final List<({String text, String reason})> almost;

  /// `(text, reason)` known mistakes, graded wrong with that reason.
  final List<({String text, String reason})> mistakes;

  /// The verb the sentence practises (protects its ending, names errors).
  final Verb? verb;
}

List<String> _tokens(String s) {
  final n = normalizeSentence(s);
  return n.isEmpty ? const [] : n.split(' ');
}

/// Sentences (E25, E27, E19b, phrases, E07 multi-word gaps).
Evaluation evaluateSentence(
  String given,
  SentenceTarget target, {
  required TypingStrictness strictness,
}) {
  final canonical = target.accepted.first;
  final g = normalizeSentence(given);
  final gl = g.toLowerCase();
  for (final a in target.accepted) {
    if (normalizeSentence(a) == g) {
      return Correct(expected: canonical);
    }
  }
  for (final m in target.mistakes) {
    if (normalizeSentence(m.text).toLowerCase() == gl) {
      return Wrong(
        expected: canonical,
        reason: m.reason,
        diff: diffWords(normalizeSentence(canonical), g),
      );
    }
  }
  for (final m in target.almost) {
    if (normalizeSentence(m.text) == g) {
      return Almost(
        expected: canonical,
        reason: m.reason,
        diff: diffWords(normalizeSentence(canonical), g),
      );
    }
  }
  final verbForms = {
    if (target.verb != null)
      for (final forms in target.verb!.present.values)
        for (final f in forms) f.toLowerCase(),
  };
  final results = <Evaluation>[];
  for (final a in target.accepted) {
    results.add(
      _compareTokens(
        _tokens(a),
        _tokens(given),
        strictness: strictness,
        verbForms: verbForms,
        verb: target.verb,
        shownExpected: canonical,
      ),
    );
  }
  final best = _best(results);
  if (best is! Wrong) {
    return best;
  }
  // Pick the closest accepted sentence for the diff and error category.
  final gTokens = _tokens(given);
  var closest = _tokens(canonical);
  var bestDistance = 1 << 30;
  for (final a in target.accepted) {
    final t = _tokens(a);
    final d = _tokenDistance(t, gTokens);
    if (d < bestDistance) {
      bestDistance = d;
      closest = t;
    }
  }
  return Wrong(
    expected: canonical,
    reason: best.reason ?? _wrongCategory(closest, gTokens, verbForms),
    diff: diffWords(closest.join(' '), gTokens.join(' ')),
  );
}

Evaluation _compareTokens(
  List<String> a,
  List<String> g, {
  required TypingStrictness strictness,
  required Set<String> verbForms,
  required Verb? verb,
  required String shownExpected,
}) {
  final diff = diffWords(a.join(' '), g.join(' '));
  List<Range> lastThree(String s) => [
    (start: s.length >= 3 ? s.length - 3 : 0, end: s.length),
  ];
  List<Range> Function(String)? protectionFor(String token, bool isVerb) {
    if (isVerb && verb != null) {
      final lower = token.toLowerCase();
      for (final p in Person.values) {
        if (verb.accepted(p).any((f) => f.toLowerCase() == lower)) {
          // Ending and a changed stem vowel (e → ie in liest).
          return (s) => verbProtection(verb, p, s);
        }
      }
    }
    return isVerb || _allArticles.contains(token.toLowerCase())
        ? lastThree
        : null;
  }

  if (a.length != g.length) {
    return Wrong(expected: shownExpected, reason: null, diff: diff);
  }
  String? almostReason;
  for (var i = 0; i < a.length; i++) {
    final at = a[i];
    final gt = g[i];
    if (at == gt) {
      continue;
    }
    final isVerb = verbForms.contains(at.toLowerCase());
    if (at.toLowerCase() == gt.toLowerCase()) {
      if (i == 0) {
        // Sentence-initial: case is not graded (formal Sie at the start
        // cannot be told apart from sie).
        continue;
      }
      if (_formalPronouns.contains(at) && _startsLower(gt)) {
        return Wrong(
          expected: shownExpected,
          reason: GradingText.formalSie,
          diff: diff,
        );
      }
      almostReason ??= _startsUpper(at)
          ? GradingText.nounCapital
          : GradingText.onlyNounsCapital;
      continue;
    }
    final w = _evaluateOne(
      gt,
      at,
      strictness: strictness,
      caseMode: i == 0 ? CaseMode.insensitive : CaseMode.nounCapital,
      protect: protectionFor(at, isVerb),
      caseReason: null,
    );
    switch (w) {
      case Correct():
        continue;
      case Almost(:final reason):
        almostReason ??= reason;
      case Wrong():
        return Wrong(expected: shownExpected, reason: null, diff: diff);
    }
  }
  if (almostReason != null) {
    return Almost(expected: shownExpected, reason: almostReason, diff: diff);
  }
  return Correct(expected: shownExpected);
}

int _tokenDistance(List<String> a, List<String> b) {
  final lowerA = a.map((t) => t.toLowerCase()).toList();
  final lowerB = b.map((t) => t.toLowerCase()).toList();
  final diff = diffWords(lowerA.join(' '), lowerB.join(' '));
  return diff.where((s) => s.op != DiffOp.equal).length;
}

String? _wrongCategory(List<String> a, List<String> g, Set<String> verbForms) {
  final la = a.map((t) => t.toLowerCase()).toList();
  final lg = g.map((t) => t.toLowerCase()).toList();
  if (la.length == lg.length && la.join(' ') != lg.join(' ')) {
    final sortedA = [...la]..sort();
    final sortedG = [...lg]..sort();
    if (sortedA.join(' ') == sortedG.join(' ')) {
      return GradingText.wordOrder;
    }
  }
  final n = la.length < lg.length ? la.length : lg.length;
  for (var i = 0; i < n; i++) {
    if (la[i] == lg[i]) {
      continue;
    }
    if (_allArticles.contains(la[i]) && _allArticles.contains(lg[i])) {
      final next = i + 1 < a.length ? ' ${a[i + 1]}' : '';
      return GradingText.articleToken('${a[i]}$next');
    }
    if (verbForms.contains(la[i]) &&
        !_allPronouns.contains(lg[i]) &&
        lg[i].length >= 2 &&
        la[i].length >= 2 &&
        la[i].substring(0, 2) == lg[i].substring(0, 2)) {
      return GradingText.verbEnding(a[i]);
    }
    if (verbForms.contains(la[i]) &&
        !_allPronouns.contains(lg[i]) &&
        lg[i].isNotEmpty &&
        la[i][0] == lg[i][0] &&
        damerauLevenshtein(la[i], lg[i]) <= 2) {
      // lest for liest, fahrt for fährt: the stem vowel is wrong.
      return GradingText.verbStem(a[i]);
    }
    return null;
  }
  return null;
}
