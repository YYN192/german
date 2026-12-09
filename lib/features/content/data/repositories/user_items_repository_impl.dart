import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:stufe/core/result/result.dart';
import 'package:stufe/db/app_database.dart';
import 'package:stufe/features/content/data/models/content_parser.dart';
import 'package:stufe/features/content/data/models/json_reader.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/repositories/user_items_repository.dart';

/// Learner cards as the same JSON shape as bundled content, so one parser
/// reads both (§6.6, CONTENT_GUIDE).
final class UserItemsRepositoryImpl implements UserItemsRepository {
  UserItemsRepositoryImpl(this._db);

  final AppDatabase _db;

  static Map<String, Object?> toJson(ContentItem item) => switch (item) {
    Noun() => {
      'kind': 'noun',
      'id': item.id,
      'topicIds': item.topicIds,
      'english': item.english,
      'lemma': item.lemma,
      'gender': item.gender?.name,
      'number': item.number.name,
      'plural': item.plural,
      'pluralPattern': item.pluralPattern.name,
      'practisePlural': item.practisePlural,
      'examples': [
        for (final e in item.examples) {'de': e.de, 'en': e.en},
      ],
      'userMade': true,
    },
    FreeCard() => {
      'kind': 'freeCard',
      'id': item.id,
      'topicIds': item.topicIds,
      'english': item.english,
      'front': item.front,
    },
    _ => throw ArgumentError('Only nouns and free cards can be user-made'),
  };

  @override
  Future<Result<List<ContentItem>>> all() async {
    try {
      final rows = await (_db.select(
        _db.userItems,
      )..orderBy([(t) => OrderingTerm.asc(t.createdAt)])).get();
      final items = <ContentItem>[];
      for (final r in rows) {
        try {
          items.add(
            ContentParser.parseItem(
              JsonReader(jsonDecode(r.json), 'user_items › ${r.id}'),
            ),
          );
        } on Object catch (_) {
          // A damaged row is skipped, never fatal: the rest still load.
        }
      }
      return Ok(items);
    } on Exception catch (e) {
      return Err(StorageFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> save(ContentItem item, DateTime atUtc) async {
    try {
      final json = jsonEncode(toJson(item));
      final existing = await (_db.select(
        _db.userItems,
      )..where((t) => t.id.equals(item.id))).getSingleOrNull();
      await _db
          .into(_db.userItems)
          .insertOnConflictUpdate(
            UserItemsCompanion.insert(
              id: item.id,
              json: json,
              createdAt: existing?.createdAt ?? atUtc,
              updatedAt: atUtc,
            ),
          );
      return const Ok(null);
    } on ArgumentError catch (e) {
      // toJson rejects item kinds learners cannot make; an Error, not an
      // Exception, so it needs its own clause to stay inside the Result.
      return Err(ContentFailure('${e.message}'));
    } on Exception catch (e) {
      return Err(StorageFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> delete(String id) async {
    try {
      await (_db.delete(_db.userItems)..where((t) => t.id.equals(id))).go();
      return const Ok(null);
    } on Exception catch (e) {
      return Err(StorageFailure(e.toString()));
    }
  }
}
