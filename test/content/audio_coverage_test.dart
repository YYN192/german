import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/speech/data/just_audio_bundled_speech.dart';
import 'package:stufe/features/speech/domain/services/bundled_speech.dart';

import '../helpers/content_fixture.dart';

/// The optional bundled audio ("Stufe voices") covers every string the
/// course can speak. After adding content: run `tool/tts/render.sh`.
void main() {
  final speakable = [
    for (final e in jsonDecode(
      File('tool/tts/speakable.json').readAsStringSync(),
    ) as List<Object?>)
      e! as Map<String, Object?>,
  ];
  final manifest = parseManifest(
    File('assets/audio/manifest.json').readAsStringSync(),
  );
  // Strings whose clips failed the render check; they use the phone voice.
  final fallback = {
    for (final line in File('tool/tts/fallback.txt').readAsLinesSync())
      if (line.trim().isNotEmpty && !line.startsWith('#')) line.trim(),
  };
  // Strings not rendered yet (tool/tts/render.sh rewrites the list); they
  // use the phone voice, like the fallback, but are not render failures.
  final pending = {
    for (final line in File('tool/tts/pending.txt').readAsLinesSync())
      if (line.trim().isNotEmpty && !line.startsWith('#')) line.trim(),
  };
  final primary = manifest.voices.firstWhere((v) => v.primary).id;
  final allVoices = {for (final v in manifest.voices) v.id};

  test('Every speakable string has a clip in the primary voice; minimal '
      'pairs and letter names have one in every voice (except the strings '
      'held back in tool/tts/fallback.txt)', () {
    final missing = <String>[];
    for (final e in speakable) {
      final text = e['text']! as String;
      if (fallback.contains(bundledKey(text)) ||
          pending.contains(bundledKey(text))) {
        continue;
      }
      final kinds = (e['kinds']! as List<Object?>).cast<String>();
      final clips = manifest.clips[bundledKey(text)] ?? const {};
      final rotation = e['varied'] == true || kinds.contains('letter-name');
      final needed = rotation ? allVoices : {primary};
      for (final voice in needed) {
        if (!clips.containsKey(voice)) {
          missing.add('$voice: "$text"');
        }
      }
    }
    expect(
      missing,
      isEmpty,
      reason: 'Run tool/tts/render.sh. Missing:\n${missing.join('\n')}',
    );
  });

  test('Few strings fall back to the phone voice, and none of them has a '
      'clip', () {
    expect(fallback.length, lessThan(speakable.length ~/ 20));
    expect(fallback.where(manifest.clips.containsKey), isEmpty);
  });

  test('Strings not rendered yet are current speakable strings, have no '
      'clip and are not render failures', () {
    final listed = {
      for (final e in speakable) bundledKey(e['text']! as String),
    };
    expect(pending.difference(listed), isEmpty, reason: 'stale lines');
    expect(pending.where(manifest.clips.containsKey), isEmpty);
    expect(pending.intersection(fallback), isEmpty);
  });

  test('Every clip in the manifest exists as Ogg audio and no audio file is '
      'left over', () {
    final referenced = {
      for (final clips in manifest.clips.values) ...clips.values,
    };
    for (final path in referenced) {
      final file = File('assets/audio/$path');
      expect(file.existsSync(), isTrue, reason: path);
      expect(
        String.fromCharCodes(file.readAsBytesSync().take(4)),
        'OggS',
        reason: path,
      );
    }
    final onDisk = {
      for (final f in Directory('assets/audio').listSync(recursive: true))
        if (f is File && f.path.endsWith('.ogg'))
          f.path.substring('assets/audio/'.length),
    };
    expect(onDisk.difference(referenced), isEmpty, reason: 'orphan clips');
  });

  test('The speakable list is current: every item, example and sentence of '
      'the curriculum is in tool/tts/speakable.json', () async {
    final cur = await loadRealCurriculum();
    final listed = {
      for (final e in speakable) bundledKey(e['text']! as String),
    };
    final expected = <String>{
      for (final item in cur.items)
        if (item.hasGermanSpeech) item.spoken,
      for (final item in cur.items)
        ...switch (item) {
          Noun(:final examples) ||
          Verb(:final examples) ||
          Word(:final examples) => [for (final x in examples) x.de],
          _ => const <String>[],
        },
      for (final s in cur.sentences) s.de,
    }.map(bundledKey).toSet();
    final stale = expected.difference(listed);
    expect(
      stale,
      isEmpty,
      reason:
          'Content changed: run tool/tts/render.sh (it re-lists the '
          'strings). Not listed:\n${stale.join('\n')}',
    );
  });

  test('No English text is in the audio: gender rules and sequences have '
      'no German speech', () async {
    final cur = await loadRealCurriculum();
    final english = [
      for (final item in cur.items)
        if (!item.hasGermanSpeech) item.spoken,
    ];
    expect(english, isNotEmpty);
    expect(
      cur.items.whereType<GenderRule>().every((r) => !r.hasGermanSpeech),
      isTrue,
    );
    expect(
      english.where((t) => manifest.clips.containsKey(bundledKey(t))),
      isEmpty,
    );
  });
}
