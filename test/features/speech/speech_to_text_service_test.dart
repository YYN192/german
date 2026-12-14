import 'package:flutter_test/flutter_test.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:stufe/features/speech/data/speech_to_text_service.dart';

/// Fails every attempt with the next error and records whether it asked
/// for the on-device recogniser.
final class _FailingStt extends Fake implements SpeechToText {
  _FailingStt(this.error);

  final String error;
  final onDeviceAsked = <bool>[];

  @override
  SpeechErrorListener? errorListener;

  @override
  SpeechStatusListener? statusListener;

  @override
  Future<dynamic> listen({
    SpeechResultListener? onResult,
    Duration? listenFor,
    Duration? pauseFor,
    String? localeId,
    SpeechSoundLevelChange? onSoundLevelChange,
    dynamic cancelOnError = false,
    dynamic partialResults = true,
    dynamic onDevice = false,
    ListenMode listenMode = ListenMode.confirmation,
    dynamic sampleRate = 0,
    SpeechListenOptions? listenOptions,
  }) async {
    onDeviceAsked.add(listenOptions!.onDevice as bool);
    errorListener!(SpeechRecognitionError(error, true));
  }
}

void main() {
  test('Given a silent attempt, when the learner speaks again, then the '
      'on-device recogniser is asked first again', () async {
    final stt = _FailingStt('error_no_match');
    final service = SpeechToTextService(stt);
    await service.listen(localeId: 'de_DE');

    await service.listen(localeId: 'de_DE');

    expect(stt.onDeviceAsked, [true, false, true, false]);
  });

  test('Given no offline German on the device, when the learner speaks '
      'again, then only the online recogniser is asked', () async {
    final stt = _FailingStt('error_language_unavailable');
    final service = SpeechToTextService(stt);
    await service.listen(localeId: 'de_DE');

    await service.listen(localeId: 'de_DE');

    expect(stt.onDeviceAsked, [true, false, false]);
  });
}
