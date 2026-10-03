import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:stufe/app/di.dart';
import 'package:stufe/app/router.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/theme/app_theme.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/settings/domain/services/reminder_scheduler.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/speech/presentation/cubit/speech_availability_cubit.dart';

class StufeApp extends StatefulWidget {
  const StufeApp({super.key});

  @override
  State<StufeApp> createState() => _StufeAppState();
}

class _StufeAppState extends State<StufeApp> {
  late final GoRouter _router = buildRouter();

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: sl<CurriculumStore>()),
        RepositoryProvider.value(value: sl<ReminderScheduler>()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: sl<SettingsCubit>()),
          BlocProvider.value(value: sl<SpeechAvailabilityCubit>()),
        ],
        child: MultiBlocListener(
          listeners: [
            BlocListener<SettingsCubit, Settings>(
              // Only what speech uses: a slider drag in Study settings
              // must not call into the TTS engine on every step.
              listenWhen: (a, b) =>
                  a.voiceName != b.voiceName ||
                  a.speechSource != b.speechSource ||
                  a.normalRate != b.normalRate ||
                  a.slowRate != b.slowRate ||
                  a.varyVoices != b.varyVoices,
              listener: (context, settings) => context
                  .read<SpeechAvailabilityCubit>()
                  .updateSettings(settings),
            ),
            BlocListener<SettingsCubit, Settings>(
              listenWhen: (a, b) =>
                  a.reminderEnabled != b.reminderEnabled ||
                  a.reminderMinutes != b.reminderMinutes,
              listener: (context, settings) =>
                  applyReminder(context.read<ReminderScheduler>(), settings),
            ),
          ],
          child: BlocBuilder<SettingsCubit, Settings>(
            buildWhen: (a, b) =>
                a.genderColours != b.genderColours ||
                a.themeMode != b.themeMode,
            builder: (context, settings) => MaterialApp.router(
              title: S.appName,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light(genderColors: settings.genderColours),
              darkTheme: AppTheme.dark(genderColors: settings.genderColours),
              themeMode: switch (settings.themeMode) {
                AppThemeMode.system => ThemeMode.system,
                AppThemeMode.light => ThemeMode.light,
                AppThemeMode.dark => ThemeMode.dark,
              },
              routerConfig: _router,
            ),
          ),
        ),
      ),
    );
  }
}

/// Shown when the bundled content cannot be loaded (§8.1): red in debug
/// builds, with the file and item named.
class ContentErrorApp extends StatelessWidget {
  const ContentErrorApp({required this.message, super.key});
  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFFB3261E),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  S.contentError,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  message,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
