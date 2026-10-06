/// Generators for grammar: E06, E13–E27.
library;

import 'package:stufe/core/text/tokens.dart';
import 'package:stufe/features/content/domain/entities/banks.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/content/domain/services/case_rules.dart';
import 'package:stufe/features/content/domain/services/conjugation.dart';
import 'package:stufe/features/content/domain/services/perfekt_rules.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/generators/gen_context.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

FeedbackInfo _fb(ContentItem item, GenContext ctx) =>
    ctx.feedback.forItem(item, mnemonic: ctx.mnemonicFor(item.id));

FeedbackInfo _verbFb(Verb v, Person? p, GenContext ctx) {
  final base = _fb(v, ctx);
  return FeedbackInfo(
    speak: p == null ? v.infinitive : '${p.shortPronoun} ${v.form(p)}',
    example: base.example,
    ruleText: p == null ? v.group.rule : explainForm(v, p),
    ruleTopicId: base.ruleTopicId,
    mnemonic: base.mnemonic,
  );
}

/// E06: rule detective. For a rule card: lesson nouns, transfer nouns and
/// ~25% exception traps. For a noun's gender card: that noun and its rule.
Exercise? genderRule(StudyCard? card, ContentItem item, GenContext ctx) {
  final Noun noun;
  final GenderRule rule;
  var trap = false;
  if (item is GenderRule) {
    if (item.gender == null) {
      return null;
    }
    rule = item;
    final examples = [
      for (final id in item.exampleNounIds)
        if (ctx.curriculum.itemOf<Noun>(id) case final Noun n) n,
    ];
    final exceptions = [
      for (final id in item.exceptionNounIds)
        if (ctx.curriculum.itemOf<Noun>(id) case final Noun n) n,
    ];
    if (examples.isEmpty && exceptions.isEmpty) {
      return null;
    }
    trap =
        exceptions.isNotEmpty &&
        (examples.isEmpty || ctx.rng.nextDouble() < 0.25);
    if (trap) {
      noun = ctx.rng.pick(exceptions);
    } else {
      // Prefer transfer nouns half the time: they test the rule itself.
      final transfer = examples.where((n) => n.isTransferOnly).toList();
      noun = transfer.isNotEmpty && ctx.rng.nextBool()
          ? ctx.rng.pick(transfer)
          : ctx.rng.pick(examples);
    }
  } else if (item is Noun) {
    final followed = ctx.feedback.followedRule(item);
    final found = followed ?? ctx.feedback.brokenRule(item);
    if (found == null || found.gender == null) {
      return null;
    }
    noun = item;
    rule = found;
    trap = followed == null;
  } else {
    return null;
  }
  final suffix = trap ? null : rule.suffixOf(noun.lemma);
  final suffixStart = suffix == null ? null : noun.lemma.length - suffix.length;
  final why = trap
      ? 'Exception: ${rule.english.toLowerCase()}, but it is '
            '${noun.withArticle}.'
      : suffix != null
      ? '-$suffix → ${rule.gender!.article} (${rule.reliability.label}).'
      : '${rule.english} (${rule.reliability.label}).';
  return GenderRuleExercise(
    itemId: item.id,
    card: card,
    feedback: FeedbackInfo(
      speak: noun.withArticle,
      ruleText: why,
      ruleTopicId: rule.topicIds.first,
      note: '${noun.withArticle} = ${noun.english}',
      mnemonic: ctx.mnemonicFor(item.id),
    ),
    noun: noun,
    rule: rule,
    suffixStart: suffixStart,
    isTrap: trap,
  );
}

bool _conjugable(ContentItem item) => item is Verb && !item.meaningOnly;

/// E13: the whole table.
Exercise? conjugationGrid(StudyCard? card, ContentItem item, GenContext ctx) {
  if (!_conjugable(item)) {
    return null;
  }
  final v = item as Verb;
  return ConjugationGridExercise(
    itemId: v.id,
    card: card,
    verb: v,
    feedback: _verbFb(v, null, ctx),
  );
}

Person _personFor(StudyCard? card, GenContext ctx) => switch (card?.facet) {
  FormFacet(:final person) => person,
  _ => ctx.rng.pick(Person.values),
};

/// E14: one form.
Exercise? quickConjugate(StudyCard? card, ContentItem item, GenContext ctx) {
  if (!_conjugable(item)) {
    return null;
  }
  final v = item as Verb;
  final p = _personFor(card, ctx);
  return QuickConjugateExercise(
    itemId: v.id,
    card: card,
    verb: v,
    person: p,
    feedback: _verbFb(v, p, ctx),
  );
}

