import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:stufe/core/events/progress_changes.dart';
import 'package:stufe/core/result/result.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/usecases/user_card_usecases.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';
import 'package:stufe/features/srs/domain/services/facet_unlocker.dart';

sealed class WordDetailState extends Equatable {
  const WordDetailState();

  @override
  List<Object?> get props => [];
}

final class WordDetailLoading extends WordDetailState {
  const WordDetailLoading();
}

final class WordDetailMissing extends WordDetailState {
  const WordDetailMissing();
}

final class WordDetailReady extends WordDetailState {
  const WordDetailReady({
    required this.item,
    required this.cards,
    required this.mnemonic,
    required this.now,
    this.saved = false,
  });

  final ContentItem item;

  /// In facet order (meaning, production, gender, …).
  final List<StudyCard> cards;
  final String mnemonic;

  /// When the state was loaded, from the injected clock (due-date labels).
  final DateTime now;

  /// The mnemonic was just saved (shows a confirmation).
  final bool saved;

  @override
  List<Object?> get props => [item.id, cards, mnemonic, now, saved];
}

/// One word: content, memory hook, and per-facet FSRS stats with a pause
/// switch (§3.4).
class WordDetailCubit extends Cubit<WordDetailState> {
  WordDetailCubit({
    required this._itemId,
    required this._deleteUserCard,
    required this._repo,
    required this._curriculum,
    required this._unlocker,
    required this._clock,
    required this._changes,
  }) : super(const WordDetailLoading());

  final String _itemId;
  final DeleteUserCard _deleteUserCard;
  final StudyRepository _repo;
  final CurriculumStore _curriculum;
  final FacetUnlocker _unlocker;
  final Clock _clock;
  final ProgressChanges _changes;

  Future<void> load({bool saved = false}) async {
    final item = _curriculum.current.item(_itemId);
    if (item == null) {
      emit(const WordDetailMissing());
      return;
    }
    final cards = (await _repo.cardsForItem(_itemId)).valueOrNull ?? const [];
    final order = [for (final f in _unlocker.allFacets(item)) f.key];
    int rank(StudyCard c) {
      final i = order.indexOf(c.facet.key);
      return i < 0 ? order.length : i;
    }

    final notes = (await _repo.mnemonics()).valueOrNull ?? const {};
    if (isClosed) {
      return;
    }
    emit(
      WordDetailReady(
        item: item,
        cards: [...cards]..sort((a, b) => rank(a).compareTo(rank(b))),
        mnemonic: notes[_itemId] ?? '',
        now: _clock.nowUtc(),
        saved: saved,
      ),
    );
  }

  Future<Result<void>> saveMnemonic(String text) async {
    final r = await _repo.setMnemonic(_itemId, text.trim(), _clock.nowUtc());
    if (r is Ok) {
      await load(saved: true);
    }
    return r;
  }

  Future<void> setPaused(StudyCard card, {required bool paused}) async {
    await _repo.setSuspended(card.id, suspended: paused);
    await load();
    _changes.notify();
  }

  /// Deletes one of the learner's own cards. Its study cards are paused as
  /// orphans, so the review history stays.
  Future<bool> deleteUserCard() async {
    final r = await _deleteUserCard(_itemId);
    await _repo.suspendOrphans(
      _curriculum.current.items.map((i) => i.id).toSet(),
    );
    _changes.notify();
    return r is Ok;
  }
}
