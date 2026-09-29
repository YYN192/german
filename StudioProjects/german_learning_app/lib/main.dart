import 'package:flutter/material.dart';

import 'package:stufe/app/app.dart';
import 'package:stufe/app/bootstrap.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/db/app_database.dart';
import 'package:stufe/features/content/data/datasources/asset_content_datasource.dart';
import 'package:stufe/features/speech/data/flutter_tts_service.dart';
import 'package:stufe/features/speech/data/speech_to_text_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  await configureDependencies(
    database: AppDatabase.open(),
    content: AssetContentDataSource(),
    tts: FlutterTtsService(),
    recognizer: SpeechToTextService(),
  );
  final error = await bootstrap();
  runApp(error == null ? const StufeApp() : ContentErrorApp(message: error));
}
