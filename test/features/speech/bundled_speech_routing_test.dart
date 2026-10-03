import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/speech/domain/services/text_to_speech.dart';
import 'package:stufe/features/speech/presentation/cubit/speech_availability_cubit.dart';

import '../../helpers/fakes.dart';

const _phoneVoices = [TtsVoice(name: 'de-de-x-deb', locale: 'de-DE')];

({SpeechAvailabilityCubit cubit, FakeTts tts, FakeBundledSpeech bundled})
_setUp({
  TtsStatus phone = const TtsStatus(
    germanAvailable: true,
    voices: _phoneVoices,
  ),
  Rng? rng,
}) {
  final tts = FakeTts(status: phone);
  final bundled = FakeBundledSpeech(
    clips: {
      'der Hund': ['de-m1'],
      'Hütte': ['de-m1', 'de-f1'],
    },
  );
  final cubit = SpeechAvailabilityCubit(
    tts: tts,
    bundled: bundled,
    recognizer: FakeRecognizer(),
    rng: rng,
  );
  return (cubit: cubit, tts: tts, bundled: bundled);
}

void main() {
  group('Bundled audio ("Stufe voices")', () {
    test('Given the default phone source, when a text with a clip is '
        'spoken, then the phone voice speaks it and no clip plays', () async {
      final s = _setUp();
      await s.cubit.check();
      await s.cubit.updateSettings(const Settings());
      await s.cubit.speak('der Hund');
      expect(s.tts.spoken, ['der Hund']);
      expect(s.bundled.played, isEmpty);
      expect(s.cubit.state.bundledAvailable, isTrue);
      expect(s.cubit.state.usesBundled, isFalse);
    });

    test('Given Stufe voices, when a text with a clip is spoken, then the '
        'primary voice plays at normal and slow speed', () async {
      final s = _setUp();
      await s.cubit.check();
      await s.cubit.updateSettings(
        const Settings(speechSource: SpeechSource.bundled),
      );
      await s.cubit.speak('der Hund');
      await s.cubit.speak('der Hund', slow: true);
      expect(s.bundled.played, [
        ('der Hund', 'de-m1', 1.0),
        ('der Hund', 'de-m1', 0.8),
      ]);
      expect(s.tts.spoken, isEmpty);
    });

    test('Given Stufe voices, when a text has no clip (an own card), then '
        'the phone voice speaks it', () async {
      final s = _setUp();
      await s.cubit.check();
      await s.cubit.updateSettings(
        const Settings(speechSource: SpeechSource.bundled),
      );
      await s.cubit.speak('mein eigenes Wort');
      expect(s.tts.spoken, ['mein eigenes Wort']);
      expect(s.bundled.played, isEmpty);
    });

    test('Given Stufe voices and no German phone voice, then audio counts '
        'as available, no banner shows, and own cards stay silent', () async {
      final s = _setUp(phone: TtsStatus.unavailable);
      await s.cubit.check();
      await s.cubit.updateSettings(
        const Settings(speechSource: SpeechSource.bundled),
      );
      expect(s.cubit.state.germanTts, isTrue);
      expect(s.cubit.state.showTtsBanner, isFalse);
      await s.cubit.speak('der Hund');
      await s.cubit.speak('mein eigenes Wort');
      expect(s.bundled.played.single.$1, 'der Hund');
      expect(s.tts.spoken, isEmpty);
    });

    test('Given Stufe voices, when minimal pairs play with voice variation, '
        'then both bundled voices and the varied speeds are used', () async {
      final s = _setUp(rng: Rng(1));
      await s.cubit.check();
      await s.cubit.updateSettings(
        const Settings(speechSource: SpeechSource.bundled),
      );
      for (var i = 0; i < 20; i++) {
        await s.cubit.speakVaried('Hütte');
      }
      expect(s.bundled.played.map((p) => p.$2).toSet(), {'de-m1', 'de-f1'});
      expect(s.bundled.played.map((p) => p.$3).toSet(), {0.8, 1.0, 1.1});
      expect(s.cubit.state.voiceCount, 2);
    });

    test('Given Stufe voices and variation off, when a minimal pair plays, '
        'then only the primary voice is used', () async {
      final s = _setUp(rng: Rng(1));
      await s.cubit.check();
      await s.cubit.updateSettings(
        const Settings(speechSource: SpeechSource.bundled, varyVoices: false),
      );
      for (var i = 0; i < 10; i++) {
        await s.cubit.speakVaried('Hütte');
      }
      expect(s.bundled.played.map((p) => p.$2).toSet(), {'de-m1'});
    });

    test('Given Stufe voices but no audio in the app, then the phone voice '
        'is used for everything', () async {
      final tts = FakeTts(
        status: const TtsStatus(germanAvailable: true, voices: _phoneVoices),
      );
      final c = SpeechAvailabilityCubit(
        tts: tts,
        bundled: FakeBundledSpeech(voices: const []),
        recognizer: FakeRecognizer(),
      );
      await c.check();
      await c.updateSettings(
        const Settings(speechSource: SpeechSource.bundled),
      );
      await c.speak('der Hund');
      expect(c.state.bundledAvailable, isFalse);
      expect(c.state.usesBundled, isFalse);
      expect(tts.spoken, ['der Hund']);
    });

    test(
      'When stopped, then both the phone voice and the clip player stop',
      () async {
        final s = _setUp();
        await s.cubit.check();
        await s.cubit.stop();
        expect(s.bundled.stops, 1);
      },
    );

    test('The speed of a clip follows the speed settings: defaults give 1.0 '
        'and 0.8, extremes are clamped', () {
      expect(SpeechAvailabilityCubit.bundledSpeed(0.5), 1.0);
      expect(SpeechAvailabilityCubit.bundledSpeed(0.35, slow: true), 0.8);
      expect(SpeechAvailabilityCubit.bundledSpeed(0.8), 1.3);
      expect(SpeechAvailabilityCubit.bundledSpeed(0.2), 0.7);
      expect(SpeechAvailabilityCubit.bundledSpeed(0.1, slow: true), 0.6);
      expect(SpeechAvailabilityCubit.bundledSpeed(0.6, slow: true), 1.0);
    });
  });

  group('Settings', () {
    test('The voice source defaults to the phone and survives a round trip; '
        'an unknown value falls back to the phone', () {
      expect(const Settings().speechSource, SpeechSource.phone);
      const bundled = Settings(speechSource: SpeechSource.bundled);
      expect(Settings.fromMap(bundled.toMap()), bundled);
      expect(
        Settings.fromMap({'speechSource': 'cloud'}).speechSource,
        SpeechSource.phone,
      );
    });
  });
}