/// E15: pick the verb's pattern, then produce the cell that pattern changes.
Exercise? verbGroupSort(StudyCard? card, ContentItem item, GenContext ctx) {
  if (!_conjugable(item)) {
    return null;
  }
  final v = item as Verb;
  final p = switch (v.group) {
    VerbGroup.sibilantStem => Person.du,
    VerbGroup.dentalStem => ctx.rng.pick([
      Person.du,
      Person.erSieEs,
      Person.ihr,
    ]),
    VerbGroup.elnStem => Person.ich,
    VerbGroup.aToAe ||
    VerbGroup.eToI ||
    VerbGroup.eToIe => ctx.rng.pick([Person.du, Person.erSieEs]),
    VerbGroup.regular || VerbGroup.irregular => ctx.rng.pick(Person.values),
  };
  return VerbGroupSortExercise(
    itemId: v.id,
    card: card,
    verb: v,
    person: p,
    feedback: _verbFb(v, p, ctx),
  );
}

/// E16: an error-bank sentence about this verb (and person), noun or phrase.
/// Accusative and Perfekt entries belong to those cards only.
Exercise? spotError(StudyCard? card, ContentItem item, GenContext ctx) {
  final person = switch (card?.facet) {
    FormFacet(:final person) => person,
    _ => null,
  };
  final grammar = switch (card?.facet) {
    AccusativeFacet() => ErrorGrammar.accusative,
    PerfektFacet() => ErrorGrammar.perfekt,
    _ => null,
  };
  final entries = [
    for (final e in ctx.curriculum.errorsForItem(item.id))
      if ((person == null || e.person == null || e.person == person) &&
          e.grammar == grammar)
        e,
  ];
  if (entries.isEmpty) {
    return null;
  }
  final entry = ctx.rng.pick(entries);
  final base = _fb(item, ctx);
  return SpotErrorExercise(
    itemId: item.id,
    card: card,
    entry: entry,
    tokens: [for (final t in tokenSpans(entry.sentence)) t.text],
    feedback: FeedbackInfo(
      speak: entry.corrected,
      ruleText: entry.reason,
      ruleTopicId: base.ruleTopicId,
      mnemonic: base.mnemonic,
      note: entry.correct ? null : 'Correct: ${entry.corrected}',
    ),
  );
}

String _swapWhy(PronounSwap s, GenContext ctx) {
  final noun = s.nounId == null ? null : ctx.curriculum.itemOf<Noun>(s.nounId!);
  final lower = s.answer.toLowerCase();
  if (noun != null && !noun.isPluralOnly && !s.subject.contains(' und ')) {
    if (s.subject.toLowerCase().startsWith('die ') &&
        lower == 'sie' &&
        s.subject.split(' ').length == 2 &&
        noun.lemma != s.subject.split(' ')[1]) {
      return 'Plural → sie (they).';
    }
    return '${noun.article} → $lower, even for things.';
  }
  if (s.pronounId == 'pron-sie-they') {
    return 'Several people or a plural → sie (they).';
  }
  if (s.pronounId == 'pron-wir') {
    return '… und ich → wir.';
  }
  if (s.pronounId == 'pron-ihr') {
    return 'du und … → ihr.';
  }
  return 'A woman → sie, a man → er.';
}

/// E17: replace the subject with a pronoun.
Exercise? pronounSwap(StudyCard? card, ContentItem item, GenContext ctx) {
  if (item is! PronounItem) {
    return null;
  }
  final swaps = ctx.curriculum.pronounSwaps
      .where((s) => s.pronounId == item.id)
      .toList();
  if (swaps.isEmpty) {
    return null;
  }
  final s = ctx.rng.pick(swaps);
  return PronounSwapExercise(
    itemId: item.id,
    card: card,
    swap: s,
    feedback: FeedbackInfo(
      speak: '${s.answer} ${s.rest}',
      ruleText: _swapWhy(s, ctx),
      ruleTopicId: 'pronouns',
      note: 'der → er, die → sie, das → es; plural → sie.',
      mnemonic: ctx.mnemonicFor(item.id),
    ),
  );
}

