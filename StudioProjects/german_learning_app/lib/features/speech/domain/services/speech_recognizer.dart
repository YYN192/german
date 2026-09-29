import 'package:equatable/equatable.dart';

import 'package:stufe/core/text/normalize.dart';

enum RecognizerStatus {
  /// Not initialised yet (permission is requested on the first 🎤 tap).
  unknown,
  ready,

  /// No German recogniser on the device.
  noGerman,

  /// The microphone permission was denied.
  denied,

  /// No recogniser at all.
  unavailable,
}

final class RecognizerState extends Equatable {
  const RecognizerState(this.status, {this.localeId});

  final RecognizerStatus status;

  /// The German locale to listen with, e.g. `de_DE`.
  final String? localeId;

  @override
  List<Object?> get props => [status, localeId];
}

/// The device's speech recogniser behind a domain interface (§7.2, §7.3).
abstract interface class SpeechRecognizer {
  /// Initialises (requesting the microphone permission) and looks for a
  /// German locale.
  Future<RecognizerState> initialize();

  /// Listens once and returns the final transcript ('' if nothing heard).
  Future<String> listen({
    required String localeId,
    void Function(String partial)? onPartial,
  });

  Future<void> stop();
}

/// Whether a transcript matches one of the accepted answers: lowercase, no
/// punctuation, or the target contained as a whole phrase (recognisers add
/// filler words, §7.2).
bool transcriptMatches(String transcript, List<String> accepted) {
  final t = ' ${looseForm(transcript)} ';
  if (t.trim().isEmpty) {
    return false;
  }
  for (final a in accepted) {
    final target = looseForm(a);
    if (target.isEmpty) {
      continue;
    }
    if (t.trim() == target || t.contains(' $target ')) {
      return true;
    }
  }
  return false;
}
