import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/speech/domain/services/speech_recognizer.dart';
import 'package:stufe/features/speech/domain/services/text_to_speech.dart';

final class SpeechAvailability extends Equatable {
  const SpeechAvailability({
    this.checked = false,
    this.tts = TtsStatus.unavailable,
    this.recognizer = const RecognizerState(RecognizerStatus.unknown),
  });

  final bool checked;
  final TtsStatus tts;
  final RecognizerState recognizer;

  bool get germanTts => tts.germanAvailable;

  /// The "German voice not installed" banner (§7.1).
  bool get showTtsBanner => checked && !tts.germanAvailable;

  /// Speaking steps are offered unless we know they cannot work.
  bool get speakingPossible =>
      recognizer.status == RecognizerStatus.unknown ||
      recognizer.status == RecognizerStatus.ready;

  SpeechAvailability copyWith({
    bool? checked,
    TtsStatus? tts,
    RecognizerState? recognizer,
  }) => SpeechAvailability(
    checked: checked ?? this.checked,
    tts: tts ?? this.tts,
    recognizer: recognizer ?? this.recognizer,
  );

  @override
  List<Object?> get props => [checked, tts, recognizer];
}

/// TTS/STT availability plus the one place that speaks (so voice, rate and
/// voice rotation follow the settings everywhere).
class SpeechAvailabilityCubit extends Cubit<SpeechAvailability> {
  SpeechAvailabilityCubit({
    required this._tts,
    required this._recognizer,
    Rng? rng,
  }) : _rng = rng ?? Rng(),
       super(const SpeechAvailability());

  final TextToSpeech _tts;
  final SpeechRecognizer _recognizer;
  final Rng _rng;
  Settings _settings = const Settings();

  /// Rates used for minimal-pair trials (§5 E11).
  static const variedRates = [0.40, 0.50, 0.55];

  Future<void> check() async {
    final status = await _tts.check();
    emit(state.copyWith(checked: true, tts: status));
    await _applySettings();
  }

  Future<void> updateSettings(Settings settings) async {
    _settings = settings;
    await _applySettings();
  }

  TtsVoice? get _chosenVoice {
    final name = _settings.voiceName;
    if (name == null) {
      return null;
    }
    return state.tts.voices.where((v) => v.name == name).firstOrNull;
  }

  Future<void> _applySettings() =>
      _tts.configure(voice: _chosenVoice, rate: _settings.normalRate);

  /// Speaks German [text]; completes when playback ends. No-op without a
  /// German voice.
  Future<void> speak(String text, {bool slow = false}) async {
    if (!state.germanTts || text.trim().isEmpty) {
      return;
    }
    await _tts.speak(
      text,
      rate: slow ? _settings.slowRate : _settings.normalRate,
    );
  }

  /// A random installed German voice and a rate from {0.40, 0.50, 0.55}
  /// (high-variability training, R7).
  Future<void> speakVaried(String text) async {
    if (!state.germanTts) {
      return;
    }
    final voices = state.tts.voices;
    final voice = _settings.varyVoices && voices.length > 1
        ? _rng.pick(voices)
        : _chosenVoice;
    await _tts.speak(text, voice: voice, rate: _rng.pick(variedRates));
  }

  /// Speaks [parts] one after another with a pause (spelling dictation).
  Future<void> speakSequence(
    List<String> parts, {
    Duration gap = const Duration(milliseconds: 600),
  }) async {
    for (var i = 0; i < parts.length; i++) {
      await speak(parts[i]);
      if (i < parts.length - 1) {
        await Future<void>.delayed(gap);
      }
    }
  }

  Future<void> stop() => _tts.stop();

  Future<bool> openTtsSettings() => _tts.openSettings();

  /// First 🎤 tap: permission prompt + German locale lookup.
  Future<RecognizerState> ensureRecognizer() async {
    if (state.recognizer.status == RecognizerStatus.ready) {
      return state.recognizer;
    }
    final r = await _recognizer.initialize();
    emit(state.copyWith(recognizer: r));
    return r;
  }

  Future<String> listen({void Function(String partial)? onPartial}) async {
    final r = await ensureRecognizer();
    if (r.status != RecognizerStatus.ready) {
      return '';
    }
    return _recognizer.listen(localeId: r.localeId!, onPartial: onPartial);
  }

  Future<void> stopListening() => _recognizer.stop();

  @override
  Future<void> close() async {
    await _tts.stop();
    return super.close();
  }
}