const _subjectOfPronoun = {
  'pron-ich': Subject.ich,
  'pron-du': Subject.du,
  'pron-er': Subject.er,
  'pron-sie-she': Subject.sieShe,
  'pron-es': Subject.es,
  'pron-wir': Subject.wir,
  'pron-ihr': Subject.ihr,
  'pron-sie-they': Subject.sieThey,
  'pron-sie-formal': Subject.sieFormal,
};

const _meaningOfPronoun = {
  'pron-sie-she': SieMeaning.she,
  'pron-sie-they': SieMeaning.they,
  'pron-sie-formal': SieMeaning.formal,
};

/// E18: which subjects fit this form? (or: which sie is meant?)
Exercise? whoCouldItBe(StudyCard? card, ContentItem item, GenContext ctx) {
  if (item is! PronounItem) {
    return null;
  }
  final meaning = _meaningOfPronoun[item.id];
  final contexts = meaning == null
      ? const <SubjectContext>[]
      : ctx.curriculum.subjectContexts
            .where((c) => c.meaning == meaning)
            .toList();
  if (contexts.isNotEmpty && ctx.rng.nextBool()) {
    final c = ctx.rng.pick(contexts);
    return WhoCouldItBeExercise(
      itemId: item.id,
      card: card,
      context: c,
      feedback: FeedbackInfo(
        speak: c.sentence,
        ruleText:
            'sie + singular verb = she; sie + plural verb = they; '
            'Sie (capital) + plural verb = you (formal).',
        ruleTopicId: 'pronouns',
        mnemonic: ctx.mnemonicFor(item.id),
      ),
    );
  }
  final subject = _subjectOfPronoun[item.id];
  if (subject == null) {
    return null;
  }
  final verbs = [
    for (final v in ctx.curriculum.itemsOfType<Verb>())
      if (!v.meaningOnly && !v.isTransferOnly) v,
  ];
  if (verbs.isEmpty) {
    return null;
  }
  final seen = verbs.where((v) => ctx.seenItemIds.contains(v.id)).toList();
  final v = ctx.rng.pick(seen.isNotEmpty ? seen : verbs);
  final form = v.form(subject.person);
  final subjects = [
    for (final s in Subject.values)
      if (v.accepted(s.person).contains(form)) s.label,
  ];
  return WhoCouldItBeExercise(
    itemId: item.id,
    card: card,
    verb: v,
    form: form,
    feedback: FeedbackInfo(
      speak: form,
      ruleText: '$form (${v.infinitive}) fits: ${subjects.join(', ')}.',
      ruleTopicId: 'pronouns',
      mnemonic: ctx.mnemonicFor(item.id),
    ),
  );
}

const _addressOfPronoun = {
  'pron-du': 'du',
  'pron-ihr': 'ihr',
  'pron-sie-formal': 'Sie',
};

/// E19: a situation → du / ihr / Sie, or a phrase → its other register.
Exercise? register(StudyCard? card, ContentItem item, GenContext ctx) {
  if (item is PronounItem) {
    final answer = _addressOfPronoun[item.id];
    if (answer == null) {
      return null;
    }
    final sits = ctx.curriculum.situations
        .where((s) => s.answer == answer)
        .toList();
    if (sits.isEmpty) {
      return null;
    }
    final s = ctx.rng.pick(sits);
    return RegisterExercise(
      itemId: item.id,
      card: card,
      situation: s,
      feedback: FeedbackInfo(
        speak: s.answer,
        ruleText: s.reason,
        ruleTopicId: 'du_sie',
        mnemonic: ctx.mnemonicFor(item.id),
      ),
    );
  }
  if (item is Phrase && item.pairId != null) {
    final from = ctx.curriculum.itemOf<Phrase>(item.pairId!);
    if (from == null) {
      return null;
    }
    return RegisterExercise(
      itemId: item.id,
      card: card,
      from: from,
      to: item,
      feedback: FeedbackInfo(
        speak: item.german,
        ruleText: '${from.german} ↔ ${item.german}',
        ruleTopicId: 'du_sie',
        mnemonic: ctx.mnemonicFor(item.id),
      ),
    );
  }
  return null;
}

String _label(ContentItem? i) => switch (i) {
  Noun(:final withArticle) => withArticle,
  null => '',
  _ => i.display,
};

