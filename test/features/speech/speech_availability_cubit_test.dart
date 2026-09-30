import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/speech/domain/services/speech_recognizer.dart';
import 'package:stufe/features/speech/domain/services/text_to_speech.dart';
import 'package:stufe/features/speech/presentation/cubit/speech_availability_cubit.dart';

import '../../helpers/fakes.dart';

const _voices = [
  TtsVoice(name: 'de-de-x-deb', locale: 'de-DE'),
  TtsVoice(name: 'de-de-x-dea', locale: 'de-DE'),
  TtsVoice(name: 'de-at-x-a', locale: 'de-AT'),
];

void main() {
  group('TTS', () {
    blocTest<SpeechAvailabilityCubit, SpeechAvailability>(
      'Given no German voice, when checked, then the banner shows and '
      'speaking does nothing',
      build: () => SpeechAvailabilityCubit(
        tts: FakeTts(status: TtsStatus.unavailable),
        recognizer: FakeRecognizer(),
      ),
      act: (c) async {
        await c.check();
        await c.speak('Hallo');
      },
      verify: (c) {
        expect(c.state.showTtsBanner, isTrue);
        expect(c.state.germanTts, isFalse);
      },
    );

    test('Given German voices, when speaking, then the normal and slow rates '
        'from the settings are used', () async {
      final tts = FakeTts(
        status: const TtsStatus(germanAvailable: true, voices: _voices),
      );
      final c = SpeechAvailabilityCubit(tts: tts, recognizer: FakeRecognizer());
      await c.check();
      await c.updateSettings(const Settings(normalRate: 0.5, slowRate: 0.35));
      await c.speak('Kind');
      await c.speak('Kind', slow: true);
      expect(tts.spoken, ['Kind', 'Kind']);
      expect(tts.rates, [0.5, 0.35]);
      expect(c.state.showTtsBanner, isFalse);
    });

    test('Given several voices, when minimal pairs play, then voices rotate '
        'and rates come from {0.40, 0.50, 0.55}', () async {
      final tts = FakeTts(
        status: const TtsStatus(germanAvailable: true, voices: _voices),
      );
      final c = SpeechAvailabilityCubit(
        tts: tts,
        recognizer: FakeRecognizer(),
        rng: Rng(4),
      );
      await c.check();
      for (var i = 0; i < 30; i++) {
        await c.speakVaried('zählen');
      }
      expect(tts.voices.toSet().length, greaterThan(1));
      expect(
        tts.rates.every(SpeechAvailabilityCubit.variedRates.contains),
        isTrue,
      );
    });

    test('Given "vary voices" off, then the chosen voice is kept', () async {
      final tts = FakeTts(
        status: const TtsStatus(germanAvailable: true, voices: _voices),
      );
      final c = SpeechAvailabilityCubit(tts: tts, recognizer: FakeRecognizer());
      await c.check();
      await c.updateSettings(
        const Settings(varyVoices: false, voiceName: 'de-de-x-dea'),
      );
      await c.speakVaried('Koma');
      expect(tts.voices.single?.name, 'de-de-x-dea');
    });
  });

  group('STT', () {
    test('Given no recogniser init yet, then speaking is offered; the first '
        'tap initialises (permission) once', () async {
      final stt = FakeRecognizer(transcripts: ['das Kind']);
      final c = SpeechAvailabilityCubit(tts: FakeTts(), recognizer: stt);
      expect(c.state.speakingPossible, isTrue);
      final heard = await c.listen();
      await c.listen();
      expect(heard, 'das Kind');
      expect(stt.initCalls, 1);
    });

    test(
      'Given the permission is denied, then speaking steps disappear',
      () async {
        final stt = FakeRecognizer(
          state: const RecognizerState(RecognizerStatus.denied),
        );
        final c = SpeechAvailabilityCubit(tts: FakeTts(), recognizer: stt);
        final heard = await c.listen();
        expect(heard, '');
        expect(c.state.speakingPossible, isFalse);
      },
    );

    test('Given filler words around the answer, then it still matches', () {
      expect(transcriptMatches('ähm das Kind', ['das Kind']), isTrue);
      expect(transcriptMatches('Das Kind!', ['das Kind']), isTrue);
      expect(transcriptMatches('das Rind', ['das Kind']), isFalse);
      expect(transcriptMatches('', ['das Kind']), isFalse);
    });
  });
}
