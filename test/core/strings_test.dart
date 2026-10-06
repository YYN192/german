import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/l10n/strings.dart';

void main() {
  test('Given a count of 1, then the noun is singular; given 0 or more '
      'than 1, then it is plural', () {
    expect(S.libraryCount(1), '1 entry');
    expect(S.libraryCount(0), '0 entries');
    expect(S.libraryCount(392), '392 entries');
    expect(S.plural(1, 'card'), 'card');
    expect(S.plural(2, 'card'), 'cards');
    expect(S.planReviews(1), '1 review today.');
    expect(S.planBoth(3, 5), '3 reviews and 5 new.');
    expect(S.minutes(1), 'About 1 minute.');
    expect(S.minutes(6), 'About 6 minutes.');
    expect(
      S.finishedStats(1, 1, 1),
      '1 answer, 1 right the first time. 1 minute.',
    );
    expect(S.tomorrow(1, 1), 'Tomorrow: about 1 review, 1 minute.');
    expect(S.practiseSlipping(1), 'Practise 1 slipping word');
    expect(S.practiseThese(1), 'Practise this one');
    expect(S.lineNew(5, 'Which nouns are die'), '5 new · Which nouns are die');
    expect(S.lineNew(5, null), '5 new');
  });

  test('Given the Today copy, then no streak, flame or guilt wording', () {
    const words = [
      'streak',
      'flame',
      'xp',
      'league',
      'heart',
      'gem',
      "don't break",
      'you missed',
      'lose',
      'lost',
    ];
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
    for (final w in words) {
      expect(copy, isNot(contains(w)), reason: w);
    }
  });
}
