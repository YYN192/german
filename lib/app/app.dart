import 'dart:async';

// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/app/router.dart';
import 'package:stufe/app/routes.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/theme/app_theme.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/theme/stufe_type.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/settings/domain/services/reminder_scheduler.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/speech/domain/services/speech_recognizer.dart';
import 'package:stufe/features/speech/presentation/cubit/speech_availability_cubit.dart';
import 'package:stufe/features/today/domain/services/app_shortcuts.dart';
import 'package:stufe/features/today/domain/usecases/quick_limit.dart';
import 'package:stufe/features/today/domain/usecases/refresh_reminders.dart';

class StufeApp extends StatefulWidget {
  const StufeApp({super.key});

  @override
  State<StufeApp> createState() => _StufeAppState();
}

class _StufeAppState extends State<StufeApp> {
  late final GoRouter _router = buildRouter();

  @override
  void initState() {
    super.initState();
    unawaited(sl<AppShortcuts>().install(_onShortcut));
    // After the first frame, so startup does not wait on the plugin.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(
        sl<ReminderScheduler>().onOpened(() => _openSession(Routes.session())),
      ),
    );
  }

  /// "Just 5 minutes" from the launcher: about five minutes of due
  /// reviews at the learner's pace.
  Future<void> _onShortcut(String type) async {
    if (type != fiveMinutesShortcut) {
      return;
    }
    final limit = await sl<QuickLimit>()();
    if (mounted) {
      _openSession(Routes.session(kind: 'quick', limit: limit));
    }
  }

  /// Opens a session from outside the app (reminder, launcher shortcut),
  /// unless one is already on screen: a second tap must not stack another.
  void _openSession(String location) {
    // The last match, so a pushed session counts too (the list's own uri
    // stays at the tab underneath).
    if (_router.routerDelegate.currentConfiguration.last.matchedLocation ==
        Uri.parse(location).path) {
      return;
    }
    unawaited(_router.push(location));
  }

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
            BlocListener<SpeechAvailabilityCubit, SpeechAvailability>(
              // The recogniser state lives in memory only: without this a
              // refused microphone came back after a restart and Android
              // asked again (#9). Settings can turn speaking back on.
              listenWhen: (a, b) =>
                  a.recognizer.status != b.recognizer.status &&
                  b.recognizer.status == RecognizerStatus.denied,
              listener: (context, _) => context.read<SettingsCubit>().update(
                (s) => s.copyWith(speakingEnabled: false),
              ),
            ),
            BlocListener<SettingsCubit, Settings>(
              listenWhen: (a, b) =>
                  a.reminderEnabled != b.reminderEnabled ||
                  a.reminderMinutes != b.reminderMinutes,
              listener: (context, settings) =>
                  unawaited(sl<RefreshReminders>()()),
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
      // The real theme may not exist yet; the type scale does not need it.
      theme: ThemeData(
        textTheme: StufeTypeScale.textTheme(
          StufeTokens.light,
          Brightness.light,
        ),
      ),
      home: Builder(
        builder: (context) {
          final tt = Theme.of(context).textTheme;
          return Scaffold(
            backgroundColor: const Color(0xFFB3261E),
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.contentError,
                      style: tt.headlineMedium?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      message,
                      style: tt.bodyLarge?.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
