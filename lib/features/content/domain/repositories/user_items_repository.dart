import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';

/// The learner's own cards (§6.6), stored in the database as content JSON.
abstract interface class UserItemsRepository {
  Future<Result<List<ContentItem>>> all();

  /// Inserts or replaces (same id keeps its study cards).
  Future<Result<void>> save(ContentItem item, DateTime atUtc);

  Future<Result<void>> delete(String id);
}
