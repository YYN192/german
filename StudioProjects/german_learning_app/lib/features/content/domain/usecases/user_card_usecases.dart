import 'package:stufe/core/result/result.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/user_card.dart';
import 'package:stufe/features/content/domain/repositories/user_items_repository.dart';

/// Loads the learner's cards into the curriculum (startup, after import).
final class LoadUserItems {
  const LoadUserItems(this._repo, this._store);
  final UserItemsRepository _repo;
  final CurriculumStore _store;

  Future<Result<void>> call() async {
    final r = await _repo.all();
    if (r case Ok(:final value)) {
      _store.setUserItems(value);
      return const Ok(null);
    }
    return Err((r as Err<List<ContentItem>>).failure);
  }
}

/// Validates and saves a new or edited card; returns the item or the
/// field errors.
final class SaveUserCard {
  const SaveUserCard(
    this._repo,
    this._store,
    this._load,
    this._clock,
    this._newId,
  );
  final UserItemsRepository _repo;
  final CurriculumStore _store;
  final LoadUserItems _load;
  final Clock _clock;
  final String Function() _newId;

  Future<({ContentItem? item, Map<String, String> errors, String? failure})>
  call(UserCardDraft draft, {String? editingId}) async {
    final errors = draft.validate(_store.current, editingId: editingId);
    if (errors.isNotEmpty) {
      return (item: null, errors: errors, failure: null);
    }
    final item = draft.toItem(editingId ?? 'user-${_newId()}');
    final r = await _repo.save(item, _clock.nowUtc());
    if (r case Err(:final failure)) {
      return (
        item: null,
        errors: const <String, String>{},
        failure: failure.message,
      );
    }
    await _load();
    return (item: item, errors: const <String, String>{}, failure: null);
  }
}

/// Deletes a card; its study cards become orphans and are paused, so the
/// history stays in the logs.
final class DeleteUserCard {
  const DeleteUserCard(this._repo, this._load);
  final UserItemsRepository _repo;
  final LoadUserItems _load;

  Future<Result<void>> call(String id) async {
    final r = await _repo.delete(id);
    if (r is Ok) {
      await _load();
    }
    return r;
  }
}
