/// Grading for the grammar exercises (E06, E13–E27).
library;

import 'package:stufe/core/text/normalize.dart';
import 'package:stufe/core/text/tokens.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/content/domain/services/case_rules.dart';
import 'package:stufe/features/content/domain/services/conjugation.dart';
import 'package:stufe/features/content/domain/services/perfekt_rules.dart';
import 'package:stufe/features/practice/domain/entities/answer.dart';
import 'package:stufe/features/practice/domain/entities/evaluation.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/evaluators/typed_answer_evaluator.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';

Evaluation _pick(int given, int correct, String expected, {String? reason}) =>
    given == correct
    ? Correct(expected: expected, reason: reason)
    : Wrong(expected: expected, reason: reason, diff: const []);

PartVerdict _verdictOf(Evaluation e) => switch (e) {
  Correct() => PartVerdict.correct,
  Almost() => PartVerdict.almost,
  Wrong() => PartVerdict.wrong,
};

/// Grades a grammar exercise, or returns null when [answer] does not fit.
Evaluation? evaluateGrammar(
  Exercise exercise,
  Answer answer,
  TypingStrictness strictness,
) {
  switch ((exercise, answer)) {
    case (final GenderRuleExercise e, ChoiceAnswer(:final index)):
      return _pick(
        index,
        e.correctIndex,
        e.noun.withArticle,
        reason: e.feedback.ruleText,
      );

    case (final ConjugationGridExercise e, GridAnswer(:final cells)):
      return gradeConjugationGrid(e.verb, cells, strictness: strictness);

    case (final QuickConjugateExercise e, TextAnswer(:final text)):
      return evaluateVerbForm(
        text,
        e.verb,
        e.person,
        strictness: strictness,
        wrongReason: e.feedback.ruleText,
      );

    case (final VerbGroupSortExercise e, final GroupSortAnswer a):
      return _groupSort(e, a, strictness);

    case (final SpotErrorExercise e, final SpotErrorAnswer a):
      return gradeSpotError(e, a);

    case (final PronounSwapExercise e, TextAnswer(:final text)):
      final s = e.swap;
      if (normalizeSentence(text).contains(' ')) {
        return evaluateSentence(
          text,
          SentenceTarget(accepted: ['${s.answer} ${s.rest}']),
          strictness: strictness,
        );
      }
      return evaluateWord(
        text,
        [s.answer],
        strictness: strictness,
        caseMode: CaseMode.sentenceStart,
        wrongReason: e.feedback.ruleText,
      );

    case (final WhoCouldItBeExercise e, MultiChoiceAnswer(:final indices))
        when !e.isContext:
      return _subjects(e, indices);

    case (final WhoCouldItBeExercise e, ChoiceAnswer(:final index))
        when e.isContext:
      return _pick(
        index,
        e.correctMeaning,
        WhoCouldItBeExercise.meanings[e.correctMeaning],
        reason: e.feedback.ruleText,
      );

    case (final RegisterExercise e, ChoiceAnswer(:final index))
        when e.isSituation:
      return _pick(
        index,
        e.correctIndex,
        e.situation!.answer,
        reason: e.situation!.reason,
      );

    case (final RegisterExercise e, TextAnswer(:final text))
        when !e.isSituation:
      return evaluateSentence(
        text,
        SentenceTarget(accepted: e.to!.allAccepted),
        strictness: strictness,
      );

    case (final SequenceOrderExercise e, OrderAnswer(:final order)):
      return gradeOrder(e.labels, order, reason: e.feedback.ruleText);

    case (final NextInSequenceExercise e, TextAnswer(:final text)):
      return _optionalArticle(text, e.answer, strictness);

    case (final TimeOfDayExercise e, TextAnswer(:final text)):
      return evaluateNounWithArticle(
        text,
        e.answer,
        strictness: strictness,
        ruleTag: e.feedback.ruleText,
      );

    case (final CompassExercise e, ChoiceAnswer(:final index)) when e.tap:
      return _pick(
        index,
        e.target,
        e.answer.withArticle,
        reason: e.feedback.ruleText,
      );

    case (final CompassExercise e, TextAnswer(:final text)) when !e.tap:
      return evaluateNounWithArticle(
        text,
        e.answer,
        strictness: strictness,
        ruleTag: e.feedback.ruleText,
      );

    case (final CapitalisationExercise e, MultiChoiceAnswer(:final indices)):
      return _capitals(e, indices);

    case (final NominaliseExercise e, TextAnswer(:final text)):
      return evaluateNounWithArticle(
        text,
        e.noun,
        strictness: strictness,
        ruleTag: e.feedback.ruleText,
      );

    case (final AnimalFamilyExercise e, GridAnswer(:final cells)):
      return gradeAnimalFamily(e, cells, strictness: strictness);

    case (final CountryChunkExercise e, TextAnswer(:final text)):
      return evaluateSentence(
        text,
        SentenceTarget(accepted: e.chunk.allAccepted),
        strictness: strictness,
      );

    case (final SentenceBuilderExercise e, OrderAnswer(:final order)):
      return gradeBuilder(e, order);

    case (final TranslateSentenceExercise e, TextAnswer(:final text)):
      final s = e.sentence;
      return evaluateSentence(
        text,
        SentenceTarget(
          accepted: s.allAccepted,
          almost: [for (final a in s.almost) (text: a.text, reason: a.reason)],
          mistakes: [
            for (final m in s.mistakes) (text: m.text, reason: m.reason),
          ],
          verb: e.verb,
        ),
        strictness: strictness,
      );

    case (final AccusativeExercise e, ChoiceAnswer(:final index)):
      return gradeAccusative(e, e.options[index]);

    case (final AccusativePronounExercise e, ChoiceAnswer(:final index)):
      return gradeAccusativePronoun(e, e.options[index]);

    case (final PerfektExercise e, ChoiceAnswer(:final index)):
      return _pick(
        index,
        e.correctIndex,
        e.answerPhrase,
        reason: e.feedback.ruleText,
      );

    case (final PerfektExercise e, GridAnswer(:final cells)):
      return gradePerfekt(e, cells, strictness);

    default:
      return null;
  }
}

