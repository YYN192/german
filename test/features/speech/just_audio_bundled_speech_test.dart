import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/features/speech/data/just_audio_bundled_speech.dart';
import 'package:stufe/features/speech/domain/services/bundled_speech.dart';

final class _Bundle extends CachingAssetBundle {
  _Bundle(this.files);
  final Map<String, String> files;

  @override
  Future<ByteData> load(String key) async {
    final text = files[key];
    if (text == null) {
      throw StateError('Unable to load asset: $key');
    }
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(text)));
  }
}

const _manifest = '''
{"version": 1, "engine": "qwen3", "format": "ogg-opus-24k-mono",
 "voices": [
   {"id": "de-f1", "name": "Lena", "gender": "female", "primary": false},
   {"id": "de-m1", "name": "Jonas", "gender": "male", "primary": true}],
 "clips": {
   "der Hund": {"de-m1": "de-m1/aaaa.ogg"},
   "Hütte": {"de-f1": "de-f1/bbbb.ogg", "de-m1": "de-m1/bbbb.ogg"}}}
''';

void main() {
  test('Given a manifest, when loaded, then the primary voice comes first '
      'and clips are found by text, ignoring extra spaces', () async {
    final speech = JustAudioBundledSpeech(
      bundle: _Bundle({'assets/audio/manifest.json': _manifest}),
    );
    final voices = await speech.load();
    expect(voices.map((v) => v.id), ['de-m1', 'de-f1']);
    expect(voices.first.primary, isTrue);
    expect(speech.voicesFor('der Hund'), ['de-m1']);
    expect(speech.voicesFor('  der   Hund '), ['de-m1']);
    expect(speech.voicesFor('Hütte'), ['de-m1', 'de-f1']);
    expect(speech.voicesFor('mein eigenes Wort'), isEmpty);
  });

  test('Given no manifest in the app, when loaded, then there are no '
      'voices and no clips', () async {
    final speech = JustAudioBundledSpeech(bundle: _Bundle({}));
    expect(await speech.load(), isEmpty);
    expect(speech.voicesFor('der Hund'), isEmpty);
  });

  test('Given a manifest of an unknown version, when parsed, then it is '
      'rejected', () {
    expect(
      () => parseManifest('{"version": 2, "voices": [], "clips": {}}'),
      throwsFormatException,
    );
  });

  test('The manifest key trims and collapses whitespace only', () {
    expect(bundledKey(' Die  Königin\tlächelt. '), 'Die Königin lächelt.');
    expect(bundledKey('du sprichst'), 'du sprichst');
  });
}
