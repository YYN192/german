import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

import 'package:stufe/features/speech/domain/services/bundled_speech.dart';

/// Plays the clips in `assets/audio/` (Ogg Opus, listed in
/// `assets/audio/manifest.json`, rendered by `tool/tts/render.sh`).
///
/// One player, created on first use; ExoPlayer decodes Opus on every
/// supported Android version and keeps the pitch when the speed changes.
final class JustAudioBundledSpeech implements BundledSpeech {
  JustAudioBundledSpeech({AssetBundle? bundle, AudioPlayer Function()? player})
    : _bundle = bundle ?? rootBundle,
      _newPlayer = player ?? AudioPlayer.new;

  static const _dir = 'assets/audio';

  final AssetBundle _bundle;
  final AudioPlayer Function() _newPlayer;
  AudioPlayer? _player;

  /// Manifest key → voice id → asset path below [_dir].
  Map<String, Map<String, String>> _clips = const {};
  List<String> _voiceOrder = const [];

  @override
  Future<List<BundledVoice>> load() async {
    try {
      final raw = await _bundle.loadString('$_dir/manifest.json');
      final manifest = parseManifest(raw);
      _clips = manifest.clips;
      _voiceOrder = [for (final v in manifest.voices) v.id];
      return manifest.voices;
    } on Object {
      // No audio bundled (or a broken manifest): the phone voice remains.
      _clips = const {};
      return const [];
    }
  }

  @override
  List<String> voicesFor(String text) {
    final clips = _clips[bundledKey(text)];
    if (clips == null) {
      return const [];
    }
    return [
      for (final id in _voiceOrder)
        if (clips.containsKey(id)) id,
    ];
  }

  @override
  Future<void> play(
    String text, {
    required String voiceId,
    double speed = 1,
  }) async {
    final path = _clips[bundledKey(text)]?[voiceId];
    if (path == null) {
      return;
    }
    try {
      final player = _player ??= _newPlayer();
      // pause, not stop: stop releases the native player, and re-creating
      // it for every clip costs time on each tap.
      await player.pause();
      await player.setAsset('$_dir/$path');
      await player.setSpeed(speed);
      // Completes when the clip has played to the end (or was stopped).
      await player.play();
    } on Object {
      // Audio is optional: the app stays usable without it (§7.1).
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _player?.pause();
    } on Object {
      // ignore
    }
  }
}

/// Parsed `manifest.json`: voices (primary first) and clips per text.
final class BundledManifest {
  const BundledManifest(this.voices, this.clips);
  final List<BundledVoice> voices;
  final Map<String, Map<String, String>> clips;
}

/// Parses the manifest written by `tool/tts/render.py`. Throws
/// [FormatException] when it is not a version-1 manifest.
BundledManifest parseManifest(String raw) {
  final json = jsonDecode(raw);
  if (json is! Map<String, Object?> || json['version'] != 1) {
    throw const FormatException('Unsupported audio manifest');
  }
  final voices = <BundledVoice>[
    for (final v in json['voices']! as List<Object?>)
      if (v case {
        'id': final String id,
        'name': final String name,
        'primary': final bool primary,
      })
        BundledVoice(id: id, name: name, primary: primary),
  ]..sort((a, b) => (b.primary ? 1 : 0) - (a.primary ? 1 : 0));
  final clips = <String, Map<String, String>>{
    for (final MapEntry(:key, :value)
        in (json['clips']! as Map<String, Object?>).entries)
      bundledKey(key): {
        for (final MapEntry(key: voice, value: path)
            in (value! as Map<String, Object?>).entries)
          voice: path! as String,
      },
  };
  return BundledManifest(voices, clips);
}
