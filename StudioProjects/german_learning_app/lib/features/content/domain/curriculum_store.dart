import 'dart:async';

import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/repositories/content_repository.dart';

/// Holds the loaded curriculum (course content + the learner's own cards).
final class CurriculumStore {
  CurriculumStore(this._repo);

  final ContentRepository _repo;
  Curriculum? _base;
  Curriculum? _current;
  final _changes = StreamController<Curriculum>.broadcast();

  /// Emits whenever learner-made items change.
  Stream<Curriculum> get changes => _changes.stream;

  Curriculum get current {
    final c = _current;
    if (c == null) {
      throw StateError('Curriculum not loaded');
    }
    return c;
  }

  bool get isLoaded => _current != null;

  Future<Result<Curriculum>> load() async {
    final r = await _repo.load();
    if (r case Ok(:final value)) {
      _base = value;
      _current = value;
    }
    return r;
  }

  /// Replaces the learner-made items (§6.6).
  void setUserItems(List<ContentItem> items) {
    final base = _base;
    if (base == null) {
      return;
    }
    _current = base.withExtraItems(items);
    _changes.add(_current!);
  }

  /// For tests: use an already-built curriculum.
  void setForTest(Curriculum c) {
    _base = c;
    _current = c;
  }
}
