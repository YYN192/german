import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/user_card.dart';
import 'package:stufe/features/content/domain/usecases/user_card_usecases.dart';

final class MyCardState extends Equatable {
  const MyCardState({
    this.errors = const {},
    this.saving = false,
    this.saved,
    this.failure,
  });

  /// Field → problem.
  final Map<String, String> errors;
  final bool saving;

  /// Set once saved; the page closes.
  final ContentItem? saved;
  final String? failure;

  @override
  List<Object?> get props => [errors, saving, saved?.id, failure];
}

/// Saves the "＋ My card" form (§6.6).
class MyCardCubit extends Cubit<MyCardState> {
  MyCardCubit({required this._save, this.editingId})
    : super(const MyCardState());

  final SaveUserCard _save;

  /// The card being edited; null for a new one.
  final String? editingId;

  Future<void> save(UserCardDraft draft) async {
    if (state.saving) {
      return;
    }
    emit(const MyCardState(saving: true));
    final r = await _save(draft, editingId: editingId);
    if (isClosed) {
      return;
    }
    emit(MyCardState(errors: r.errors, saved: r.item, failure: r.failure));
  }
}