/// E28: the object's article. The reason names the case; an article of
/// another gender also brings the noun's article card forward.
Evaluation gradeAccusative(AccusativeExercise e, String given) {
  final noun = e.noun;
  final kind = e.kind;
  // "den Mond" is fine too: only the article is graded.
  var g = looseForm(given);
  final lemma = noun.lemma.toLowerCase();
  if (g.endsWith(' $lemma')) {
    g = g.substring(0, g.length - lemma.length - 1).trim();
  }
  final expected = '${e.answer} ${noun.lemma}';
  if (g == e.answer.toLowerCase()) {
    return Correct(expected: expected, reason: e.feedback.ruleText);
  }
  final rule = accusativeRule(noun, kind);
  final masculineObject = kind.accusative(Gender.masculine);
  final String reason;
  var genderSlip = false;
  if (noun.gender == Gender.masculine && g == kind.nominative(noun.gender)) {
    reason = rule;
  } else if (noun.gender != Gender.masculine && g == masculineObject) {
    reason = onlyMasculineChanges(noun, kind);
  } else if (ArticleKind.ofForm(g) == kind &&
      !gendersOfForm(g, kind).contains(noun.gender)) {
    genderSlip = true;
    reason = '${noun.withArticle}. $rule';
  } else {
    reason = rule;
  }
  return Wrong(
    expected: expected,
    reason: reason,
    diff: const [],
    bringForward: genderSlip ? const [GenderFacet()] : const [],
  );
}

