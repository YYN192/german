import 'dart:convert';

import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/content/data/datasources/asset_content_datasource.dart';
import 'package:stufe/features/content/data/models/content_parser.dart';
import 'package:stufe/features/content/data/models/json_reader.dart';
import 'package:stufe/features/content/domain/entities/banks.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/guide.dart';
import 'package:stufe/features/content/domain/repositories/content_repository.dart';

final class ContentRepositoryImpl implements ContentRepository {
  ContentRepositoryImpl(this._source);

  final ContentDataSource _source;
  Curriculum? _cache;

  @override
  Future<Result<Curriculum>> load() async {
    final cached = _cache;
    if (cached != null) {
      return Ok(cached);
    }
    try {
      final manifest = ContentParser.parseCourse(await _decode('course.json'));
      final items = <ContentItem>[];
      final guides = <Guide>[];
      final sentences = <SentenceEntry>[];
      final errors = <ErrorEntry>[];
      final swaps = <PronounSwap>[];
      final situations = <Situation>[];
      final contexts = <SubjectContext>[];
      final families = <AnimalFamily>[];
      final spelling = <String>[];
      final bands = <TimeBand>[];
      final compass = <String>[];
      for (final path in manifest.files) {
        final data = ContentParser.parseFile(path, await _decode(path));
        items.addAll(data.items);
        guides.addAll(data.guides);
        sentences.addAll(data.sentences);
        errors.addAll(data.errors);
        swaps.addAll(data.pronounSwaps);
        situations.addAll(data.situations);
        contexts.addAll(data.subjectContexts);
        families.addAll(data.animalFamilies);
        spelling.addAll(data.spellingWords);
        bands.addAll(data.timeBands);
        compass.addAll(data.compassPoints);
      }
      final ids = <String>{};
      for (final item in items) {
        if (!ids.add(item.id)) {
          return Err(ContentFailure('Duplicate item id "${item.id}"'));
        }
      }
      final curriculum = Curriculum(
        course: manifest.course,
        items: items,
        guides: guides,
        sentences: sentences,
        errors: errors,
        pronounSwaps: swaps,
        situations: situations,
        subjectContexts: contexts,
        animalFamilies: families,
        spellingWords: spelling,
        timeBands: bands,
        compassPointIds: compass,
      );
      _cache = curriculum;
      return Ok(curriculum);
    } on ContentFormatException catch (e) {
      return Err(ContentFailure(e.message));
    } on Exception catch (e) {
      return Err(ContentFailure('Could not load content: $e'));
    }
  }

  Future<Object?> _decode(String path) async {
    final String raw;
    try {
      raw = await _source.read(path);
    } on Exception catch (e) {
      throw ContentFormatException('$path: cannot be read ($e)');
    }
    try {
      return jsonDecode(raw);
    } on FormatException catch (e) {
      throw ContentFormatException('$path: invalid JSON (${e.message})');
    }
  }
}
