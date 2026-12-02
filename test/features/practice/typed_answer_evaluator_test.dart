import 'package:flutter_test/flutter_test.dart' hide Evaluation;
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/practice/domain/entities/evaluation.dart';
import 'package:stufe/features/practice/domain/evaluators/typed_answer_evaluator.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

import '../../helpers/content_fixture.dart';

const normal = TypingStrictness.normal;
const strict = TypingStrictness.strict;
const lenient = TypingStrictness.lenient;

Matcher _almost(String reason) =>
    isA<Almost>().having((e) => e.reason, 'reason', reason);

Matcher _wrong(String reason) =>
    isA<Wrong>().having((e) => e.reason, 'reason', reason);

Matcher _wrongRated(Rating rating) =>
    isA<Wrong>().having((e) => e.defaultRating, 'rating', rating);

void main() {
  late Curriculum c;
  late Noun kind;
  late Noun elefant;
  late Noun buch;
  late Noun lehrer;

  setUpAll(() async {
    c = await loadRealCurriculum();
    kind = c.itemOf<Noun>('noun-kind')!;
    elefant = c.itemOf<Noun>('noun-elefant')!;
    buch = c.itemOf<Noun>('noun-buch')!;
    lehrer = c.itemOf<Noun>('noun-lehrer')!;
  });

  group('normalisation', () {
    test('Given extra spaces and trailing punctuation, then still correct', () {
      expect(
        evaluateWord('  gut. ', ['gut'], strictness: normal),
        isA<Correct>(),
      );
    });

    test('Given a decomposed ü (u + U+0308), then it is composed (NFC)', () {
      expect(evaluateWord('Tür', ['Tür'], strictness: normal), isA<Correct>());
    });

    test('Given ’ instead of \', then they are treated the same', () {
      final e = evaluateSentence(
        'Wie geht’s?',
        const SentenceTarget(accepted: ['Wie geht es dir?', "Wie geht's?"]),
        strictness: normal,
      );
      expect(e, isA<Correct>());
    });
  });

  group('umlaut transliteration', () {
    test('Given ae for ä, then almost with a note naming ä', () {
      expect(
        evaluateWord('Kaese', ['Käse'], strictness: normal),
        isA<Almost>().having((e) => e.reason, 'reason', contains('ä')),
      );
    });

    test('Given ae for ä, then it is rated Hard', () {
      expect(
        evaluateWord('Kaese', ['Käse'], strictness: normal).defaultRating,
        Rating.hard,
      );
    });

    test('Given ss for ß, then almost', () {
      expect(
        evaluateWord('heiss', ['heiß'], strictness: normal),
        isA<Almost>(),
      );
    });

    test('Given strict mode, then a transliteration is wrong', () {
      expect(evaluateWord('Kaese', ['Käse'], strictness: strict), isA<Wrong>());
    });
  });

  group('capitalisation', () {
    test('Given a noun typed lowercase, then almost with the noun note', () {
      final e = evaluateWord(
        'elefant',
        ['Elefant'],
        strictness: normal,
        caseMode: CaseMode.nounCapital,
      );
      expect(e, _almost(GradingText.nounCapital));
    });

    test('Given a non-noun, then case is ignored', () {
      expect(evaluateWord('GUT', ['gut'], strictness: normal), isA<Correct>());
    });

    test('Given formal Sie typed as sie, then it is wrong', () {
      final e = evaluateWord(
        'sie',
        ['Sie'],
        strictness: normal,
        caseMode: CaseMode.exact,
      );
      expect(e, _wrong(GradingText.formalSie));
    });

    test('Given a sentence with sie for formal Sie, then wrong', () {
      final e = evaluateSentence(
        'Wie heißen sie?',
        const SentenceTarget(accepted: ['Wie heißen Sie?']),
        strictness: normal,
      );
      expect(e, _wrong(GradingText.formalSie));
    });

    test(
      'Given a lowercase first word, then the sentence is still correct',
      () {
        final e = evaluateSentence(
          'ich lerne Deutsch',
          const SentenceTarget(accepted: ['Ich lerne Deutsch.']),
          strictness: normal,
        );
        expect(e, isA<Correct>());
      },
    );

    test('Given a lowercase noun in a sentence, then almost', () {
      final e = evaluateSentence(
        'Ich lerne deutsch.',
        const SentenceTarget(accepted: ['Ich lerne Deutsch.']),
        strictness: normal,
      );
      expect(e, _almost(GradingText.nounCapital));
    });
  });

  group('typos', () {
    test('Given one wrong letter in a word longer than 4, then almost', () {
      final e = evaluateWord(
        'Elefent',
        ['Elefant'],
        strictness: normal,
        caseMode: CaseMode.nounCapital,
      );
      expect(e, _almost(GradingText.typo));
    });

    test('Given a swapped pair of letters, then almost (Damerau)', () {
      expect(
        evaluateWord('zsuammen', ['zusammen'], strictness: normal),
        isA<Almost>(),
      );
    });

    test('Given a typo in a word of 4 letters or fewer, then wrong', () {
      expect(
        evaluateWord(
          'Kidn',
          ['Kind'],
          strictness: normal,
          caseMode: CaseMode.nounCapital,
        ),
        isA<Wrong>(),
      );
    });

    test('Given two typos on an 8+ letter word, then normal mode says '
        'wrong', () {
      expect(
        evaluateWord('zusamnem', ['zusammen'], strictness: normal),
        isA<Wrong>(),
      );
    });

    test('Given two typos on an 8+ letter word, then lenient mode says '
        'almost', () {
      expect(
        evaluateWord('zusamnem', ['zusammen'], strictness: lenient),
        isA<Almost>(),
      );
    });

    test('Given strict mode, then no typo is forgiven', () {
      expect(
        evaluateWord('zusamen', ['zusammen'], strictness: strict),
        isA<Wrong>(),
      );
    });
  });

  group('article errors are never "almost"', () {
    Evaluation derKind() =>
        evaluateNounWithArticle('der Kind', kind, strictness: normal);

    test('Given the right noun with the wrong article, then Not quite, '
        'rated Hard', () {
      expect(derKind(), _wrongRated(Rating.hard));
    });

    test('Given the wrong article, then the gender card is brought '
        'forward', () {
      expect(derKind().bringForward, [const GenderFacet()]);
    });

    test('Given the wrong article, then the expected answer is shown', () {
      expect(derKind().expected, 'das Kind');
    });

    test('Given no article, then Not quite and rated Hard', () {
      expect(
        evaluateNounWithArticle('Kind', kind, strictness: normal),
        _wrongRated(Rating.hard),
      );
    });

    test('Given a wrong article and a typo, then still not almost', () {
      final e = evaluateNounWithArticle(
        'die Elefent',
        elefant,
        strictness: normal,
      );
      expect(e, isA<Wrong>());
    });

    test('Given the right article and a lowercase noun, then almost '
        'showing the capital', () {
      expect(
        evaluateNounWithArticle('das kind', kind, strictness: normal),
        isA<Almost>().having((e) => e.expected, 'expected', 'das Kind'),
      );
    });

    test('Given the right article and a typo in a long noun, then almost', () {
      expect(
        evaluateNounWithArticle('der Elefent', elefant, strictness: normal),
        isA<Almost>(),
      );
    });

    test('Given the wrong noun, then wrong and rated Again', () {
      expect(
        evaluateNounWithArticle('das Bild', kind, strictness: normal),
        _wrongRated(Rating.again),
      );
    });

    test('Given a plural-only noun, then its article is die', () {
      final eltern = c.itemOf<Noun>('noun-eltern')!;
      expect(
        evaluateNounWithArticle('die Eltern', eltern, strictness: normal),
        isA<Correct>(),
      );
    });
  });

  group('plural', () {
    for (final answer in ['Bücher', 'die Bücher']) {
      test('Given "$answer", then correct', () {
        expect(
          evaluatePlural(answer, buch, strictness: normal),
          isA<Correct>(),
        );
      });
    }

    test('Given another article, then wrong', () {
      expect(
        evaluatePlural('das Bücher', buch, strictness: normal),
        isA<Wrong>(),
      );
    });

    test('Given a missing umlaut, then wrong (strict on the umlaut)', () {
      expect(evaluatePlural('Bucher', buch, strictness: normal), isA<Wrong>());
    });

    test('Given ue for ü, then almost', () {
      expect(
        evaluatePlural('Buecher', buch, strictness: normal),
        isA<Almost>(),
      );
    });

    test('Given an added ending on a "no change" plural, then wrong', () {
      expect(
        evaluatePlural('Lehrern', lehrer, strictness: normal),
        isA<Wrong>(),
      );
    });

    for (final answer in ['Säue', 'Sauen']) {
      test('Given "$answer" for die Sau, then it is accepted', () {
        final sau = c.itemOf<Noun>('noun-sau')!;
        expect(evaluatePlural(answer, sau, strictness: normal), isA<Correct>());
      });
    }
  });

  group('verb forms', () {
    late Verb lesen;
    late Verb fahren;
    late Verb bilden;
    late Verb backen;

    setUp(() {
      lesen = c.itemOf<Verb>('verb-lesen')!;
      fahren = c.itemOf<Verb>('verb-fahren')!;
      bilden = c.itemOf<Verb>('verb-bilden')!;
      backen = c.itemOf<Verb>('verb-backen')!;
    });

    for (final answer in ['liest', 'du liest']) {
      test('Given "$answer" for du lesen, then correct', () {
        expect(
          evaluateVerbForm(answer, lesen, Person.du, strictness: normal),
          isA<Correct>(),
        );
      });
    }

    test('Given a missing vowel change, then wrong (not a typo)', () {
      expect(
        evaluateVerbForm('fahrst', fahren, Person.du, strictness: normal),
        isA<Wrong>(),
      );
    });

    for (final (answer, person) in [
      ('bildst', Person.du),
      ('bildt', Person.ihr),
    ]) {
      test('Given "$answer" for $person, one letter off, then wrong (not a '
          'typo)', () {
        expect(
          evaluateVerbForm(answer, bilden, person, strictness: normal),
          isA<Wrong>(),
        );
      });
    }

    test('Given ae for ä in a verb form, then almost', () {
      expect(
        evaluateVerbForm('faehrst', fahren, Person.du, strictness: normal),
        isA<Almost>(),
      );
    });

    for (final answer in ['bäckst', 'backst']) {
      test('Given "$answer" for du backen, then it is accepted', () {
        expect(
          evaluateVerbForm(answer, backen, Person.du, strictness: normal),
          isA<Correct>(),
        );
      });
    }
  });

  group('sentences', () {
    SentenceTarget target(String id) {
      final s = c.sentences.firstWhere((s) => s.id == id);
      return SentenceTarget(
        accepted: s.allAccepted,
        almost: [for (final a in s.almost) (text: a.text, reason: a.reason)],
        mistakes: [
          for (final m in s.mistakes) (text: m.text, reason: m.reason),
        ],
        verb: s.verbId == null ? null : c.itemOf<Verb>(s.verbId!),
      );
    }

    test('Given an accepted alternative word order, then correct', () {
      expect(
        evaluateSentence(
          'Im Park spielen wir.',
          target('sent-04'),
          strictness: normal,
        ),
        isA<Correct>(),
      );
    });

    test('Given an accepted alternative form, then correct', () {
      expect(
        evaluateSentence(
          'Du backst Kuchen.',
          target('sent-25'),
          strictness: normal,
        ),
        isA<Correct>(),
      );
    });

    test('Given a known word-order mistake, then wrong with its specific '
        'reason', () {
      expect(
        evaluateSentence(
          'Montag ist heute.',
          target('sent-45'),
          strictness: normal,
        ),
        isA<Wrong>().having(
          (e) => e.reason,
          'reason',
          contains('Heute ist Montag'),
        ),
      );
    });

    test('Given a known wrong-verb mistake, then its reason names the right '
        'verb', () {
      expect(
        evaluateSentence(
          'Er fährt nach Berlin.',
          target('sent-13'),
          strictness: normal,
        ).reason,
        contains('reisen'),
      );
    });

    test('Given an "almost" alternative, then almost with its reason', () {
      final e = evaluateSentence(
        'Ich sammele Bilder.',
        target('sent-16'),
        strictness: normal,
      );
      expect(
        e,
        isA<Almost>().having((e) => e.reason, 'reason', contains('sammle')),
      );
    });

    test('Given a wrong verb ending, then wrong naming the verb ending', () {
      final e = evaluateSentence(
        'Du wohnt in Sofia.',
        target('sent-02'),
        strictness: normal,
      );
      expect(e, _wrong(GradingText.verbEnding('wohnst')));
    });

    test('Given the right words in the wrong order, then word order', () {
      final e = evaluateSentence(
        'Ich Deutsch lerne.',
        target('sent-01'),
        strictness: normal,
      );
      expect(e.reason, GradingText.wordOrder);
    });

    test('Given a wrong article, then the article is named', () {
      final e = evaluateSentence(
        'Der Kind schläft.',
        target('sent-07'),
        strictness: normal,
      );
      expect(e, _wrong(GradingText.articleToken('Das Kind')));
    });

    test('Given a one-letter typo in a long non-verb word, then almost', () {
      final e = evaluateSentence(
        'Der Elefent ist sehr groß.',
        target('sent-48'),
        strictness: normal,
      );
      expect(e, isA<Almost>());
    });
  });
}
