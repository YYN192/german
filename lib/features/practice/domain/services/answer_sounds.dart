/// The short sounds that go with a verdict and the end of a session
/// (DECISIONS → "Motion, vibration and sound"). Off with Settings →
/// Answer sounds.
enum AnswerSound { correct, almost, wrong, finished }

abstract interface class AnswerSounds {
  /// Starts [sound] and returns at once; failures are silent, since the
  /// verdict is also shown and felt.
  void play(AnswerSound sound);
}

/// Tests and platforms without audio.
final class NoAnswerSounds implements AnswerSounds {
  const NoAnswerSounds();

  @override
  void play(AnswerSound sound) {}
}
