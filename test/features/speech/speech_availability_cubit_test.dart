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
  group('TTS without a German voice', () {
    late SpeechAvailabilityCubit cubit;

    setUp(() async {
      cubit = SpeechAvailabilityCubit(
        tts: FakeTts(status: TtsStatus.unavailable),
        recognizer: FakeRecognizer(),
      );
      await cubit.check();
    });

    test('Given no German voice, when checked, then the banner shows', () {
      expect(cubit.state.showTtsBanner, isTrue);
    });

    test('Given no German voice, when checked, then German TTS is off', () {
      expect(cubit.state.germanTts, isFalse);
    });

    test(
      'Given no German voice, when speaking, then nothing is spoken',
      () async {
        final tts = FakeTts(status: TtsStatus.unavailable);
        final c = SpeechAvailabilityCubit(
          tts: tts,
          recognizer: FakeRecognizer(),
        );
        await c.check();

        await c.speak('Hallo');

        expect(tts.spoken, isEmpty);
      },
    );
  });

  group('TTS with German voices', () {
    late FakeTts tts;
    late SpeechAvailabilityCubit cubit;

    setUp(() async {
      tts = FakeTts(
        status: const TtsStatus(germanAvailable: true, voices: _voices),
      );
      cubit = SpeechAvailabilityCubit(
        tts: tts,
        recognizer: FakeRecognizer(),
        rng: Rng(4),
      );
      await cubit.check();
    });

    test('Given German voices, then no banner shows', () {
      expect(cubit.state.showTtsBanner, isFalse);
    });

    test('Given rates in the settings, when speaking normally and slowly, '
        'then those rates are used', () async {
      await cubit.updateSettings(
        const Settings(normalRate: 0.5, slowRate: 0.35),
      );

      await cubit.speak('Kind');
      await cubit.speak('Kind', slow: true);

      expect(tts.rates, [0.5, 0.35]);
    });

    test('Given a text, when spoken, then the TTS says that text', () async {
      await cubit.speak('Kind');

      expect(tts.spoken, ['Kind']);
    });

    test('Given several voices, when minimal pairs play, then the voices '
        'rotate', () async {
      for (var i = 0; i < 30; i++) {
        await cubit.speakVaried('zählen');
      }

      expect(tts.voices.toSet().length, greaterThan(1));
    });

    test('Given minimal pairs, when played, then every rate comes from the '
        'varied set', () async {
      for (var i = 0; i < 30; i++) {
        await cubit.speakVaried('zählen');
      }

      expect(
        tts.rates,
        everyElement(isIn(SpeechAvailabilityCubit.variedRates)),
      );
    });

    test('Given "vary voices" off, then the chosen voice is kept', () async {
      await cubit.updateSettings(
        const Settings(varyVoices: false, voiceName: 'de-de-x-dea'),
      );

      await cubit.speakVaried('Koma');

      expect(tts.voices.single?.name, 'de-de-x-dea');
    });
  });

  group('STT', () {
    test('Given no recogniser init yet, then speaking is offered', () {
      final c = SpeechAvailabilityCubit(
        tts: FakeTts(),
        recognizer: FakeRecognizer(),
      );
      expect(c.state.speakingPossible, isTrue);
    });

    test('Given a transcript, when listening, then it is returned', () async {
      final c = SpeechAvailabilityCubit(
        tts: FakeTts(),
        recognizer: FakeRecognizer(transcripts: ['das Kind']),
      );

      expect(await c.listen(), 'das Kind');
    });

    test('Given two taps, then the recogniser initialises (permission) '
        'once', () async {
      final stt = FakeRecognizer(transcripts: ['das Kind']);
      final c = SpeechAvailabilityCubit(tts: FakeTts(), recognizer: stt);

      await c.listen();
      await c.listen();

      expect(stt.initCalls, 1);
    });

    group('the permission denied', () {
      SpeechAvailabilityCubit denied() => SpeechAvailabilityCubit(
        tts: FakeTts(),
        recognizer: FakeRecognizer(
          state: const RecognizerState(RecognizerStatus.denied),
        ),
      );

      test('Given the permission denied, when listening, then nothing is '
          'heard', () async {
        expect(await denied().listen(), '');
      });

      test('Given the permission denied, when listening, then speaking '
          'steps disappear', () async {
        final c = denied();

        await c.listen();

        expect(c.state.speakingPossible, isFalse);
      });
    });
  });

  group('transcriptMatches', () {
    for (final (heard, matches) in [
      ('ähm das Kind', true),
      ('Das Kind!', true),
      ('das Rind', false),
      ('', false),
    ]) {
      test('Given "$heard" for "das Kind", then match is $matches', () {
        expect(transcriptMatches(heard, ['das Kind']), matches);
      });
    }

    test('Given no accepted answers, then nothing matches', () {
      expect(transcriptMatches('das Kind', const []), isFalse);
    });
  });
}
