import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';

abstract interface class SettingsRepository {
  Future<Result<Settings>> load();

  Future<Result<void>> save(Settings settings);
}
