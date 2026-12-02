import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/content/domain/entities/user_card.dart';

import '../../helpers/content_fixture.dart';

const zug = UserNounDraft(
  gender: Gender.masculine,
  pluralOnly: false,
  singular: 'der Zug',
  plural: 'die Züge',
  english: 'train',
  exampleDe: 'Der Zug ist spät.',
  exampleEn: 'The train is late.',
);

const milch = UserNounDraft(
  gender: Gender.feminine,
  pluralOnly: false,
  singular: 'Milch',
  plural: '',
  english: 'milk',
);

const kosten = UserNounDraft(
  gender: null,
  pluralOnly: true,
  singular: 'Kosten',
  plural: '',
  english: 'costs',
);

void main() {
  late Curriculum c;
  setUpAll(() async => c = await loadRealCurriculum());

  group('noun draft', () {
    test('Given "der Zug / die Züge", then it is valid', () {
      expect(zug.validate(c), isEmpty);
    });

    test('Given "der Zug / die Züge", when converted, then the article is '
        'stripped and the plural pattern is derived', () {
      final n = zug.toItem('user-1');
      expect(n.lemma, 'Zug');
      expect(n.plural, 'Züge');
      expect(n.pluralPattern, PluralPattern.umlautE);
    });

    test('Given a singular and a plural, when converted, then the plural is '
        'practised', () {
      final n = zug.toItem('user-1');
      expect((n.number, n.practisePlural), (NounNumber.both, true));
    });

    test('Given a draft, when converted, then it is a user-made card in My '
        'cards with its example', () {
      final n = zug.toItem('user-1');
      expect(n.topicIds, [myCardsTopicId]);
      expect(n.userMade, isTrue);
      expect(n.examples.single.de, 'Der Zug ist spät.');
    });

    test('Given no plural, when converted, then it is singular only and the '
        'plural is not practised', () {
      final n = milch.toItem('u');
      expect((n.number, n.practisePlural), (NounNumber.singularOnly, false));
    });

    test('Given a plural-only noun without a gender, then it is valid', () {
      expect(kosten.validate(c), isEmpty);
    });

    test('Given a plural-only noun, when converted, then its article is '
        'die', () {
      final n = kosten.toItem('u');
      expect((n.isPluralOnly, n.article), (true, 'die'));
    });

    group('validation', () {
      const bad = UserNounDraft(
        gender: null,
        pluralOnly: false,
        singular: 'zug',
        plural: 'züge',
        english: ' ',
        exampleDe: 'Der Zug ist spät.',
      );

      test('Given several mistakes, then every wrong field is named', () {
        expect(
          bad.validate(c).keys,
          containsAll(['gender', 'singular', 'plural', 'english']),
        );
      });

      test('Given a lowercase noun, then it asks for a capital', () {
        expect(bad.validate(c)['singular'], contains('capital'));
      });

      test('Given only the German example, then it asks for both', () {
        expect(bad.validate(c)['exampleEn'], contains('both'));
      });

      test('Given an empty noun, then it asks for the noun', () {
        const empty = UserNounDraft(
          gender: Gender.masculine,
          pluralOnly: false,
          singular: '  ',
          plural: '',
          english: 'x',
        );
        expect(empty.validate(c)['singular'], 'Type the noun.');
      });
    });

    group('duplicates', () {
      const kind = UserNounDraft(
        gender: Gender.neuter,
        pluralOnly: false,
        singular: 'Kind',
        plural: 'Kinder',
        english: 'child',
      );

      test('Given a noun already in the course, then it is refused', () {
        expect(kind.validate(c)['singular'], contains('das Kind'));
      });

      test('Given the card being edited, then it is not a duplicate', () {
        expect(kind.validate(c, editingId: 'noun-kind'), isEmpty);
      });
    });
  });

  group('free card draft', () {
    test('Given an empty front and back, then both are required', () {
      expect(const UserFreeDraft(front: '', back: '').validate(c).keys, [
        'front',
        'back',
      ]);
    });

    test('Given a front and back, when converted, then they are kept', () {
      final f = const UserFreeDraft(
        front: 'Wie spät ist es?',
        back: 'What time is it?',
      ).toItem('u');
      expect((f.front, f.back), ('Wie spät ist es?', 'What time is it?'));
    });
  });
}
