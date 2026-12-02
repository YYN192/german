import 'package:get_it/get_it.dart';
import 'package:stufe/app/bootstrap.dart';
import 'package:stufe/core/events/progress_changes.dart';
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/db/app_database.dart';
import 'package:stufe/features/backup/data/backup_repository_impl.dart';
import 'package:stufe/features/backup/domain/repositories/backup_repository.dart';
import 'package:stufe/features/backup/domain/services/backup_files.dart';
import 'package:stufe/features/backup/domain/usecases/backup_usecases.dart';
import 'package:stufe/features/backup/presentation/cubit/backup_cubit.dart';
import 'package:stufe/features/content/data/datasources/asset_content_datasource.dart';
import 'package:stufe/features/content/data/repositories/content_repository_impl.dart';
import 'package:stufe/features/content/data/repositories/user_items_repository_impl.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/repositories/content_repository.dart';
import 'package:stufe/features/content/domain/repositories/user_items_repository.dart';
import 'package:stufe/features/content/domain/usecases/user_card_usecases.dart';
import 'package:stufe/features/learn/presentation/cubit/course_cubit.dart';
import 'package:stufe/features/library/presentation/cubit/library_cubit.dart';
import 'package:stufe/features/library/presentation/cubit/my_card_cubit.dart';
import 'package:stufe/features/library/presentation/cubit/sound_lab_cubit.dart';
import 'package:stufe/features/library/presentation/cubit/word_detail_cubit.dart';
import 'package:stufe/features/practice/domain/generators/exercise_factory.dart';
import 'package:stufe/features/practice/domain/services/answer_sounds.dart';
import 'package:stufe/features/practice/domain/services/exercise_picker.dart';
import 'package:stufe/features/practice/domain/usecases/session_usecases.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/progress/presentation/cubit/progress_cubit.dart';
import 'package:stufe/features/settings/data/settings_repository_impl.dart';
import 'package:stufe/features/settings/domain/repositories/settings_repository.dart';
import 'package:stufe/features/settings/domain/services/reminder_scheduler.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/speech/domain/services/bundled_speech.dart';
import 'package:stufe/features/speech/domain/services/speech_recognizer.dart';
import 'package:stufe/features/speech/domain/services/text_to_speech.dart';
import 'package:stufe/features/speech/presentation/cubit/speech_availability_cubit.dart';
import 'package:stufe/features/srs/data/retention_aware_scheduler.dart';
import 'package:stufe/features/srs/data/study_repository_impl.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';
import 'package:stufe/features/srs/domain/services/facet_unlocker.dart';
import 'package:stufe/features/srs/domain/services/spaced_repetition_scheduler.dart';
import 'package:stufe/features/srs/domain/usecases/srs_usecases.dart';
import 'package:stufe/features/today/domain/services/app_shortcuts.dart';
import 'package:stufe/features/today/domain/usecases/quick_limit.dart';
import 'package:stufe/features/today/domain/usecases/refresh_reminders.dart';
import 'package:uuid/uuid.dart';

final sl = GetIt.instance;

/// Topics that teach gender rules (their gender facets unlock eagerly).
Set<String> genderRuleTopics(Curriculum c) => {
  for (final r in c.itemsOfType<GenderRule>())
    if (r.gender != null) ...r.topicIds,
};

/// Topics that are (almost) all verbs: blocked conjugation practice. The
/// Perfekt topic is all verbs too, but practises the Perfekt, not the table.
Set<String> verbTopics(Curriculum c) => {
  for (final t in c.topics)
    if (t.id != perfektTopicId && _mostlyVerbs(c.itemsInTopic(t.id))) t.id,
};

bool _mostlyVerbs(List<ContentItem> items) {
  final scheduled = items.where((i) => !i.isTransferOnly).toList();
  if (scheduled.isEmpty) {
    return false;
  }
  final verbs = scheduled.whereType<Verb>().length;
  return verbs / scheduled.length >= 0.8;
}

