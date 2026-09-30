import 'dart:convert';
import 'dart:isolate';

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
      // Reading assets needs the platform channel, so it stays on the UI
      // isolate (and runs in parallel). Decoding and parsing ~330 KB of
      // JSON is pure CPU and moves to a background isolate, so the first
      // frame is not held up by it.
      final courseRaw = await _read('course.json');
      final manifest = ContentParser.parseCourse(
        _decode('course.json', courseRaw),
      );
      final raws = await Future.wait([
        for (final path in manifest.files) _read(path),
      ], eagerError: true);
      final files = [
        for (var i = 0; i < raws.length; i++) (manifest.files[i], raws[i]),
      ];
      final result = await _parseInBackground(manifest, files);
      if (result case Ok(:final value)) {
        _cache = value;
      }
      return result;
    } on ContentFormatException catch (e) {
      return Err(ContentFailure(e.message));
    } on Exception catch (e) {
      return Err(ContentFailure('Could not load content: $e'));
    }
  }

  Future<String> _read(String path) async {
    try {
      return await _source.read(path);
    } on Exception catch (e) {
      throw ContentFormatException('$path: cannot be read ($e)');
    }
  }

  /// Static so the closure sent to the isolate captures only its
  /// arguments, never `this` (the asset bundle is not sendable).
  static Future<Result<Curriculum>> _parseInBackground(
    CourseManifest manifest,
    List<(String, String)> files,
  ) => Isolate.run(() => _build(manifest, files));

  static Result<Curriculum> _build(
    CourseManifest manifest,
    List<(String, String)> files,
  ) {
    try {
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
      for (final (path, raw) in files) {
        final data = ContentParser.parseFile(path, _decode(path, raw));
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
      return Ok(
        Curriculum(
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
        ),
      );
    } on ContentFormatException catch (e) {
      return Err(ContentFailure(e.message));
    }
  }

  static Object? _decode(String path, String raw) {
    try {
      return jsonDecode(raw);
    } on FormatException catch (e) {
      throw ContentFormatException('$path: invalid JSON (${e.message})');
    }
  }
}
