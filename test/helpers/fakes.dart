import 'package:drift/native.dart';
import 'package:stufe/app/bootstrap.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/db/app_database.dart';
import 'package:stufe/features/backup/domain/services/backup_files.dart';
import 'package:stufe/features/content/data/datasources/asset_content_datasource.dart';
import 'package:stufe/features/practice/domain/services/answer_sounds.dart';
import 'package:stufe/features/settings/domain/services/reminder_scheduler.dart';
import 'package:stufe/features/speech/domain/services/bundled_speech.dart';
import 'package:stufe/features/speech/domain/services/speech_recognizer.dart';
import 'package:stufe/features/speech/domain/services/text_to_speech.dart';
import 'package:stufe/features/today/domain/services/app_shortcuts.dart';

import 'content_fixture.dart';

/// Records what would have been spoken (§7.3).
final class FakeTts implements TextToSpeech {
  FakeTts({this.status = const TtsStatus(germanAvailable: true)});

  TtsStatus status;
  final spoken = <String>[];
  final rates = <double?>[];
  final voices = <TtsVoice?>[];
  bool settingsOpened = false;
  int configured = 0;

  @override
  Future<TtsStatus> check() async => status;

  @override
  Future<void> configure({TtsVoice? voice, required double rate}) async {
    configured++;
  }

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

/// Bundled clips for a fixed set of texts; records what played.
final class FakeBundledSpeech implements BundledSpeech {
  FakeBundledSpeech({
    this.voices = const [
      BundledVoice(id: 'de-m1', name: 'Jonas', primary: true),
      BundledVoice(id: 'de-f1', name: 'Lena', primary: false),
    ],
    this.clips = const {},
  });

  final List<BundledVoice> voices;

  /// Text → voice ids with a clip (primary first).
  final Map<String, List<String>> clips;
  final played = <(String text, String voice, double speed)>[];
  int stops = 0;

  @override
  Future<List<BundledVoice>> load() async => voices;

  @override
  List<String> voicesFor(String text) => clips[bundledKey(text)] ?? const [];

  @override
  Future<void> play(
    String text, {
    required String voiceId,
    double speed = 1,
  }) async {
    played.add((text, voiceId, speed));
  }

  @override
  Future<void> stop() async {
    stops++;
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

/// Records backups instead of opening the share sheet or dialogs.
final class FakeBackupFiles implements BackupFiles {
  final shared = <(String, String)>[];
  final saved = <(String, String)>[];

  /// What `pick` returns next (null = cancelled).
  String? toPick;
  bool saveAccepted = true;

  @override
  Future<void> share(String fileName, String contents) async =>
      shared.add((fileName, contents));

  @override
  Future<bool> saveToDevice(String fileName, String contents) async {
    if (saveAccepted) {
      saved.add((fileName, contents));
    }
    return saveAccepted;
  }

  @override
  Future<String?> pick() async => toPick;
}

/// Records the scheduled reminder.
/// Captures the shortcut handler so a test can "long-press the icon".
final class FakeShortcuts implements AppShortcuts {
  void Function(String type)? handler;

  @override
  Future<void> install(void Function(String type) onAction) async =>
      handler = onAction;
}

final class FakeReminders implements ReminderScheduler {
  bool granted = true;

  /// What is scheduled now (empty when cancelled or never scheduled).
  List<ScheduledReminder> scheduled = const [];
  int calls = 0;

  /// Local minutes of the day of the first reminder, or null.
  int? get scheduledAt {
    if (scheduled.isEmpty) {
      return null;
    }
    final t = scheduled.first.atUtc.toLocal();
    return t.hour * 60 + t.minute;
  }

  @override
  Future<bool> requestPermission() async => granted;

  @override
  Future<void> schedule(List<ScheduledReminder> reminders) async {
    calls++;
    scheduled = reminders;
  }

  @override
  Future<void> cancel() async {
    calls++;
    scheduled = const [];
  }

  /// What the app does when a reminder is tapped.
  void Function()? opened;

  @override
  Future<void> onOpened(void Function() handler) async => opened = handler;
}

AppDatabase? _lastDb;

typedef TestApp = ({
  FakeTts tts,
  FakeRecognizer stt,
  AppDatabase db,
  FakeClock clock,
  FakeBackupFiles files,
  FakeReminders reminders,
});

/// Configures the real app with an in-memory database, content from disk
/// and fake platform services. Returns the fakes for assertions.
Future<TestApp> setUpApp({
  FakeTts? tts,
  FakeRecognizer? stt,
  DateTime? now,
  AppDatabase? database,
  ContentDataSource? content,
  AppShortcuts shortcuts = const NoShortcuts(),
}) async {
  // One app per test: close the previous test's database first, so drift
  // never sees two open instances (and timing tests aren't skewed by
  // leaked executors).
  await _lastDb?.close();
  final db = database ?? AppDatabase(NativeDatabase.memory());
  _lastDb = db;
  final t = tts ?? FakeTts();
  final r = stt ?? FakeRecognizer();
  final files = FakeBackupFiles();
  final reminders = FakeReminders();
  final clock = FakeClock(now ?? DateTime.utc(2026, 10, 1, 8));
  await configureDependencies(
    database: db,
    content: content ?? FileContentDataSource(),
    tts: t,
    recognizer: r,
    backupFiles: files,
    reminders: reminders,
    shortcuts: shortcuts,
    clock: clock,
    enableFuzzing: false,
  );
  final error = await bootstrap();
  if (error != null) {
    throw StateError(error);
  }
  return (
    tts: t,
    stt: r,
    db: db,
    clock: clock,
    files: files,
    reminders: reminders,
  );
}

/// Records which answer sounds were played.
final class FakeAnswerSounds implements AnswerSounds {
  final played = <AnswerSound>[];

  @override
  void play(AnswerSound sound) => played.add(sound);
}
