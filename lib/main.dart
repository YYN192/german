// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';

import 'package:stufe/app/app.dart';
import 'package:stufe/app/bootstrap.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/db/app_database.dart';
import 'package:stufe/features/backup/data/platform_backup_files.dart';
import 'package:stufe/features/content/data/datasources/asset_content_datasource.dart';
import 'package:stufe/features/practice/data/just_audio_answer_sounds.dart';
import 'package:stufe/features/settings/data/local_notification_reminder.dart';
import 'package:stufe/features/speech/data/flutter_tts_service.dart';
import 'package:stufe/features/speech/data/just_audio_bundled_speech.dart';
import 'package:stufe/features/speech/data/speech_to_text_service.dart';
import 'package:stufe/features/today/data/quick_actions_shortcuts.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  await configureDependencies(
    database: AppDatabase.open(),
    content: AssetContentDataSource(),
    tts: FlutterTtsService(),
    bundledSpeech: JustAudioBundledSpeech(),
    answerSounds: JustAudioAnswerSounds(),
    recognizer: SpeechToTextService(),
    backupFiles: const PlatformBackupFiles(),
    reminders: LocalNotificationReminder(),
    shortcuts: QuickActionsShortcuts(),
  );
  final error = await bootstrap();
  runApp(error == null ? const StufeApp() : ContentErrorApp(message: error));
}
