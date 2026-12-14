import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/speech/domain/services/bundled_speech.dart';
import 'package:stufe/features/speech/domain/services/speech_recognizer.dart';
import 'package:stufe/features/speech/domain/services/text_to_speech.dart';

final class SpeechAvailability extends Equatable {
  const SpeechAvailability({
    this.checked = false,
    this.tts = TtsStatus.unavailable,
    this.recognizer = const RecognizerState(RecognizerStatus.unknown),
    this.bundledVoices = const [],
    this.source = SpeechSource.phone,
  });

  final bool checked;
  final TtsStatus tts;
  final RecognizerState recognizer;

  /// Voices bundled with the app; empty when none ship.
  final List<BundledVoice> bundledVoices;

  /// The source chosen in Settings.
  final SpeechSource source;

  /// Bundled audio can be chosen in Settings.
  bool get bundledAvailable => bundledVoices.isNotEmpty;

  /// Course audio comes from the bundled clips.
  bool get usesBundled => source == SpeechSource.bundled && bundledAvailable;

  /// German audio is possible (phone voice, or bundled clips in use).
  bool get germanTts => tts.germanAvailable || usesBundled;

  /// Voices available for rotation in listening drills.
  int get voiceCount => usesBundled ? bundledVoices.length : tts.voices.length;

  /// The "German voice not installed" banner (§7.1).
  bool get showTtsBanner => checked && !germanTts;

  /// Speaking steps are offered unless we know they cannot work.
  bool get speakingPossible =>
      recognizer.status == RecognizerStatus.unknown ||
      recognizer.status == RecognizerStatus.ready;

  SpeechAvailability copyWith({
    bool? checked,
    TtsStatus? tts,
    RecognizerState? recognizer,
    List<BundledVoice>? bundledVoices,
    SpeechSource? source,
  }) => SpeechAvailability(
    checked: checked ?? this.checked,
    tts: tts ?? this.tts,
    recognizer: recognizer ?? this.recognizer,
    bundledVoices: bundledVoices ?? this.bundledVoices,
    source: source ?? this.source,
  );

  @override
  List<Object?> get props => [checked, tts, recognizer, bundledVoices, source];
}

/// TTS/STT availability plus the one place that speaks (so voice, rate and
/// voice rotation follow the settings everywhere). With "Stufe voices"
/// chosen, text that has a bundled clip plays the clip; everything else
/// (own cards) still goes to the phone's engine.
class SpeechAvailabilityCubit extends Cubit<SpeechAvailability> {
  SpeechAvailabilityCubit({
    required this._tts,
    required this._recognizer,
    this._bundled = const NoBundledSpeech(),
    Rng? rng,
  }) : _rng = rng ?? Rng(),
       super(const SpeechAvailability());

  final TextToSpeech _tts;
  final SpeechRecognizer _recognizer;
  final BundledSpeech _bundled;
  final Rng _rng;
  Settings _settings = const Settings();

  /// Rates used for minimal-pair trials (§5 E11).
  static const variedRates = [0.40, 0.50, 0.55];

  /// Playback speed of a bundled clip for a phone-engine rate setting:
  /// the default normal rate (0.5) plays at 1.0, the default slow rate
  /// (0.35) at 0.8. Pitch is kept (time-stretch).
  static double bundledSpeed(double rate, {bool slow = false}) {
    final speed = slow
        ? (0.8 * rate / 0.35).clamp(0.6, 1.0)
        : (rate / 0.5).clamp(0.7, 1.3);
    return (speed * 100).round() / 100;
  }

  Future<void> check() async {
    final results = await Future.wait([_tts.check(), _bundled.load()]);
    emit(
      state.copyWith(
        checked: true,
        tts: results[0] as TtsStatus,
        bundledVoices: results[1] as List<BundledVoice>,
      ),
    );
    await _applySettings();
  }

  Future<void> updateSettings(Settings settings) async {
    _settings = settings;
    if (settings.speechSource != state.source) {
      emit(state.copyWith(source: settings.speechSource));
    }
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

  /// Bundled voices with a clip for [text], or empty when the phone's
  /// engine must speak it.
  List<String> _clipVoices(String text) =>
      state.usesBundled ? _bundled.voicesFor(text) : const [];

  /// Speaks German [text]; completes when playback ends. No-op without a
  /// German voice.
  Future<void> speak(String text, {bool slow = false}) async {
    if (!state.germanTts || text.trim().isEmpty) {
      return;
    }
    final rate = slow ? _settings.slowRate : _settings.normalRate;
    final clipVoices = _clipVoices(text);
    if (clipVoices.isNotEmpty) {
      await _bundled.play(
        text,
        voiceId: clipVoices.first,
        speed: bundledSpeed(rate, slow: slow),
      );
      return;
    }
    if (state.tts.germanAvailable) {
      await _tts.speak(text, rate: rate);
    }
  }

  /// A random German voice and a rate from {0.40, 0.50, 0.55}
  /// (high-variability training, R7).
  Future<void> speakVaried(String text) async {
    if (!state.germanTts) {
      return;
    }
    final clipVoices = _clipVoices(text);
    if (clipVoices.isNotEmpty) {
      final voiceId = _settings.varyVoices && clipVoices.length > 1
          ? _rng.pick(clipVoices)
          : clipVoices.first;
      await _bundled.play(
        text,
        voiceId: voiceId,
        speed: bundledSpeed(_rng.pick(variedRates)),
      );
      return;
    }
    if (!state.tts.germanAvailable) {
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

  Future<void> stop() async {
    await Future.wait([_tts.stop(), _bundled.stop()]);
  }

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

  /// Forgets a refusal, so the next 🎤 tap asks Android again.
  void retryRecognizer() => emit(
    state.copyWith(recognizer: const RecognizerState(RecognizerStatus.unknown)),
  );

  Future<String> listen({void Function(String partial)? onPartial}) async {
    final r = await ensureRecognizer();
    if (r.status != RecognizerStatus.ready) {
      return '';
    }
    return _recognizer.listen(localeId: r.localeId!, onPartial: onPartial);
  }

  @override
  Future<void> close() async {
    await stop();
    return super.close();
  }
}
