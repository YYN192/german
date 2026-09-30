import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:stufe/core/events/progress_changes.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/library/domain/library_search.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';

final class LibraryState extends Equatable {
  const LibraryState({
    this.filter = const LibraryFilter(),
    this.entries = const [],
    this.loading = true,
  });

  final LibraryFilter filter;
  final List<LibraryEntry> entries;
  final bool loading;

  @override
  List<Object?> get props => [filter, entries, loading];
}

/// The Words list of the Library (§3.4): lookup, not study.
class LibraryCubit extends Cubit<LibraryState>
    with ReloadsOnProgressChange<LibraryState> {
  LibraryCubit({
    required this._repo,
    required this._curriculum,
    Stream<void>? changes,
  }) : super(const LibraryState()) {
    reloadOn(changes);
    _content = _curriculum.changes.listen((_) => unawaited(reload()));
  }

  final StudyRepository _repo;
  final CurriculumStore _curriculum;
  late final StreamSubscription<void> _content;
  Map<String, List<StudyCard>> _cards = const {};

  @override
  Future<void> reload() => load();

  Future<void> load() async {
    final r = await _repo.allCards();
    final byItem = <String, List<StudyCard>>{};
    for (final c in r.valueOrNull ?? const <StudyCard>[]) {
      (byItem[c.itemId] ??= []).add(c);
    }
    _cards = byItem;
    _apply(state.filter);
  }

  void _apply(LibraryFilter f) {
    if (isClosed) {
      return;
    }
    emit(
      LibraryState(
        filter: f,
        entries: searchLibrary(_curriculum.current, _cards, f),
        loading: false,
      ),
    );
  }

  void setFilter(LibraryFilter f) => _apply(f);

  void setQuery(String q) => _apply(state.filter.copyWith(query: q));

  void clear() => _apply(const LibraryFilter());

  @override
  Future<void> close() async {
    await _content.cancel();
    return super.close();
  }
}
