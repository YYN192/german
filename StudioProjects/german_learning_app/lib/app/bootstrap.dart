import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:stufe/app/di.dart';
import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/speech/presentation/cubit/speech_availability_cubit.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';

/// Font licences show up under About → Licences.
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (family, file) in [
      ('Noto Sans', 'assets/fonts/OFL-NotoSans.txt'),
      ('Fraunces', 'assets/fonts/OFL-Fraunces.txt'),
    ]) {
      final text = await rootBundle.loadString(file);
      yield LicenseEntryWithLineBreaks([family], text);
    }
  });
}

/// After DI: load settings and content, detect orphans, check audio.
/// Returns an error message if the app cannot start.
Future<String?> bootstrap() async {
  await sl<SettingsCubit>().load();
  final store = sl<CurriculumStore>();
  final loaded = await store.load();
  if (loaded case Err(:final failure)) {
    return failure.message;
  }
  // Cards whose item disappeared are suspended, not deleted (§6.4).
  final orphans = await sl<StudyRepository>().suspendOrphans(
    store.current.items.map((i) => i.id).toSet(),
  );
  if (orphans case Ok(:final value) when value.isNotEmpty) {
    debugPrint('Suspended ${value.length} orphaned cards: $value');
  }
  final speech = sl<SpeechAvailabilityCubit>();
  unawaited(
    speech
        .updateSettings(sl<SettingsCubit>().state)
        .then((_) => speech.check()),
  );
  return null;
}
