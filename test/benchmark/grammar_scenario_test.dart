@Tags(['benchmark'])
library;

// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/practice/domain/entities/exercise_type.dart';

import '../helpers/fakes.dart';
import '../helpers/grammar_scenario.dart';
import '../helpers/one_year_seed.dart';

/// Proves the device grammar frame benchmark's path works (headless, no
/// timings): integration_test/perf_grammar_test.dart runs the same scenario.
void main() {
  testWidgets('Given one year of data, the accusative and Perfekt topic '
      'sessions run end to end', (tester) async {
    tester.view.physicalSize =
        const Size(390, 844) * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    final app = (await tester.runAsync(() => setUpApp(now: oneYearNow)))!;
    addTearDown(() => tester.runAsync(app.db.close));
    await tester.runAsync(() => seedOneYear(app.db));
    final seen = await runGrammarScenario(
      tester,
      trace: (body) => body(),
      curriculum: sl<CurriculumStore>().current,
    );
    expect(seen, containsAll([ExerciseType.accusative, ExerciseType.perfekt]));
  });
}