/// Registers every dependency, grouped per feature (§6.2).
Future<void> configureDependencies({
  required AppDatabase database,
  required ContentDataSource content,
  required TextToSpeech tts,
  required SpeechRecognizer recognizer,
  BundledSpeech bundledSpeech = const NoBundledSpeech(),
  AnswerSounds answerSounds = const NoAnswerSounds(),
  required BackupFiles backupFiles,
  required ReminderScheduler reminders,
  AppShortcuts shortcuts = const NoShortcuts(),
  Clock clock = const SystemClock(),
  bool enableFuzzing = true,
}) async {
  await sl.reset();

  // Core
  sl
    ..registerSingleton<AppDatabase>(database)
    ..registerSingleton<Clock>(clock)
    ..registerSingleton<Uuid>(const Uuid())
    ..registerSingleton<ProgressChanges>(
      ProgressChanges(),
      dispose: (c) => c.dispose(),
    );

  // Content
  sl
    ..registerLazySingleton<ContentRepository>(
      () => ContentRepositoryImpl(content),
    )
    ..registerLazySingleton<CurriculumStore>(
      () => CurriculumStore(sl<ContentRepository>()),
    )
    ..registerLazySingleton<UserItemsRepository>(
      () => UserItemsRepositoryImpl(sl<AppDatabase>()),
    )
    ..registerFactory(() => LoadUserItems(sl(), sl()))
    ..registerFactory(
      () => SaveUserCard(sl(), sl(), sl(), sl(), () => sl<Uuid>().v4()),
    )
    ..registerFactory(() => DeleteUserCard(sl(), sl()));

  // Settings
  sl
    ..registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(sl<AppDatabase>()),
    )
    ..registerLazySingleton<SettingsCubit>(
      () => SettingsCubit(sl<SettingsRepository>()),
    )
    ..registerSingleton<ReminderScheduler>(reminders)
    ..registerSingleton<AppShortcuts>(shortcuts);

  // Backup
  sl
    ..registerSingleton<BackupFiles>(backupFiles)
    ..registerLazySingleton<BackupRepository>(
      () => BackupRepositoryImpl(sl<AppDatabase>()),
    )
    ..registerFactory(() => ExportBackup(sl(), sl()))
    ..registerFactory(ReadBackup.new)
    ..registerFactory(() => RestoreBackup(sl()))
    ..registerFactory(
      () => BackupCubit(
        export: sl(),
        read: sl(),
        restore: sl(),
        files: sl(),
        contentVersion: () => sl<CurriculumStore>().current.contentVersion,
        resetProgress: () => sl<StudyRepository>().resetAll(),
        afterChange: reloadAfterDataChange,
      ),
    );

  // Speech
  sl
    ..registerSingleton<TextToSpeech>(tts)
    ..registerSingleton<BundledSpeech>(bundledSpeech)
    ..registerSingleton<AnswerSounds>(answerSounds)
    ..registerSingleton<SpeechRecognizer>(recognizer)
    ..registerLazySingleton<SpeechAvailabilityCubit>(
      () => SpeechAvailabilityCubit(
        tts: sl<TextToSpeech>(),
        bundled: sl<BundledSpeech>(),
        recognizer: sl<SpeechRecognizer>(),
      ),
    );

  // Spaced repetition
  sl
    ..registerLazySingleton<StudyRepository>(
      () => StudyRepositoryImpl(sl<AppDatabase>()),
    )
    ..registerLazySingleton<SpacedRepetitionScheduler>(
      () => RetentionAwareScheduler(
        () => sl<SettingsCubit>().state.desiredRetention,
        enableFuzzing: enableFuzzing,
      ),
    )
    ..registerLazySingleton<FacetUnlocker>(() {
      final c = sl<CurriculumStore>().current;
      return FacetUnlocker(
        genderRuleTopicIds: genderRuleTopics(c),
        verbTopicIds: verbTopics(c),
        accusativeItemIds: c.accusativeItemIds,
      );
    })
    ..registerFactory(() => GetDueCards(sl(), sl()))
    ..registerFactory(() => RecordReview(sl(), sl(), sl()))
    ..registerFactory(() => PreviewIntervals(sl(), sl()))
    ..registerFactory(() => UnlockFacets(sl(), sl(), sl(), sl()))
    ..registerFactory(() => IntroduceItems(sl(), sl(), sl()))
    ..registerFactory(() => GetLeeches(sl()))
    ..registerFactory(() => SuspendCard(sl()))
    ..registerFactory(() => MakeCardDueNow(sl(), sl()));

  // Learn
  sl.registerFactory(
    () => CourseCubit(
      repo: sl(),
      curriculum: sl(),
      unlocker: sl(),
      clock: sl(),
      changes: sl<ProgressChanges>().stream,
    ),
  );

  // Library
  sl
    ..registerFactory(
      () => LibraryCubit(
        repo: sl(),
        curriculum: sl(),
        changes: sl<ProgressChanges>().stream,
      ),
    )
    ..registerFactoryParam<WordDetailCubit, String, void>(
      (itemId, _) => WordDetailCubit(
        itemId: itemId,
        deleteUserCard: sl(),
        repo: sl(),
        curriculum: sl(),
        unlocker: sl(),
        clock: sl(),
        changes: sl(),
      ),
    )
    ..registerFactoryParam<MyCardCubit, String?, void>(
      (editingId, _) => MyCardCubit(save: sl(), editingId: editingId),
    )
    ..registerFactory(
      () => SoundLabCubit(
        curriculum: sl(),
        repo: sl(),
        clock: sl(),
        newId: () => sl<Uuid>().v4(),
      ),
    );

  // Progress
  sl.registerFactory(
    () => ProgressCubit(
      repo: sl(),
      curriculum: sl(),
      unlocker: sl(),
      clock: sl(),
      desiredRetention: () => sl<SettingsCubit>().state.desiredRetention,
      changes: sl<ProgressChanges>().stream,
    ),
  );

  // Practice
  sl
    ..registerFactory(
      () => ExerciseFactory(ExercisePicker(sl<CurriculumStore>().current)),
    )
    ..registerFactory(
      () => BuildSession(
        repo: sl(),
        unlock: sl(),
        factory: sl(),
        clock: sl(),
        scheduler: sl(),
      ),
    )
    ..registerFactory(
      () => RefreshReminders(
        repo: sl(),
        curriculum: sl(),
        settings: () => sl<SettingsCubit>().state,
        clock: sl(),
        reminders: sl(),
      ),
    )
    ..registerFactory(
      () => QuickLimit(
        repo: sl(),
        settings: () => sl<SettingsCubit>().state,
        clock: sl(),
      ),
    )
    ..registerFactory(SubmitAnswer.new)
    ..registerFactory(
      () => CommitAttempt(
        repo: sl(),
        record: sl(),
        bringForward: sl(),
        clock: sl(),
      ),
    )
    ..registerFactory(() => FinishSession(sl(), sl()))
    ..registerFactory(
      () => SessionBloc(
        curriculum: sl(),
        settings: () => sl<SettingsCubit>().state,
        buildSession: sl(),
        introduce: sl(),
        submit: sl(),
        commit: sl(),
        finish: sl(),
        previews: sl(),
        factory: sl(),
        repo: sl(),
        clock: sl(),
        newId: () => sl<Uuid>().v4(),
        rng: Rng(),
        changes: sl(),
      ),
    );
}
