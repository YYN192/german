import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:stufe/app/di.dart';
import 'package:stufe/core/events/progress_changes.dart';
import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/content/domain/usecases/user_card_usecases.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/speech/presentation/cubit/speech_availability_cubit.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';
import 'package:stufe/features/today/domain/usecases/refresh_reminders.dart';

/// Font licences show up under About → Licences.
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (family, file) in [
      (
        'Stufe Serif (from Source Serif 4)',
        'assets/fonts/OFL-SourceSerif4.txt',
      ),
      ('Stufe Sans (Source Sans 3)', 'assets/fonts/OFL-SourceSans3.txt'),
    ]) {
      final text = await rootBundle.loadString(file);
      yield LicenseEntryWithLineBreaks([family], text);
    }
    // The optional "Stufe voices" (assets/audio, tool/tts/render.sh).
    yield const LicenseEntryWithLineBreaks(
      ['Stufe voices (German audio)'],
      '''
German speech audio generated with Qwen3-TTS (Qwen team, Alibaba Cloud), licensed under the Apache License, Version 2.0. The voices are synthetic; they do not imitate any real person.''',
    );
  });
}

/// After DI: load settings and content, detect orphans, check audio.
/// Returns an error message if the app cannot start.
Future<String?> bootstrap() async {
  // Settings (database) and content (assets + background parse) do not
  // depend on each other.
  final (_, loaded) = await (
    sl<SettingsCubit>().load(),
    sl<CurriculumStore>().load(),
  ).wait;
  if (loaded case Err(:final failure)) {
    return failure.message;
  }
  await sl<LoadUserItems>()();
  await _suspendOrphans();
  final settings = sl<SettingsCubit>().state;
  if (settings.reminderEnabled) {
    // Reschedule with today's numbers; also keeps the reminder right after
    // a time-zone change or an app update.
    unawaited(_applyReminder());
  }
  // After every session the reminders carry the new numbers.
  sl<ProgressChanges>().stream.listen((_) => unawaited(_applyReminder()));
  final speech = sl<SpeechAvailabilityCubit>();
  unawaited(
    speech
        .updateSettings(sl<SettingsCubit>().state)
        .then((_) => speech.check()),
  );
  return null;
}

/// Cards whose item disappeared are suspended, not deleted (§6.4).
Future<void> _suspendOrphans() async {
  final store = sl<CurriculumStore>();
  final orphans = await sl<StudyRepository>().suspendOrphans(
    store.current.items.map((i) => i.id).toSet(),
  );
  if (orphans case Ok(:final value) when value.isNotEmpty) {
    debugPrint('Suspended ${value.length} orphaned cards: $value');
  }
}

Future<void> _applyReminder() async {
  try {
    await sl<RefreshReminders>()();
  } on Exception catch (e) {
    // A reminder must never keep the app from working.
    debugPrint('Reminder not scheduled: $e');
  }
}

/// After an import or a reset: reload settings, re-check orphans,
/// re-apply speech and reminder settings, and refresh every screen.
Future<void> reloadAfterDataChange() async {
  final settings = sl<SettingsCubit>();
  await settings.load();
  // An imported backup brings its own cards.
  await sl<LoadUserItems>()();
  await _suspendOrphans();
  await sl<SpeechAvailabilityCubit>().updateSettings(settings.state);
  await _applyReminder();
  sl<ProgressChanges>().notify();
}
