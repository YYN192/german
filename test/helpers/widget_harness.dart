// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/result/result.dart';
import 'package:stufe/core/theme/app_theme.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/repositories/content_repository.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/settings/domain/repositories/settings_repository.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/speech/presentation/cubit/speech_availability_cubit.dart';

import 'fakes.dart';

final class MemorySettingsRepository implements SettingsRepository {
  Settings value = const Settings();

  @override
  Future<Result<Settings>> load() async => Ok(value);

  @override
  Future<Result<void>> save(Settings settings) async {
    value = settings;
    return const Ok(null);
  }
}

final class _NoContent implements ContentRepository {
  @override
  Future<Result<Curriculum>> load() async =>
      const Err(ContentFailure('not used'));
}

/// Wraps [child] with theme, settings, speech and the curriculum.
Future<FakeTts> pumpWithProviders(
  WidgetTester tester,
  Widget child, {
  required Curriculum curriculum,
  Size size = const Size(390, 844),
  double textScale = 1,
  bool dark = false,
}) async {
  tester.view.physicalSize = size * tester.view.devicePixelRatio;
  addTearDown(tester.view.resetPhysicalSize);
  final tts = FakeTts();
  final speech = SpeechAvailabilityCubit(
    tts: tts,
    recognizer: FakeRecognizer(),
  );
  await speech.check();
  final store = CurriculumStore(_NoContent())..setForTest(curriculum);
  await tester.pumpWidget(
    RepositoryProvider.value(
      value: store,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => SettingsCubit(MemorySettingsRepository()),
          ),
          BlocProvider.value(value: speech),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          builder: (context, c) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: c!,
          ),
          home: Scaffold(body: child),
        ),
      ),
    ),
  );
  await tester.pump();
  return tts;
}
