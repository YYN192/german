import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/result/result.dart';
import 'package:stufe/db/app_database.dart';
import 'package:stufe/features/content/data/repositories/user_items_repository_impl.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';

void main() {
  test('Given a word, when saved as a user item, then it returns a '
      'ContentFailure instead of throwing', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = UserItemsRepositoryImpl(db);
    final word = Word(
      id: 'word-test',
      topicIds: [],
      english: 'test',
      german: 'test',
      pos: WordPos.values.first,
    );

    final result = await repo.save(word, DateTime.utc(2026, 12, 8));

    expect(result, isA<Err<void>>());
    expect((result as Err<void>).failure, isA<ContentFailure>());
  });
}
