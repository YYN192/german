import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stufe/features/practice/data/just_audio_answer_sounds.dart';
import 'package:stufe/features/practice/domain/services/answer_sounds.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The player swallows load errors, so only this test sees a missing sound.
  test(
    'Given every answer sound, then it loads from the asset bundle',
    () async {
      for (final sound in AnswerSound.values) {
        final bytes = await rootBundle.load(
          JustAudioAnswerSounds.assetFor(sound),
        );

        expect(bytes.lengthInBytes, greaterThan(0), reason: sound.name);
      }
    },
  );
}
