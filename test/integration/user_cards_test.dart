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

import '../helpers/fakes.dart';
import '../helpers/session_driver.dart';

const zug = UserNounDraft(
  gender: Gender.masculine,
  pluralOnly: false,
  singular: 'der Zug',
  plural: 'die Züge',
  english: 'train',
  exampleDe: 'Der Zug ist spät.',
  exampleEn: 'The train is late.',
);

/// Own cards through the whole app: storage, curriculum, sessions, backup.
void main() {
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

  test('Given a new card, then it is introduced before course items', () async {
    final item = await add(zug);
    final picked = selectNewItems(
      sl<CurriculumStore>().current,
      introduced: const {},
      count: 3,
    );
    expect(picked.first.id, item.id);
  });

  test('Given my cards, when practised as a topic, then the session runs '
      'to the end; a free card only gets flashcards', () async {
    await add(zug);
    await add(
      const UserFreeDraft(front: 'Wie spät ist es?', back: 'What time is it?'),
    );
    final bloc = sl<SessionBloc>()
      ..add(
        const SessionStarted(kind: SessionKind.topic, topicId: myCardsTopicId),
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
    await sl<RestoreBackup>()(json);
    await reloadAfterDataChange();
    expect(sl<CurriculumStore>().current.item(item.id), isNotNull);
  });
}
