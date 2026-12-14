import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/l10n/strings.dart';

void main() {
  group('plurals', () {
    for (final (name, actual, expected) in [
      ('libraryCount(1)', S.libraryCount(1), '1 entry'),
      ('libraryCount(0)', S.libraryCount(0), '0 entries'),
      ('libraryCount(392)', S.libraryCount(392), '392 entries'),
      ('plural(1, card)', S.plural(1, 'card'), 'card'),
      ('plural(2, card)', S.plural(2, 'card'), 'cards'),
      ('planReviews(1)', S.planReviews(1), '1 review today.'),
      ('planBoth(3, 5)', S.planBoth(3, 5), '3 reviews and 5 new.'),
      ('minutes(1)', S.minutes(1), 'About 1 minute.'),
      ('minutes(6)', S.minutes(6), 'About 6 minutes.'),
      ('durationSpoken(0, 9)', S.durationSpoken(0, 9), '9 seconds'),
      ('durationSpoken(1, 22)', S.durationSpoken(1, 22), '1 minute 22 seconds'),
      ('durationSpoken(2, 0)', S.durationSpoken(2, 0), '2 minutes'),
      ('durationSpoken(0, 1)', S.durationSpoken(0, 1), '1 second'),
      (
        'finishedStats(1, 1, 1)',
        S.finishedStats(1, 1, 1),
        '1 answer, 1 right the first time. 1 minute.',
      ),
      (
        'tomorrow(1, 1)',
        S.tomorrow(1, 1),
        'Tomorrow: about 1 review, 1 minute.',
      ),
      (
        'practiseSlipping(1)',
        S.practiseSlipping(1),
        'Practise 1 slipping word',
      ),
      ('practiseThese(1)', S.practiseThese(1), 'Practise this one'),
    ]) {
      test('Given $name, then "$expected"', () {
        expect(actual, expected);
      });
    }
  });

  group('lineNew', () {
    test('Given a topic, then the count and the topic', () {
      expect(
        S.lineNew(5, 'Which nouns are die'),
        '5 new · Which nouns are die',
      );
    });

    test('Given no topic, then the count alone', () {
      expect(S.lineNew(5, null), '5 new');
    });
  });

  group('Today copy has no flame, league or guilt wording', () {
    final copy = [
      S.planBoth(2, 3),
      S.continuing(1, 2),
      S.paceLine(4),
      S.paceLong,
      S.recallHigh(8),
      S.recallLow(3),
      S.firstRunExplainer,
      S.finishedHero,
      S.lateNote,
      S.weekOfTarget(1, 5),
      S.weekGoalReached(5),
      S.weekFresh,
      S.settingsWeeklyTargetSub,
      S.welcomeBack,
      S.overloadedSub,
    ].join(' ').toLowerCase();

    for (final word in [
      'flame',
      'league',
      'heart',
      'gem',
      "don't break",
      'you missed',
      'lose',
      'lost',
    ]) {
      test('Given the Today copy, then it never says "$word"', () {
        expect(copy, isNot(contains(word)));
      });
    }
  });
}
