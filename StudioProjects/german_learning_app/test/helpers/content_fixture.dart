import 'dart:io';

import 'package:stufe/features/content/data/datasources/asset_content_datasource.dart';
import 'package:stufe/features/content/data/repositories/content_repository_impl.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';

/// Reads content straight from `assets/content/` on disk.
final class FileContentDataSource implements ContentDataSource {
  FileContentDataSource([this.root = 'assets/content/']);
  final String root;

  @override
  Future<String> read(String path) => File('$root$path').readAsString();
}

Curriculum? _cached;

/// The real curriculum, loaded once per test run.
Future<Curriculum> loadRealCurriculum() async {
  final cached = _cached;
  if (cached != null) {
    return cached;
  }
  final result = await ContentRepositoryImpl(FileContentDataSource()).load();
  final curriculum = result.requireValue;
  _cached = curriculum;
  return curriculum;
}
