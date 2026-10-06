/// The exercise catalogue (§5). The `code` is logged with every attempt.
enum ExerciseType {
  flashcard('E01', 'Flashcard'),
  meaningChoice('E02', 'Multiple choice'),
  typedProduction('E03', 'Typed production'),
  article('E04', 'Article sprint'),
  plural('E05', 'Plural forge'),
  numberCheck('E05b', 'Number check'),
  genderRule('E06', 'Gender-rule detective'),
  cloze('E07', 'Cloze in context'),
  dictation('E08', 'Dictation'),
  spellingDictation('E08b', 'Spelling dictation'),
  letterName('E09', 'Letter names'),
  soundRule('E10', 'Sound-rule quiz'),
  vowelLength('E10b', 'Long or short?'),
  minimalPair('E11', 'Minimal pairs'),
  sayIt('E12', 'Say it'),
  conjugationGrid('E13', 'Conjugation grid'),
  quickConjugate('E14', 'Quick conjugate'),
  verbGroupSort('E15', 'Verb group sort'),
  spotError('E16', 'Spot the error'),
  pronounSwap('E17', 'Pronoun swap'),
  whoCouldItBe('E18', 'Who could it be?'),
  register('E19', 'du or Sie?'),
  sequence('E20', 'Sequences & time'),
  compass('E21', 'Compass'),
  capitalisation('E22', 'Capitalisation fix'),
  nominalise('E23', 'Nominalise'),
  animalFamily('E24', 'Animal families'),
  countryChunk('E25', 'Country chunks'),
  sentenceBuilder('E26', 'Sentence builder'),
  translate('E27', 'Translate the sentence'),
  accusative('E28', 'Accusative (den, einen, mich)'),
  perfekt('E29', 'Perfekt');

  const ExerciseType(this.code, this.title);

  final String code;
  final String title;

  static ExerciseType? fromCode(String code) {
    for (final t in values) {
      if (t.code == code) {
        return t;
      }
    }
    return null;
  }

  /// Human name for a guide's "What you'll practise" card.
  static String describe(String code) => fromCode(code)?.title ?? code;
}
