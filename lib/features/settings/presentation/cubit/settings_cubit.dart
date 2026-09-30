import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/settings/domain/repositories/settings_repository.dart';

/// App-wide settings. The state is always a usable [Settings] (defaults
/// until loaded).
class SettingsCubit extends Cubit<Settings> {
  SettingsCubit(this._repo, {Settings initial = const Settings()})
    : super(initial);

  final SettingsRepository _repo;

  Future<void> load() async {
    final r = await _repo.load();
    if (r case Ok(:final value)) {
      emit(value);
    }
  }

  Future<void> update(Settings Function(Settings) change) async {
    final next = change(state);
    if (next == state) {
      return;
    }
    emit(next);
    await _repo.save(next);
  }

  /// Replaces everything (backup import).
  Future<void> replace(Settings settings) async {
    emit(settings);
    await _repo.save(settings);
  }
}
