import 'package:drift/native.dart';
import 'package:stufe/app/bootstrap.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/db/app_database.dart';
import 'package:stufe/features/speech/domain/services/speech_recognizer.dart';
import 'package:stufe/features/speech/domain/services/text_to_speech.dart';

import 'content_fixture.dart';

/// Records what would have been spoken (§7.3).
final class FakeTts implements TextToSpeech {
  FakeTts({this.status = const TtsStatus(germanAvailable: true)});

  TtsStatus status;
  final spoken = <String>[];
  final rates = <double?>[];
  final voices = <TtsVoice?>[];
  bool settingsOpened = false;

  @override
  Future<TtsStatus> check() async => status;

  @override
  Future<void> configure({TtsVoice? voice, required double rate}) async {}

  @override
  Future<void> speak(String text, {double? rate, TtsVoice? voice}) async {
    spoken.add(text);
    rates.add(rate);
    voices.add(voice);
  }

  @override
  Future<void> stop() async {}

  @override
  Future<bool> openSettings() async {
    settingsOpened = true;
    return true;
  }
}

/// Returns scripted transcripts (§7.3).
final class FakeRecognizer implements SpeechRecognizer {
  FakeRecognizer({
    this.state = const RecognizerState(
      RecognizerStatus.ready,
      localeId: 'de_DE',
    ),
    List<String>? transcripts,
  }) : transcripts = transcripts ?? [];

  RecognizerState state;
  final List<String> transcripts;
  int initCalls = 0;

  @override
  Future<RecognizerState> initialize() async {
    initCalls++;
    return state;
  }

  @override
  Future<String> listen({
    required String localeId,
    void Function(String partial)? onPartial,
  }) async => transcripts.isEmpty ? '' : transcripts.removeAt(0);

  @override
  Future<void> stop() async {}
}

/// Configures the real app with an in-memory database, content from disk
/// and fake speech. Returns the fakes for assertions.
Future<({FakeTts tts, FakeRecognizer stt, AppDatabase db, FakeClock clock})>
setUpApp({FakeTts? tts, FakeRecognizer? stt, DateTime? now}) async {
  final db = AppDatabase(NativeDatabase.memory());
  final t = tts ?? FakeTts();
  final r = stt ?? FakeRecognizer();
  final clock = FakeClock(now ?? DateTime.utc(2026, 10, 1, 8));
  await configureDependencies(
    database: db,
    content: FileContentDataSource(),
    tts: t,
    recognizer: r,
    clock: clock,
    enableFuzzing: false,
  );
  final error = await bootstrap();
  if (error != null) {
    throw StateError(error);
  }
  return (tts: t, stt: r, db: db, clock: clock);
}
