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
  group('a manifest', () {
    late JustAudioBundledSpeech speech;
    late List<BundledVoice> voices;

    setUp(() async {
      speech = JustAudioBundledSpeech(
        bundle: _Bundle({'assets/audio/manifest.json': _manifest}),
      );
      voices = await speech.load();
    });

    test('Given a manifest, when loaded, then the primary voice comes '
        'first', () {
      expect(voices.map((v) => v.id), ['de-m1', 'de-f1']);
    });

    test('Given a manifest, when loaded, then the first voice is marked '
        'primary', () {
      expect(voices.first.primary, isTrue);
    });

    test('Given a text with one clip, then its voice is found', () {
      expect(speech.voicesFor('der Hund'), ['de-m1']);
    });

    test('Given extra spaces around and inside the text, then the clip is '
        'still found', () {
      expect(speech.voicesFor('  der   Hund '), ['de-m1']);
    });

    test('Given a text with two clips, then the primary voice comes '
        'first', () {
      expect(speech.voicesFor('Hütte'), ['de-m1', 'de-f1']);
    });

    test('Given a text without a clip, then no voice', () {
      expect(speech.voicesFor('mein eigenes Wort'), isEmpty);
    });
  });

  group('no manifest in the app', () {
    late JustAudioBundledSpeech speech;

    setUp(() => speech = JustAudioBundledSpeech(bundle: _Bundle({})));

    test('Given no manifest, when loaded, then there are no voices', () async {
      expect(await speech.load(), isEmpty);
    });

    test('Given no manifest, when loaded, then there are no clips', () async {
      await speech.load();

      expect(speech.voicesFor('der Hund'), isEmpty);
    });
  });

  test('Given a manifest of an unknown version, when parsed, then it is '
      'rejected', () {
    expect(
      () => parseManifest('{"version": 2, "voices": [], "clips": {}}'),
      throwsFormatException,
    );
  });

  group('bundledKey', () {
    test('Given spaces and a tab, then they are trimmed and collapsed', () {
      expect(bundledKey(' Die  Königin\tlächelt. '), 'Die Königin lächelt.');
    });

    test('Given clean text, then it is unchanged (case and punctuation '
        'kept)', () {
      expect(bundledKey('du sprichst'), 'du sprichst');
    });

    test('Given only spaces, then the key is empty', () {
      expect(bundledKey('   '), '');
    });
  });
}