/// E20a / E19c: order a sequence.
Exercise? sequenceOrder(StudyCard? card, ContentItem item, GenContext ctx) {
  if (item is! SequenceSet) {
    return null;
  }
  final labels = [
    for (final id in item.orderedItemIds) _label(ctx.curriculum.item(id)),
  ];
  var order = List<int>.generate(labels.length, (i) => i);
  for (var tries = 0; tries < 5; tries++) {
    order = ctx.rng.shuffled(order);
    if (!_isIdentity(order)) {
      break;
    }
  }
  return SequenceOrderExercise(
    itemId: item.id,
    card: card,
    set: item,
    labels: labels,
    shuffled: order,
    feedback: FeedbackInfo(
      ruleText: labels.join(' → '),
      ruleTopicId: item.topicIds.first,
      mnemonic: ctx.mnemonicFor(item.id),
    ),
  );
}

bool _isIdentity(List<int> order) {
  for (var i = 0; i < order.length; i++) {
    if (order[i] != i) {
      return false;
    }
  }
  return true;
}

/// E20b/c for a calendar noun's production card.
Exercise? calendar(StudyCard? card, ContentItem item, GenContext ctx) {
  if (item is! Noun) {
    return null;
  }
  final band = ctx.curriculum.timeBands
      .where((b) => b.itemId == item.id)
      .firstOrNull;
  final base = _fb(item, ctx);
  if (band != null && ctx.rng.nextBool()) {
    final hours = [
      for (var h = 0; h < 24; h++)
        if (band.contains(h)) h,
    ];
    final hour = ctx.rng.pick(hours);
    final minute = ctx.rng.pick([0, 15, 30, 45]);
    return TimeOfDayExercise(
      itemId: item.id,
      card: card,
      hour: hour,
      minute: minute,
      answer: item,
      feedback: FeedbackInfo(
        speak: item.withArticle,
        ruleText: [
          for (final b in ctx.curriculum.timeBands)
            '${b.fromHour.toString().padLeft(2, '0')}–'
                '${b.toHour.toString().padLeft(2, '0')} '
                '${_label(ctx.curriculum.item(b.itemId))}',
        ].join(' · '),
        ruleTopicId: 'calendar',
        mnemonic: base.mnemonic,
      ),
    );
  }
  for (final set in ctx.curriculum.itemsOfType<SequenceSet>()) {
    final i = set.orderedItemIds.indexOf(item.id);
    if (i < 0) {
      continue;
    }
    final prevId =
        set.orderedItemIds[(i - 1 + set.orderedItemIds.length) %
            set.orderedItemIds.length];
    final prev = ctx.curriculum.itemOf<Noun>(prevId);
    if (prev == null) {
      continue;
    }
    return NextInSequenceExercise(
      itemId: item.id,
      card: card,
      previous: prev.lemma,
      answer: item,
      feedback: FeedbackInfo(
        speak: item.withArticle,
        ruleText: '${prev.withArticle} → ${item.withArticle}',
        ruleTopicId: 'calendar',
        mnemonic: base.mnemonic,
      ),
    );
  }
  return null;
}

/// E21: the compass.
Exercise? compass(StudyCard? card, ContentItem item, GenContext ctx) {
  if (item is! Noun) {
    return null;
  }
  final points = [
    for (final id in ctx.curriculum.compassPointIds)
      if (ctx.curriculum.itemOf<Noun>(id) case final Noun n) n,
  ];
  final target = points.indexWhere((n) => n.id == item.id);
  if (points.length != 8 || target < 0) {
    return null;
  }
  return CompassExercise(
    itemId: item.id,
    card: card,
    points: points,
    target: target,
    tap: ctx.rng.nextBool(),
    feedback: FeedbackInfo(
      speak: item.withArticle,
      ruleText: 'All compass directions are der.',
      ruleTopicId: 'compass_weather',
      note: '${item.withArticle} = ${item.english}',
      mnemonic: ctx.mnemonicFor(item.id),
    ),
  );
}

const _formalTokens = {'Sie', 'Ihnen', 'Ihr', 'Ihre'};