/// E13: every cell graded; the card is rated by the worst cell. Wrong cells
/// that have their own `form:` card bring it forward.
Evaluation gradeConjugationGrid(
  Verb verb,
  List<String> cells, {
  required TypingStrictness strictness,
}) {
  final parts = <PartResult>[];
  final wrongPersons = <Person>[];
  for (var i = 0; i < Person.values.length; i++) {
    final p = Person.values[i];
    final given = i < cells.length ? cells[i] : '';
    final r = evaluateVerbForm(
      given,
      verb,
      p,
      strictness: strictness,
      wrongReason: explainForm(verb, p),
    );
    if (r is Wrong) {
      wrongPersons.add(p);
    }
    parts.add(
      PartResult(
        label: p.label,
        given: given.trim(),
        expected: verb.form(p),
        verdict: _verdictOf(r),
        reason: switch (r) {
          Correct() => null,
          Almost(:final reason) => reason,
          Wrong() => explainForm(verb, p),
        },
      ),
    );
  }
  final expected = [for (final p in Person.values) '${p.label} ${verb.form(p)}']
      .join(' · ');
  final firstWrong = parts
      .where((p) => p.verdict == PartVerdict.wrong)
      .firstOrNull;
  if (firstWrong != null) {
    return Wrong(
      expected: expected,
      reason: firstWrong.reason,
      diff: const [],
      parts: parts,
      bringForward: [for (final p in wrongPersons) FormFacet(p)],
    );
  }
  final firstAlmost = parts
      .where((p) => p.verdict == PartVerdict.almost)
      .firstOrNull;
  if (firstAlmost != null) {
    return Almost(
      expected: expected,
      reason: firstAlmost.reason,
      diff: const [],
      parts: parts,
    );
  }
  return Correct(expected: expected, parts: parts);
}

Evaluation _groupSort(
  VerbGroupSortExercise e,
  GroupSortAnswer a,
  TypingStrictness strictness,
) {
  final v = e.verb;
  final cell = '${e.person.shortPronoun} ${v.form(e.person)}';
  if (a.groupIndex != e.correctGroup) {
    return Wrong(
      expected: '${v.group.label}: $cell',
      reason: '${v.infinitive}: ${v.group.rule}',
      diff: const [],
    );
  }
  final r = evaluateVerbForm(
    a.form,
    v,
    e.person,
    strictness: strictness,
    wrongReason: explainForm(v, e.person),
  );
  return switch (r) {
    Correct() => Correct(expected: cell, reason: v.group.rule),
    Almost(:final reason, :final diff) => Almost(
      expected: v.form(e.person),
      reason: reason,
      diff: diff,
    ),
    Wrong(:final reason, :final diff) => Wrong(
      expected: v.form(e.person),
      reason: 'Right group. $reason',
      diff: diff,
    ),
  };
}

const _formal = {'Sie', 'Ihnen', 'Ihr', 'Ihre'};

/// E16: detection and fix must both be right for Good. The fix is graded
/// strictly (it is the point of the exercise: *fahrt* vs *fährt*).
Evaluation gradeSpotError(SpotErrorExercise e, SpotErrorAnswer a) {
  final entry = e.entry;
  if (entry.correct) {
    return a.tokenIndex == null
        ? Correct(expected: entry.sentence, reason: entry.reason)
        : Wrong(
            expected: entry.sentence,
            reason: 'This sentence is correct. ${entry.reason}',
            diff: const [],
          );
  }
  final fixLine = '${entry.wrongToken} → ${entry.fix}. ${entry.reason}';
  if (a.tokenIndex == null) {
    return Wrong(expected: entry.corrected, reason: fixLine, diff: const []);
  }
  if (a.tokenIndex != e.wrongIndex) {
    return Wrong(
      expected: entry.corrected,
      reason: 'The error is “${entry.wrongToken}”: $fixLine',
      diff: const [],
    );
  }
  final fix = entry.fix!;
  final r = evaluateWord(
    a.correction,
    [fix],
    strictness: TypingStrictness.strict,
    caseMode: _formal.contains(fix) && a.tokenIndex! > 0
        ? CaseMode.exact
        : CaseMode.insensitive,
  );
  return switch (r) {
    Correct() => Correct(expected: entry.corrected, reason: entry.reason),
    Almost(:final reason, :final diff) ||
    Wrong(:final reason, :final diff) => Wrong(
      expected: entry.corrected,
      reason:
          'Right word, but the fix is ${entry.fix}. '
          '${reason ?? entry.reason}',
      diff: diff,
    ),
  };
}

