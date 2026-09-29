import 'package:equatable/equatable.dart';

/// An installed TTS voice.
final class TtsVoice extends Equatable {
  const TtsVoice({required this.name, required this.locale});

  final String name;

  /// e.g. `de-DE`.
  final String locale;

  @override
  List<Object?> get props => [name, locale];
}

/// What the device's text-to-speech can do for German.
final class TtsStatus extends Equatable {
  const TtsStatus({required this.germanAvailable, this.voices = const []});

  static const unavailable = TtsStatus(germanAvailable: false);

  final bool germanAvailable;

  /// Installed voices whose locale starts with `de`.
  final List<TtsVoice> voices;

  @override
  List<Object?> get props => [germanAvailable, voices];
}

/// The device's own TTS engine behind a domain interface (§7.3).
abstract interface class TextToSpeech {
  /// Checks German availability and lists German voices.
  Future<TtsStatus> check();

  /// Default voice and rate for [speak] (null voice = engine default).
  Future<void> configure({TtsVoice? voice, required double rate});

  /// Speaks German [text] and completes when playback ends. [rate] and
  /// [voice] override the defaults for this utterance (voice rotation).
  Future<void> speak(String text, {double? rate, TtsVoice? voice});

  Future<void> stop();

  /// Opens the system TTS settings; false if the intent is unavailable.
  Future<bool> openSettings();
}

/// Speaks nothing; used when German TTS is missing and in tests.
final class SilentTextToSpeech implements TextToSpeech {
  const SilentTextToSpeech();

  @override
  Future<TtsStatus> check() async => TtsStatus.unavailable;

  @override
  Future<void> configure({TtsVoice? voice, required double rate}) async {}

  @override
  Future<void> speak(String text, {double? rate, TtsVoice? voice}) async {}

  @override
  Future<void> stop() async {}

  @override
  Future<bool> openSettings() async => false;
}
