import 'dart:async';

import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'package:stufe/features/speech/domain/services/speech_recognizer.dart';

/// Android system speech recogniser through `speech_to_text` (§7.2).
///
/// Nothing is sent anywhere by Stufe, but the system recogniser may use an
/// online service: [listen] retries without `onDevice` after any failed
/// attempt, and the plugin itself uses the default recogniser where the
/// phone has no on-device one. Kept and disclosed (DECISIONS, 2026-12-14).
final class SpeechToTextService implements SpeechRecognizer {
  SpeechToTextService([SpeechToText? stt]) : _stt = stt ?? SpeechToText();

  final SpeechToText _stt;
  bool _onDeviceFailed = false;

  /// Errors that mean the on-device recogniser has no German. Silence or a
  /// miss must not switch every later attempt online: in airplane mode
  /// that broke speaking for the rest of the run (#9).
  static const _noOfflineGerman = {
    'error_language_not_supported',
    'error_language_unavailable',
  };

  @override
  Future<RecognizerState> initialize() async {
    try {
      // Requests RECORD_AUDIO the first time (first 🎤 tap, not at launch).
      final ok = await _stt.initialize();
      if (!ok) {
        final permitted = await _stt.hasPermission;
        return RecognizerState(
          permitted ? RecognizerStatus.unavailable : RecognizerStatus.denied,
        );
      }
      final locales = await _stt.locales();
      final german = locales
          .where((l) => l.localeId.toLowerCase().startsWith('de'))
          .toList();
      if (german.isEmpty) {
        return const RecognizerState(RecognizerStatus.noGerman);
      }
      final preferred = german.firstWhere(
        (l) => l.localeId.replaceAll('-', '_') == 'de_DE',
        orElse: () => german.first,
      );
      return RecognizerState(
        RecognizerStatus.ready,
        localeId: preferred.localeId,
      );
    } on Object {
      return const RecognizerState(RecognizerStatus.unavailable);
    }
  }

  @override
  Future<String> listen({
    required String localeId,
    void Function(String partial)? onPartial,
  }) async {
    final attempt = await _listenOnce(
      localeId,
      onDevice: !_onDeviceFailed,
      onPartial: onPartial,
    );
    if (attempt.failed && !_onDeviceFailed) {
      // Retry once without onDevice; remember it only when German is
      // missing on the device.
      _onDeviceFailed = _noOfflineGerman.contains(attempt.error);
      return (await _listenOnce(
        localeId,
        onDevice: false,
        onPartial: onPartial,
      )).text;
    }
    return attempt.text;
  }

  Future<({String text, bool failed, String? error})> _listenOnce(
    String localeId, {
    required bool onDevice,
    void Function(String partial)? onPartial,
  }) async {
    final done = Completer<({String text, bool failed, String? error})>();
    var last = '';
    void finish({required bool failed, String? error}) {
      if (!done.isCompleted) {
        done.complete((text: last, failed: failed, error: error));
      }
    }

    _stt
      ..errorListener = (error) {
        finish(failed: last.isEmpty, error: error.errorMsg);
      }
      ..statusListener = (status) {
        if (status == SpeechToText.doneStatus ||
            status == SpeechToText.notListeningStatus) {
          Future<void>.delayed(
            const Duration(milliseconds: 300),
            () => finish(failed: false),
          );
        }
      };
    try {
      await _stt.listen(
        onResult: (SpeechRecognitionResult r) {
          last = r.recognizedWords;
          onPartial?.call(last);
          if (r.finalResult) {
            finish(failed: false);
          }
        },
        listenOptions: SpeechListenOptions(
          listenMode: ListenMode.dictation,
          partialResults: true,
          onDevice: onDevice,
          cancelOnError: true,
          localeId: localeId,
          listenFor: const Duration(seconds: 6),
          pauseFor: const Duration(seconds: 2),
        ),
      );
    } on Object {
      finish(failed: true);
    }
    return done.future.timeout(
      const Duration(seconds: 9),
      onTimeout: () => (text: last, failed: false, error: null),
    );
  }

  @override
  Future<void> stop() async {
    try {
      await _stt.stop();
    } on Object {
      // ignore
    }
  }
}
