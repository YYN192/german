import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/bootstrap.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/features/backup/domain/usecases/backup_usecases.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/content/domain/entities/user_card.dart';
import 'package:stufe/features/content/domain/repositories/user_items_repository.dart';
import 'package:stufe/features/content/domain/usecases/user_card_usecases.dart';
import 'package:stufe/features/practice/domain/services/session_builder.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';

import '../../helpers/content_fixture.dart';
import '../../helpers/fakes.dart';
import '../../helpers/session_driver.dart';

const zug = UserNounDraft(
  gender: Gender.masculine,
  pluralOnly: false,
  singular: 'der Zug',
  plural: 'die Züge',
  english: 'train',
  exampleDe: 'Der Zug ist spät.',
  exampleEn: 'The train is late.',
);

void main() {
  group('draft', () {
    late Curriculum c;
    setUpAll(() async => c = await loadRealCurriculum());

    test('Given "der Zug / die Züge", then the article is stripped, the '
        'plural pattern is derived and the plural is practised', () {
      expect(zug.validate(c), isEmpty);
      final n = zug.toItem('user-1');
      expect(n.lemma, 'Zug');
      expect(n.plural, 'Züge');
      expect(n.pluralPattern, PluralPattern.umlautE);
      expect(n.number, NounNumber.both);
      expect(n.practisePlural, isTrue);
      expect(n.topicIds, [myCardsTopicId]);
      expect(n.userMade, isTrue);
      expect(n.examples.single.de, 'Der Zug ist spät.');
    });

    test('Given no plural, then singular only; plural only has no gender', () {
      const noPlural = UserNounDraft(
        gender: Gender.feminine,
        pluralOnly: false,
        singular: 'Milch',
        plural: '',
        english: 'milk',
      );
      expect(noPlural.toItem('u').number, NounNumber.singularOnly);
      expect(noPlural.toItem('u').practisePlural, isFalse);
      const kosten = UserNounDraft(
        gender: null,
        pluralOnly: true,
        singular: 'Kosten',
        plural: '',
        english: 'costs',
      );
      expect(kosten.validate(c), isEmpty);
      expect(kosten.toItem('u').isPluralOnly, isTrue);
      expect(kosten.toItem('u').article, 'die');
    });

    test('Given mistakes, then each field says what to fix', () {
      const bad = UserNounDraft(
        gender: null,
        pluralOnly: false,
        singular: 'zug',
        plural: 'züge',
        english: ' ',
        exampleDe: 'Der Zug ist spät.',
      );
      final e = bad.validate(c);
      expect(e.keys, containsAll(['gender', 'singular', 'plural', 'english']));
      expect(e['singular'], contains('capital'));
      expect(e['exampleEn'], contains('both'));
    });

    test('Given a noun already in the course, then it is refused; editing '
        'the same card is not a duplicate', () {
      const kind = UserNounDraft(
        gender: Gender.neuter,
        pluralOnly: false,
        singular: 'Kind',
        plural: 'Kinder',
        english: 'child',
      );
      expect(kind.validate(c)['singular'], contains('das Kind'));
      expect(kind.validate(c, editingId: 'noun-kind'), isEmpty);
    });

    test('Given a flashcard, then front and back are required', () {
      expect(const UserFreeDraft(front: '', back: '').validate(c).keys, [
        'front',
        'back',
      ]);
      final f = const UserFreeDraft(
        front: 'Wie spät ist es?',
        back: 'What time is it?',
      ).toItem('u');
      expect(f.front, 'Wie spät ist es?');
      expect(f.back, 'What time is it?');
    });
  });

  group('in the app', () {
    setUp(() async => setUpApp());

    Future<ContentItem> add(UserCardDraft d) async {
      final r = await sl<SaveUserCard>()(d);
      expect(r.errors, isEmpty);
      return r.item!;
    }

    test('Given a saved card, then it is stored as content JSON and read '
        'back identically', () async {
      final item = await add(zug) as Noun;
      final all = (await sl<UserItemsRepository>().all()).requireValue;
      final back = all.single as Noun;
      expect(back.id, item.id);
      expect(back.lemma, 'Zug');
      expect(back.gender, Gender.masculine);
      expect(back.plural, 'Züge');
      expect(back.pluralPattern, PluralPattern.umlautE);
      expect(back.examples.single.en, 'The train is late.');
      expect(back.userMade, isTrue);
      expect(sl<CurriculumStore>().current.item(item.id), isNotNull);
    });

    test(
      'Given a new card, then it is introduced before course items',
      () async {
        final item = await add(zug);
        final picked = selectNewItems(
          sl<CurriculumStore>().current,
          introduced: const {},
          count: 3,
        );
        expect(picked.first.id, item.id);
      },
    );

    test('Given my cards, when practised as a topic, then the session runs '
        'to the end; a free card only gets flashcards', () async {
      await add(zug);
      await add(
        const UserFreeDraft(
          front: 'Wie spät ist es?',
          back: 'What time is it?',
        ),
      );
      final bloc = sl<SessionBloc>()
        ..add(
          const SessionStarted(
            kind: SessionKind.topic,
            topicId: myCardsTopicId,
          ),
        );
      final r = await runSession(bloc);
      expect(r.done.emptyReason, isNull);
      final free = r.exercises.where(
        (e) =>
            e.itemId.startsWith('user-') &&
            sl<CurriculumStore>().current.item(e.itemId) is FreeCard,
      );
      expect(free, isNotEmpty);
      expect(free.every((e) => e.type.code == 'E01'), isTrue);
      await bloc.close();
    });

    test('Given an edit, then the id (and so the schedule) is kept', () async {
      final item = await add(zug);
      final r = await sl<SaveUserCard>()(
        const UserNounDraft(
          gender: Gender.masculine,
          pluralOnly: false,
          singular: 'Zug',
          plural: 'Züge',
          english: 'train, railway',
        ),
        editingId: item.id,
      );
      expect(r.errors, isEmpty);
      final all = (await sl<UserItemsRepository>().all()).requireValue;
      expect(all.single.id, item.id);
      expect(all.single.english, 'train, railway');
    });

    test('Given a delete, then the card leaves the curriculum', () async {
      final item = await add(zug);
      await sl<DeleteUserCard>()(item.id);
      expect(sl<CurriculumStore>().current.item(item.id), isNull);
    });

    test('Given a backup with my cards, when imported on a fresh install, '
        'then the cards are back in the curriculum', () async {
      final item = await add(zug);
      final json = (await sl<ExportBackup>()(contentVersion: 'x'))
          .requireValue
          .json;
      await setUpApp();
      expect(sl<CurriculumStore>().current.item(item.id), isNull);
      await sl<RestoreBackup>()(const ReadBackup()(json).requireValue);
      await reloadAfterDataChange();
      expect(sl<CurriculumStore>().current.item(item.id), isNotNull);
    });
  });
}
