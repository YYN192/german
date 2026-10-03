import 'package:equatable/equatable.dart';

/// A voice whose clips ship inside the app ("Stufe voices").
final class BundledVoice extends Equatable {
  const BundledVoice({
    required this.id,
    required this.name,
    required this.primary,
  });

  /// Stable id used in the manifest, e.g. `de-m1`.
  final String id;

  /// Display name, e.g. `Jonas`.
  final String name;

  /// The primary voice has a clip for every course string; the others
  /// only for the rotation set (minimal pairs, letter names).
  final bool primary;

  @override
  List<Object?> get props => [id, name, primary];
}

/// Pre-rendered German audio bundled with the app, the optional
/// alternative to the phone's voice (docs/TTS_DECISION.md).
abstract interface class BundledSpeech {
  /// Reads the clip index. Empty when no audio is bundled.
  Future<List<BundledVoice>> load();

  /// Ids of the voices that have a clip for [text], primary first.
  List<String> voicesFor(String text);

  /// Plays the clip of [text] in [voiceId] at [speed] (pitch kept) and
  /// completes when playback ends.
  Future<void> play(String text, {required String voiceId, double speed});

  Future<void> stop();
}

/// The manifest key for [text]: trimmed, whitespace runs collapsed. The
/// render script (tool/tts/render.py) builds keys the same way.
String bundledKey(String text) => text.trim().replaceAll(RegExp(r'\s+'), ' ');

/// No bundled audio; used in tests and when the manifest is missing.
final class NoBundledSpeech implements BundledSpeech {
  const NoBundledSpeech();

  @override
  Future<List<BundledVoice>> load() async => const [];

  @override
  List<String> voicesFor(String text) => const [];

  @override
  Future<void> play(
    String text, {
    required String voiceId,
    double speed = 1,
  }) async {}

  @override
  Future<void> stop() async {}
}