/// E18: exact set; partial (some right) → Almost (Hard).
Evaluation _subjects(WhoCouldItBeExercise e, Set<int> picked) {
  final correct = e.correctSubjects;
  final expected = [for (final i in correct) Subject.values[i].label]
      .join(', ');
  final reason = e.feedback.ruleText;
  if (picked.length == correct.length && picked.containsAll(correct)) {
    return Correct(expected: expected, reason: reason);
  }
  final parts = [
    for (final s in Subject.values)
      if (correct.contains(s.index) || picked.contains(s.index))
        PartResult(
          label: s.label,
          given: picked.contains(s.index) ? '✓' : '',
          expected: correct.contains(s.index) ? '✓' : '',
          verdict: correct.contains(s.index) == picked.contains(s.index)
              ? PartVerdict.correct
              : PartVerdict.wrong,
        ),
  ];
  if (picked.intersection(correct).isNotEmpty) {
    return Almost(
      expected: expected,
      reason: reason,
      diff: const [],
      parts: parts,
    );
  }
  return Wrong(
    expected: expected,
    reason: reason,
    diff: const [],
    parts: parts,
  );
}

/// E20a / E19c: exact order.
Evaluation gradeOrder(List<String> labels, List<int> order, {String? reason}) {
  final expected = labels.join(' → ');
  var ok = order.length == labels.length;
  final parts = <PartResult>[];
  for (var i = 0; i < labels.length; i++) {
    final given = i < order.length && order[i] < labels.length
        ? labels[order[i]]
        : '';
    final right = i < order.length && order[i] == i;
    ok = ok && right;
    parts.add(
      PartResult(
        label: '${i + 1}',
        given: given,
        expected: labels[i],
        verdict: right ? PartVerdict.correct : PartVerdict.wrong,
      ),
    );
  }
  return ok
      ? Correct(expected: expected, reason: reason)
      : Wrong(expected: expected, reason: reason, diff: const [], parts: parts);
}

/// E20b: the article is optional; if typed it must be right.
Evaluation _optionalArticle(
  String text,
  Noun answer,
  TypingStrictness strictness,
) {
  final parts = splitArticle(text);
  if (parts.article != null) {
    return evaluateNounWithArticle(text, answer, strictness: strictness);
  }
  final r = evaluateWord(
    text,
    [answer.lemma],
    strictness: strictness,
    caseMode: CaseMode.nounCapital,
  );
  return switch (r) {
    Correct() => Correct(expected: answer.withArticle),
    _ => r,
  };
}

/// E22: exact set match (strict by design).
Evaluation _capitals(CapitalisationExercise e, Set<int> picked) {
  final expected = e.words.join(' ');
  if (picked.length == e.capitals.length && picked.containsAll(e.capitals)) {
    return Correct(expected: expected, reason: e.feedback.ruleText);
  }
  final missed = [
    for (final i in e.capitals)
      if (!picked.contains(i)) e.words[i],
  ];
  final extra = [
    for (final i in picked)
      if (!e.capitals.contains(i) && i < e.words.length) e.words[i],
  ];
  final reason = [
    if (missed.isNotEmpty) 'Needs a capital: ${missed.join(', ')}.',
    if (extra.isNotEmpty) 'Stays lowercase: ${extra.join(', ')}.',
  ].join(' ');
  return Wrong(expected: expected, reason: reason, diff: const []);
}

/// E24: every slot is graded and shown; the verdict (and so the rating) is
/// the card's own slot when the card belongs to a member noun, otherwise the
/// worst slot.
Evaluation gradeAnimalFamily(
  AnimalFamilyExercise e,
  List<String> cells, {
  required TypingStrictness strictness,
}) {
  final results = <Evaluation>[];
  final parts = <PartResult>[];
  for (var i = 0; i < e.members.length; i++) {
    final given = i < cells.length ? cells[i] : '';
    final r = evaluateNounWithArticle(
      given,
      e.members[i],
      strictness: strictness,
    );
    results.add(r);
    parts.add(
      PartResult(
        label: AnimalFamilyExercise.slots[i],
        given: given.trim(),
        expected: e.members[i].withArticle,
        verdict: _verdictOf(r),
        reason: r is Correct ? null : r.reason,
      ),
    );
  }
  final expected = e.members.map((m) => m.withArticle).join(', ');
  final own = e.members.indexWhere((m) => m.id == e.itemId);
  final Evaluation deciding;
  if (own >= 0) {
    deciding = results[own];
  } else {
    deciding =
        results.whereType<Wrong>().firstOrNull ??
        results.whereType<Almost>().firstOrNull ??
        results.first;
  }
  final reason =
      deciding.reason ??
      parts.where((p) => p.reason != null).firstOrNull?.reason ??
      e.feedback.ruleText;
  return switch (deciding) {
    Correct() => Correct(expected: expected, parts: parts, reason: reason),
    Almost() => Almost(
      expected: expected,
      reason: reason,
      diff: const [],
      parts: parts,
    ),
    Wrong(:final rating) => Wrong(
      expected: expected,
      reason: reason,
      diff: const [],
      parts: parts,
      rating: rating,
    ),
  };
}

