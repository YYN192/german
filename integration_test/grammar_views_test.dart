// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/core/result/result.dart';
import 'package:stufe/core/theme/app_theme.dart';
import 'package:stufe/features/content/data/datasources/asset_content_datasource.dart';
import 'package:stufe/features/content/data/repositories/content_repository_impl.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/content/domain/repositories/content_repository.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/generators/gen_context.dart';
import 'package:stufe/features/practice/domain/generators/grammar_generators.dart'
    as grammar;
import 'package:stufe/features/practice/presentation/exercises/exercise_view.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/speech/presentation/cubit/speech_availability_cubit.dart';

import '../test/helpers/fakes.dart';
import '../test/helpers/widget_harness.dart';

/// Screenshots of the newer grammar exercises (E28, E29) with the real
/// fonts and theme, light and dark, at 1.0× and 1.6× text:
///
///   flutter drive -d EMULATOR --android-project-arg stufe-perf=true \
///     --driver=test_driver/screenshot_driver.dart \
///     --target=integration_test/grammar_views_test.dart
///
/// The PNGs land in build/screenshots/. Emulator only: `flutter drive`
/// uninstalls the app it ran (here the separate dev.yyn192.stufe.perf).
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized()
    // Frames come from the app itself, as in the frame benchmarks; the
    // default policy stalled waiting for test-pumped frames on Android.
    ..framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.benchmarkLive;

  testWidgets('E28 and E29 render in both themes and at large text', (
    tester,
  ) async {
    final c = (await tester.runAsync(
      () => ContentRepositoryImpl(AssetContentDataSource()).load(),
    ))!.requireValue;
    GenContext ctx() => GenContext(curriculum: c, rng: Rng(3));
    ContentItem item(String id) => c.item(id)!;
    final exercises = <String, Exercise>{
      'e28_choice': grammar.accusative(
        null,
        item('noun-mond'),
        ctx(),
        choice: true,
      )!,
      'e28_typed': grammar.accusative(null, item('noun-jacke'), ctx())!,
      'e29_choice': grammar.perfekt(
        null,
        item('verb-kommen'),
        ctx(),
        choice: true,
        person: Person.du,
      )!,
      'e29_typed': grammar.perfekt(
        null,
        item('verb-lesen'),
        ctx(),
        person: Person.wir,
      )!,
    };
    debugPrint('grammar_views: content loaded');
    // The app's providers, without the widget harness's view resize.
    final store = CurriculumStore(_NoContent())..setForTest(c);
    final speech = SpeechAvailabilityCubit(
      tts: FakeTts(),
      recognizer: FakeRecognizer(),
    );
    var converted = false;
    for (final MapEntry(key: name, value: e) in exercises.entries) {
      for (final (dark, scale, revealed) in [
        (false, 1.0, false),
        (true, 1.0, false),
        (false, 1.6, false),
        (false, 1.0, true),
      ]) {
        debugPrint('grammar_views: pumping $name');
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
                key: ValueKey('$name$dark$scale$revealed'),
                theme: AppTheme.light(),
                darkTheme: AppTheme.dark(),
                themeMode: dark ? ThemeMode.dark : ThemeMode.light,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(scale)),
                  child: child!,
                ),
                home: Scaffold(
                  body: ExerciseView(
                    exercise: e,
                    revealed: revealed,
                    onSubmit: (_) {},
                  ),
                ),
              ),
            ),
          ),
        );
        debugPrint('grammar_views: pumped $name');
        // Not pumpAndSettle: a typed field's cursor blinks forever.
        await tester.pump(const Duration(milliseconds: 800));
        if (!converted) {
          // Android: once, after the first frame (before it, frames stall).
          await binding.convertFlutterSurfaceToImage();
          await tester.pump();
          converted = true;
        }
        expect(tester.takeException(), isNull, reason: name);
        final variant = [
          if (dark) 'dark' else 'light',
          if (scale > 1) '1.6x',
          if (revealed) 'revealed',
        ].join('_');
        await binding.takeScreenshot('${name}_$variant');
        debugPrint('grammar_views: ${name}_$variant');
      }
    }
  });
}

final class _NoContent implements ContentRepository {
  @override
  Future<Result<Curriculum>> load() async => throw UnimplementedError();
}
