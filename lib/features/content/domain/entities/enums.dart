/// Grammatical gender. The article strings are the only German literals the
/// domain knows (§8.1).
enum Gender {
  masculine,
  feminine,
  neuter;

  String get article => switch (this) {
    Gender.masculine => 'der',
    Gender.feminine => 'die',
    Gender.neuter => 'das',
  };

  /// Third-person pronoun that replaces a noun of this gender.
  String get pronoun => switch (this) {
    Gender.masculine => 'er',
    Gender.feminine => 'sie',
    Gender.neuter => 'es',
  };

  static Gender? fromArticle(String article) =>
      switch (article.trim().toLowerCase()) {
        'der' => Gender.masculine,
        'die' => Gender.feminine,
        'das' => Gender.neuter,
        _ => null,
      };
}

/// The article family of a noun phrase: der/den, ein/einen, kein/keinen.
/// With [Gender], these forms are the domain's only German literals (§8.1).
enum ArticleKind {
  definite,
  indefinite,
  negative;

  /// The subject form; [gender] null means plural. Null when the kind has
  /// no plural form (indefinite).
  String? nominative(Gender? gender) => switch ((this, gender)) {
    (ArticleKind.definite, final Gender g) => g.article,
    (ArticleKind.definite, null) => 'die',
    (ArticleKind.indefinite, Gender.feminine) => 'eine',
    (ArticleKind.indefinite, null) => null,
    (ArticleKind.indefinite, _) => 'ein',
    (ArticleKind.negative, Gender.feminine || null) => 'keine',
    (ArticleKind.negative, _) => 'kein',
  };

  /// The direct-object form: only the masculine changes (der → den,
  /// ein → einen, kein → keinen).
  String? accusative(Gender? gender) => gender != Gender.masculine
      ? nominative(gender)
      : switch (this) {
          ArticleKind.definite => 'den',
          ArticleKind.indefinite => 'einen',
          ArticleKind.negative => 'keinen',
        };

  /// Every form of this kind, nominative masculine first, then accusative
  /// masculine: the options of an article choice.
  List<String> get forms => switch (this) {
    ArticleKind.definite => const ['der', 'den', 'die', 'das'],
    ArticleKind.indefinite => const ['ein', 'einen', 'eine'],
    ArticleKind.negative => const ['kein', 'keinen', 'keine'],
  };

  static ArticleKind? ofForm(String form) {
    final f = form.trim().toLowerCase();
    for (final k in values) {
      if (k.forms.contains(f)) {
        return k;
      }
    }
    return null;
  }
}

enum NounNumber { both, singularOnly, pluralOnly }

enum PluralPattern {
  e,
  umlautE,
  er,
  umlautEr,
  en,
  nen,
  s,
  none,
  umlautOnly,
  irregular,
  notApplicable;

  /// The chip shown after a plural answer (§5 E05).
  String get chip => switch (this) {
    PluralPattern.e => '-e',
    PluralPattern.umlautE => '¨-e',
    PluralPattern.er => '-er',
    PluralPattern.umlautEr => '¨-er',
    PluralPattern.en => '-(e)n',
    PluralPattern.nen => '-nen',
    PluralPattern.s => '-s',
    PluralPattern.none => '–',
    PluralPattern.umlautOnly => '¨',
    PluralPattern.irregular => 'irregular',
    PluralPattern.notApplicable => '',
  };

  String get description => switch (this) {
    PluralPattern.e => 'adds -e',
    PluralPattern.umlautE => 'umlaut + -e',
    PluralPattern.er => 'adds -er',
    PluralPattern.umlautEr => 'umlaut + -er',
    PluralPattern.en => 'adds -n or -en',
    PluralPattern.nen => '-in → -innen',
    PluralPattern.s => 'adds -s',
    PluralPattern.none => 'no change',
    PluralPattern.umlautOnly => 'umlaut only',
    PluralPattern.irregular => 'irregular',
    PluralPattern.notApplicable => '',
  };
}

enum Person {
  ich,
  du,
  erSieEs,
  wir,
  ihr,
  sieSie;

  String get label => switch (this) {
    Person.ich => 'ich',
    Person.du => 'du',
    Person.erSieEs => 'er/sie/es',
    Person.wir => 'wir',
    Person.ihr => 'ihr',
    Person.sieSie => 'sie/Sie',
  };

  /// The pronoun used when a single subject is shown (E14 prompt).
  String get shortPronoun => switch (this) {
    Person.ich => 'ich',
    Person.du => 'du',
    Person.erSieEs => 'er',
    Person.wir => 'wir',
    Person.ihr => 'ihr',
    Person.sieSie => 'sie',
  };

  /// Every pronoun a learner may type in front of this form.
  List<String> get pronouns => switch (this) {
    Person.ich => const ['ich'],
    Person.du => const ['du'],
    Person.erSieEs => const ['er', 'sie', 'es'],
    Person.wir => const ['wir'],
    Person.ihr => const ['ihr'],
    Person.sieSie => const ['sie', 'Sie'],
  };
}

enum VerbGroup {
  regular,
  sibilantStem,
  dentalStem,
  elnStem,
  aToAe,
  eToI,
  eToIe,
  irregular;

  /// Button label in the verb group sort (E15).
  String get label => switch (this) {
    VerbGroup.regular => 'Regular',
    VerbGroup.sibilantStem => 'Stem ends in -s/-ß/-z',
    VerbGroup.dentalStem => 'Stem ends in -t/-d/consonant+n',
    VerbGroup.elnStem => '-eln verb',
    VerbGroup.aToAe => 'a → ä',
    VerbGroup.eToI => 'e → i',
    VerbGroup.eToIe => 'e → ie',
    VerbGroup.irregular => 'Irregular',
  };

  /// One-line rule used in feedback.
  String get rule => switch (this) {
    VerbGroup.regular => 'Regular: stem + -e, -st, -t, -en, -t, -en.',
    VerbGroup.sibilantStem =>
      'Stem ends in -s/-ß/-z: du adds only -t, so du = er form.',
    VerbGroup.dentalStem =>
      'Stem ends in -t/-d or consonant + n: add -e- in du, er/sie/es and ihr.',
    VerbGroup.elnStem =>
      '-eln verb: ich …le (ich bummle); wir/sie/Sie take just -n.',
    VerbGroup.aToAe => 'a → ä (au → äu) in du and er/sie/es only.',
    VerbGroup.eToI => 'e → i in du and er/sie/es only.',
    VerbGroup.eToIe => 'e → ie in du and er/sie/es only.',
    VerbGroup.irregular => 'Irregular: learn the table by heart.',
  };

  bool get changesVowel =>
      this == VerbGroup.aToAe ||
      this == VerbGroup.eToI ||
      this == VerbGroup.eToIe;
}

enum Register { informal, formal, neutral }

enum WordPos { adjective, adverb, number, pronoun, function, interjection }

enum Reliability {
  always,
  almostAlways,
  usually,
  tendency;

  String get label => switch (this) {
    Reliability.always => 'always',
    Reliability.almostAlways => 'almost always',
    Reliability.usually => 'usually',
    Reliability.tendency => 'tendency',
  };
}

enum VowelLength { long, short }

enum SoundPosition {
  any,
  wordFinal,
  wordInitial,
  syllableInitial,
  afterBackVowel,
  afterFrontVowel,
}
