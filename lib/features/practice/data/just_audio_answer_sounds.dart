import 'dart:async';

import 'package:just_audio/just_audio.dart';

import 'package:stufe/features/practice/domain/services/answer_sounds.dart';

/// Plays `assets/sounds/<name>.wav` (written by `tool/make_ui_sounds.py`).
///
/// One player per sound, loaded on first use. The players never take audio
/// focus, so a sound mixes with the spoken answer instead of pausing it.
final class JustAudioAnswerSounds implements AnswerSounds {
  final _players = <AnswerSound, Future<AudioPlayer>>{};

  static String assetFor(AnswerSound sound) =>
      'assets/sounds/${sound.name}.wav';

  Future<AudioPlayer> _load(AnswerSound sound) async {
    final p = AudioPlayer(handleAudioSessionActivation: false);
    await p.setAsset(assetFor(sound));
    return p;
  }

  @override
  void play(AnswerSound sound) {
    unawaited(() async {
      try {
        final p = await (_players[sound] ??= _load(sound));
        await p.seek(Duration.zero);
        await p.play();
      } on Object {
        // A missing or broken sound must never interrupt practice.
        _players.remove(sound)?.ignore();
      }
    }());
  }
}
