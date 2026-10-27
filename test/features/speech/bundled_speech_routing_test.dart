import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/speech/domain/services/text_to_speech.dart';
import 'package:stufe/features/speech/presentation/cubit/speech_availability_cubit.dart';

import '../../helpers/fakes.dart';

const _phoneVoices = [TtsVoice(name: 'de-de-x-deb', locale: 'de-DE')];
const _bundledSource = Settings(speechSource: SpeechSource.bundled);

typedef _Setup = ({
  SpeechAvailabilityCubit cubit,
  FakeTts tts,
  FakeBundledSpeech bundled,
});

/// A checked cubit with a phone voice and clips for "der Hund" (one voice)
/// and "Hütte" (two voices), using [settings].
Future<_Setup> _ready({
  Settings settings = const Settings(),
  TtsStatus phone = const TtsStatus(
    germanAvailable: true,
    voices: _phoneVoices,
  ),
  List<String>? bundledVoiceIds,
}) async {
  final tts = FakeTts(status: phone);
  final bundled = bundledVoiceIds == null
      ? FakeBundledSpeech(
          clips: {
            'der Hund': ['de-m1'],
            'Hütte': ['de-m1', 'de-f1'],
          },
        )
      : FakeBundledSpeech(voices: const []);
  final cubit = SpeechAvailabilityCubit(
    tts: tts,
    bundled: bundled,
    recognizer: FakeRecognizer(),
    rng: Rng(1),
  );
  await cubit.check();
  await cubit.updateSettings(settings);
  return (cubit: cubit, tts: tts, bundled: bundled);
}

void main() {
  group('the default phone source', () {
    test('Given a text with a clip, when spoken, then the phone voice '
        'speaks it', () async {
      final s = await _ready();

      await s.cubit.speak('der Hund');

      expect(s.tts.spoken, ['der Hund']);
    });

    test('Given a text with a clip, when spoken, then no clip plays', () async {
      final s = await _ready();

      await s.cubit.speak('der Hund');

      expect(s.bundled.played, isEmpty);
    });

    test('Given clips in the app, then bundled audio is available but not '
        'used', () async {
      final s = await _ready();

      expect(
        (s.cubit.state.bundledAvailable, s.cubit.state.usesBundled),
        (true, false),
      );
    });
  });

  group('Stufe voices', () {
    test('Given a text with a clip, when spoken normally and slowly, then '
        'the primary voice plays at 1.0 and 0.8', () async {
      final s = await _ready(settings: _bundledSource);

      await s.cubit.speak('der Hund');
      await s.cubit.speak('der Hund', slow: true);

      expect(s.bundled.played, [
        ('der Hund', 'de-m1', 1.0),
        ('der Hund', 'de-m1', 0.8),
      ]);
    });

    test('Given a text with a clip, when spoken, then the phone voice stays '
        'silent', () async {
      final s = await _ready(settings: _bundledSource);

      await s.cubit.speak('der Hund');

      expect(s.tts.spoken, isEmpty);
    });

    test('Given a text without a clip (an own card), when spoken, then the '
        'phone voice speaks it', () async {
      final s = await _ready(settings: _bundledSource);

      await s.cubit.speak('mein eigenes Wort');

      expect(s.tts.spoken, ['mein eigenes Wort']);
    });

    test('Given minimal pairs with variation, then both bundled voices '
        'play', () async {
      final s = await _ready(settings: _bundledSource);

      for (var i = 0; i < 20; i++) {
        await s.cubit.speakVaried('Hütte');
      }

      expect(s.bundled.played.map((p) => p.$2).toSet(), {'de-m1', 'de-f1'});
    });

    test('Given minimal pairs with variation, then the varied speeds are '
        'used', () async {
      final s = await _ready(settings: _bundledSource);

      for (var i = 0; i < 20; i++) {
        await s.cubit.speakVaried('Hütte');
      }

      expect(s.bundled.played.map((p) => p.$3).toSet(), {0.8, 1.0, 1.1});
    });

    test('Given two bundled voices, then the voice count is 2', () async {
      final s = await _ready(settings: _bundledSource);

      expect(s.cubit.state.voiceCount, 2);
    });

    test('Given variation off, when a minimal pair plays, then only the '
        'primary voice is used', () async {
      final s = await _ready(
        settings: const Settings(
          speechSource: SpeechSource.bundled,
          varyVoices: false,
        ),
      );

      for (var i = 0; i < 10; i++) {
        await s.cubit.speakVaried('Hütte');
      }

      expect(s.bundled.played.map((p) => p.$2).toSet(), {'de-m1'});
    });
  });

  group('Stufe voices without a German phone voice', () {
    Future<_Setup> noPhone() =>
        _ready(settings: _bundledSource, phone: TtsStatus.unavailable);

    test('Given clips, then audio counts as available', () async {
      expect((await noPhone()).cubit.state.germanTts, isTrue);
    });

    test('Given clips, then no banner shows', () async {
      expect((await noPhone()).cubit.state.showTtsBanner, isFalse);
    });

    test('Given an own card, when spoken, then it stays silent', () async {
      final s = await noPhone();

      await s.cubit.speak('mein eigenes Wort');

      expect([...s.bundled.played, ...s.tts.spoken], isEmpty);
    });

    test('Given a course word, when spoken, then its clip plays', () async {
      final s = await noPhone();

      await s.cubit.speak('der Hund');

      expect(s.bundled.played.single.$1, 'der Hund');
    });
  });

  group('Stufe voices but no audio in the app', () {
    Future<_Setup> noClips() =>
        _ready(settings: _bundledSource, bundledVoiceIds: const []);

    test(
      'Given no clips, then bundled audio is unavailable and unused',
      () async {
        final s = await noClips();

        expect(
          (s.cubit.state.bundledAvailable, s.cubit.state.usesBundled),
          (false, false),
        );
      },
    );

    test(
      'Given no clips, when speaking, then the phone voice is used',
      () async {
        final s = await noClips();

        await s.cubit.speak('der Hund');

        expect(s.tts.spoken, ['der Hund']);
      },
    );
  });

  test('When stopped, then the clip player stops', () async {
    final s = await _ready();

    await s.cubit.stop();

    expect(s.bundled.stops, 1);
  });

  group('bundledSpeed', () {
    for (final (rate, slow, speed) in [
      (0.5, false, 1.0),
      (0.35, true, 0.8),
      (0.8, false, 1.3),
      (0.2, false, 0.7),
      (0.1, true, 0.6),
      (0.6, true, 1.0),
    ]) {
      test('Given rate $rate${slow ? ' (slow)' : ''}, then clip speed '
          '$speed', () {
        expect(SpeechAvailabilityCubit.bundledSpeed(rate, slow: slow), speed);
      });
    }
  });
}