/// E26: exact order against the canonical sentence or a listed V2
/// alternative. Tiles may be lowercased at the start, so compare
/// case-insensitively.
Evaluation gradeBuilder(SentenceBuilderExercise e, List<int> order) {
  final built = [
    for (final i in order)
      if (i >= 0 && i < e.tiles.length) e.tiles[i].toLowerCase(),
  ];
  for (final a in e.sentence.allAccepted) {
    final target = [for (final t in tokenSpans(a)) t.text.toLowerCase()];
    if (_sameList(target, built)) {
      return Correct(expected: a, reason: e.feedback.ruleText);
    }
  }
  return Wrong(
    expected: e.sentence.de,
    reason: e.feedback.ruleText,
    diff: const [],
  );
}

bool _sameList(List<String> a, List<String> b) {
  if (a.length != b.length) {
    return false;
  }
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}

/// E29: the auxiliary must be exact; the Partizip II may have a typo
/// (Almost). Each part carries its own rule.
Evaluation gradePerfekt(
  PerfektExercise e,
  List<String> cells,
  TypingStrictness strictness,
) {
  final givenAux = cells.isEmpty ? '' : cells[0].trim();
  final givenPart = cells.length < 2 ? '' : cells[1];
  final auxOk = givenAux.toLowerCase() == e.auxiliary.toLowerCase();
  final aux = PartResult(
    label: 'haben / sein',
    given: givenAux,
    expected: e.auxiliary,
    verdict: auxOk ? PartVerdict.correct : PartVerdict.wrong,
    reason: auxOk ? null : auxiliaryRule(e.verb),
  );
  final r = evaluateWord(
    givenPart,
    [e.participle],
    strictness: strictness,
    wrongReason: participleRule(e.verb),
  );
  final participle = PartResult(
    label: 'Partizip II',
    given: givenPart.trim(),
    expected: e.participle,
    verdict: _verdictOf(r),
    reason: switch (r) {
      Correct() => null,
      Almost(:final reason) || Wrong(:final reason) => reason,
    },
  );
  final parts = [aux, participle];
  if (auxOk && r is Correct) {
    return Correct(expected: e.answerPhrase, parts: parts);
  }
  if (auxOk && r is Almost) {
    return Almost(
      expected: e.answerPhrase,
      reason: participle.reason,
      diff: const [],
      parts: parts,
    );
  }
  return Wrong(
    expected: e.answerPhrase,
    reason: auxOk ? participle.reason : aux.reason,
    diff: const [],
    parts: parts,
  );
}

/// E28 for a pronoun. A capital only matters for sie/Sie: Sie is the
/// formal you, sie is she or they.
Evaluation gradeAccusativePronoun(AccusativePronounExercise e, String given) {
  final g = given.trim().replaceAll(RegExp(r'[.?!]+$'), '');
  final expected = e.answer;
  final sameLetters = g.toLowerCase() == expected.toLowerCase();
  if (g == expected || (sameLetters && expected.toLowerCase() != 'sie')) {
    return Correct(expected: expected, reason: e.feedback.ruleText);
  }
  final reason = !sameLetters
      ? pronounAccusativeRule(e.pronoun)
      : expected == 'Sie'
      ? 'Formal Sie keeps its capital: Sie.'
      : 'Capital Sie is the formal you; here it is sie.';
  return Wrong(expected: expected, reason: reason, diff: const []);
}