/// E22: a lower-cased sentence; tap every word that needs a capital.
Exercise? capitalisation(StudyCard? card, ContentItem item, GenContext ctx) {
  final pool = <({String de, String en})>[
    for (final n in ctx.curriculum.itemsOfType<Noun>())
      if (!n.isTransferOnly)
        for (final e in n.examples) (de: e.de, en: e.en),
    for (final s in ctx.curriculum.sentences)
      if (!s.clozeOnly) (de: s.de, en: s.en),
  ];
  final fair = [
    for (final p in pool)
      if (tokenSpans(p.de)
              .skip(1)
              .every((t) => !_formalTokens.contains(t.text)) &&
          tokenSpans(p.de).length >= 3)
        p,
  ];
  if (fair.isEmpty) {
    return null;
  }
  final s = ctx.rng.pick(fair);
  final words = [for (final t in tokenSpans(s.de)) t.text];
  final capitals = {
    for (var i = 0; i < words.length; i++)
      if (words[i][0] != words[i][0].toLowerCase()) i,
  };
  return CapitalisationExercise(
    itemId: item.id,
    card: card,
    words: words,
    capitals: capitals,
    english: s.en,
    feedback: FeedbackInfo(
      speak: s.de,
      ruleText:
          'Capitalise the first word and every noun (names too): '
          '${[for (final i in capitals) words[i]].join(', ')}.',
      ruleTopicId: 'nouns_basics',
      note: s.de,
      mnemonic: ctx.mnemonicFor(item.id),
    ),
  );
}

/// E23: lesen → das Lesen.
Exercise? nominalise(StudyCard? card, ContentItem item, GenContext ctx) {
  final pool = [
    for (final n in ctx.curriculum.itemsOfType<Noun>())
      if (n.nominalisedFrom != null) n,
  ];
  if (pool.isEmpty) {
    return null;
  }
  final n = item is Noun && item.nominalisedFrom != null
      ? item
      : ctx.rng.pick(pool);
  return NominaliseExercise(
    itemId: item.id,
    card: card,
    source: n.nominalisedFrom!,
    noun: n,
    feedback: FeedbackInfo(
      speak: n.withArticle,
      ruleText:
          'Verbs and adjectives used as nouns are das, with a capital '
          'letter: ${n.nominalisedFrom} → ${n.withArticle}.',
      ruleTopicId: 'gender_das',
      note: '${n.withArticle} = ${n.english}',
      mnemonic: ctx.mnemonicFor(item.id),
    ),
  );
}

/// E24: the male, female and young of an animal.
Exercise? animalFamily(StudyCard? card, ContentItem item, GenContext ctx) {
  final family = ctx.curriculum.familyOf(item.id);
  if (family == null) {
    return null;
  }
  final umbrella = ctx.curriculum.itemOf<Noun>(family.umbrellaId);
  final members = [
    for (final id in family.memberIds)
      if (ctx.curriculum.itemOf<Noun>(id) case final Noun n) n,
  ];
  if (umbrella == null || members.length != 3) {
    return null;
  }
  return AnimalFamilyExercise(
    itemId: item.id,
    card: card,
    umbrella: umbrella,
    members: members,
    feedback: FeedbackInfo(
      speak: members.map((m) => m.withArticle).join(', '),
      ruleText:
          'The young are always das; male and female follow natural '
          'gender.',
      ruleTopicId: 'gender_das',
      mnemonic: ctx.mnemonicFor(item.id),
    ),
  );
}

/// E25: the whole "Ich komme aus …" chunk.
Exercise? countryChunk(StudyCard? card, ContentItem item, GenContext ctx) {
  if (item is! Chunk) {
    return null;
  }
  return CountryChunkExercise(
    itemId: item.id,
    card: card,
    chunk: item,
    feedback: _fb(item, ctx),
  );
}

/// First word lower-cased unless it is a noun (or formal Sie).
String builderTile(String word, int index, GenContext ctx) {
  if (index > 0 || word == 'Sie') {
    return word;
  }
  final isNoun = ctx.curriculum.itemsOfType<Noun>().any((n) => n.lemma == word);
  return isNoun ? word : word.toLowerCase();
}

/// E26: word tiles for a builder sentence (practice only).
Exercise? sentenceBuilder(SentenceEntry s, GenContext ctx) {
  final words = [for (final t in tokenSpans(s.de)) t.text];
  final tiles = [
    for (var i = 0; i < words.length; i++) builderTile(words[i], i, ctx),
  ];
  var order = List<int>.generate(tiles.length, (i) => i);
  for (var tries = 0; tries < 5; tries++) {
    order = ctx.rng.shuffled(order);
    if (!_isIdentity(order)) {
      break;
    }
  }
  return SentenceBuilderExercise(
    itemId: s.verbId ?? s.id,
    sentence: s,
    tiles: [for (final i in order) tiles[i]],
    feedback: FeedbackInfo(
      speak: s.de,
      ruleText: 'The conjugated verb is always element #2 in a statement.',
      ruleTopicId: 'verbs_regular',
      note: s.en,
    ),
  );
}

