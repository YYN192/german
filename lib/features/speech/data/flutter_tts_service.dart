import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'package:stufe/features/speech/domain/services/text_to_speech.dart';

/// Android system TTS through `flutter_tts` (§7.1).
final class FlutterTtsService implements TextToSpeech {
  FlutterTtsService([FlutterTts? tts]) : _tts = tts ?? FlutterTts();

  static const _intentChannel = MethodChannel('dev.yyn192.stufe/intents');

  final FlutterTts _tts;
  TtsVoice? _voice;
  double _rate = 0.5;
  bool _ready = false;

  Future<void> _prepare() async {
    if (_ready) {
      return;
    }
    _ready = true;
    // awaitSpeakCompletion lets the response timer exclude playback.
    await _tts.awaitSpeakCompletion(true);
    await _tts.setLanguage('de-DE');
  }

  @override
  Future<TtsStatus> check() async {
    try {
      await _prepare();
      final available = await _tts.isLanguageAvailable('de-DE');
      final raw = await _tts.getVoices;
      final voices = <TtsVoice>[];
      if (raw is List) {
        for (final v in raw) {
          if (v is Map) {
            final name = v['name']?.toString();
            final locale = v['locale']?.toString();
            if (name != null &&
                locale != null &&
                locale.toLowerCase().startsWith('de')) {
              voices.add(TtsVoice(name: name, locale: locale));
            }
          }
        }
      }
      voices.sort((a, b) => a.name.compareTo(b.name));
      return TtsStatus(
        germanAvailable: available == true || voices.isNotEmpty,
        voices: voices,
      );
    } on Object {
      return TtsStatus.unavailable;
    }
  }

  @override
  Future<void> configure({TtsVoice? voice, required double rate}) async {
    _voice = voice;
    _rate = rate;
  }

  @override
  Future<void> speak(String text, {double? rate, TtsVoice? voice}) async {
    try {
      await _prepare();
      await _tts.stop();
      final v = voice ?? _voice;
      if (v != null) {
        await _tts.setVoice({'name': v.name, 'locale': v.locale});
      } else {
        await _tts.setLanguage('de-DE');
      }
      await _tts.setSpeechRate(rate ?? _rate);
      await _tts.speak(text);
    } on Object {
      // Audio is optional: the app stays usable without it (§7.1).
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } on Object {
      // ignore
    }
  }

  @override
  Future<bool> openSettings() async {
    try {
      final ok = await _intentChannel.invokeMethod<bool>('openTtsSettings');
      return ok ?? false;
    } on Object {
      return false;
    }
  }
}
