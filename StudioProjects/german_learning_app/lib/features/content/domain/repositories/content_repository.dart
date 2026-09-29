import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';

abstract interface class ContentRepository {
  /// Loads (once) and returns the whole curriculum.
  Future<Result<Curriculum>> load();
}