/// E27: translate a curated sentence (never generated at runtime).
Exercise? translate(
  StudyCard? card,
  ContentItem item,
  GenContext ctx, {
  SentenceEntry? fixed,
}) {
  final person = switch (card?.facet) {
    FormFacet(:final person) => person,
    _ => null,
  };
  List<SentenceEntry> pool;
  if (fixed != null) {
    pool = [fixed];
  } else if (item is Verb) {
    pool = [
      for (final s in ctx.curriculum.sentencesForVerb(item.id))
        if (!s.clozeOnly && (person == null || s.person == person)) s,
    ];
  } else if (item is Noun) {
    pool = ctx.curriculum.sentencesForNoun(item.id);
  } else {
    pool = const [];
  }
  if (pool.isEmpty) {
    return null;
  }
  final s = ctx.rng.pick(pool);
  final verb = s.verbId == null ? null : ctx.curriculum.itemOf<Verb>(s.verbId!);
  return TranslateSentenceExercise(
    itemId: item.id,
    card: card,
    sentence: s,
    verb: verb,
    feedback: FeedbackInfo(
      speak: s.de,
      ruleText: verb == null || s.person == null
          ? null
          : explainForm(verb, s.person!),
      ruleTopicId: verb == null ? null : ctx.curriculum.primaryTopic(verb)?.id,
      mnemonic: ctx.mnemonicFor(item.id),
    ),
  );
}

/// E28: [item] as a direct object in one of its accusative sentences: a
/// noun's article, or the pronoun itself ([fixed] picks the sentence, for
/// topic extras).
Exercise? accusative(
  StudyCard? card,
  ContentItem item,
  GenContext ctx, {
  bool choice = false,
  CaseSentence? fixed,
}) {
  if (item is! Noun && item is! PronounItem) {
    return null;
  }
  final sentences = ctx.curriculum.caseSentencesFor(item.id);
  if (fixed == null && sentences.isEmpty) {
    return null;
  }
  final s = fixed ?? ctx.rng.pick<CaseSentence>(sentences);
  final base = _fb(item, ctx);
  FeedbackInfo feedback(String rule) => FeedbackInfo(
    speak: s.de,
    example: ExampleSentence(de: s.de, en: s.en),
    ruleText: rule,
    ruleTopicId: accusativeTopicId,
    mnemonic: base.mnemonic,
  );
  if (item is PronounItem) {
    // The object form, the subject form, and other object pronouns up to
    // three, in alphabetical order so the position gives nothing away.
    final others = ctx.rng.shuffled([
      for (final p in ctx.curriculum.itemsOfType<PronounItem>())
        if (p.accusative case final a? when a != s.gap && a != item.pronoun) a,
    ]);
    final options = {s.gap, item.pronoun, ...others}.take(3).toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return AccusativePronounExercise(
      itemId: item.id,
      card: card,
      sentence: s,
      pronoun: item,
      choice: choice,
      options: options,
      feedback: feedback(pronounAccusativeRule(item)),
    );
  }
  final noun = item as Noun;
  if (s.kind == null) {
    return null;
  }
  return AccusativeExercise(
    itemId: noun.id,
    card: card,
    sentence: s,
    noun: noun,
    choice: choice,
    feedback: feedback(accusativeRule(noun, s.kind!)),
  );
}

/// E29: [item] in the Perfekt for a random person ([person] fixes it).
/// The auxiliaries come from the course's own haben and sein tables.
Exercise? perfekt(
  StudyCard? card,
  ContentItem item,
  GenContext ctx, {
  bool choice = false,
  Person? person,
}) {
  if (item is! Verb || item.principalParts == null) {
    return null;
  }
  final haben = ctx.curriculum.itemOf<Verb>('verb-haben');
  final sein = ctx.curriculum.itemOf<Verb>('verb-sein');
  if (haben == null || sein == null) {
    return null;
  }
  final p = person ?? ctx.rng.pick<Person>(Person.values);
  final e = PerfektExercise(
    itemId: item.id,
    card: card,
    verb: item,
    person: p,
    haben: haben.form(p),
    sein: sein.form(p),
    choice: choice,
  );
  final base = _fb(item, ctx);
  return e.withFeedback(
    FeedbackInfo(
      speak: e.answerPhrase,
      ruleText: choice
          ? auxiliaryRule(item)
          : '${auxiliaryRule(item)} ${participleRule(item)}',
      ruleTopicId: perfektTopicId,
      mnemonic: base.mnemonic,
    ),
  );
}
