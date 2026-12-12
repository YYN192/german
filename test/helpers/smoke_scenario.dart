import 'dart:convert';

// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/app.dart';
import 'package:stufe/features/practice/domain/services/auto_answer.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/practice/presentation/pages/session_page.dart';
import 'package:stufe/features/today/presentation/pages/today_page.dart';

import 'fakes.dart';
import 'finders.dart';
import 'pump.dart';

/// §11 smoke test: fresh install → Today → a session → 5 answers → the
/// summary shows 5 → Progress shows the reviews → a backup exports.
/// Shared by `flutter test` and `integration_test/app_smoke_test.dart`.
/// Answers come from the test-only `correctAnswerFor` hook (the brief's
/// `debugAutoAnswer`); every other step is a real tap.
Future<void> runSmokeScenario(WidgetTester tester, TestApp app) async {
  await tester.pumpWidget(const StufeApp());
  await pumpUntil(tester, find.byKey(TodayPage.primaryKey));
  expect(findTextContaining('10 new letters'), findsOneWidget);

  await tester.tap(find.byKey(TodayPage.primaryKey));
  await pumpUntil(tester, find.byType(SessionView));
  final bloc = tester.element(find.byType(SessionView)).read<SessionBloc>();

  Future<void> tapContinue() async {
    await tester.pump(const Duration(milliseconds: 400));
    final button = find.widgetWithText(FilledButton, 'Continue').last;
    await tester.ensureVisible(button);
    await tester.tap(button);
  }

  var answered = 0;
  var lastKey = -1;
  while (answered < 5) {
    await pumpUntilTrue(tester, () {
      final s = bloc.state;
      return s is SessionRunning &&
          s.entryKey != lastKey &&
          s.leech == null &&
          (s.intro != null ||
              (s.exercise != null && s.phase == SessionPhase.answering));
    });
    final s = bloc.state as SessionRunning;
    lastKey = s.entryKey;
    if (s.intro != null) {
      await tapContinue();
      continue;
    }
    bloc.add(AnswerSubmitted(correctAnswerFor(s.exercise!), responseMs: 1500));
    answered++;
    // Self-graded flashcards move on directly; the rest show feedback.
    await pumpUntilTrue(tester, () {
      final x = bloc.state;
      return x is! SessionRunning ||
          x.phase == SessionPhase.feedback ||
          x.entryKey != lastKey;
    });
    if (bloc.state case SessionRunning(phase: SessionPhase.feedback)) {
      await tapContinue();
      await pumpUntilTrue(
        tester,
        () =>
            bloc.state is! SessionRunning ||
            (bloc.state as SessionRunning).entryKey != lastKey,
      );
    }
  }

  // Finish early through the ✕: no confirmation, since every answer is
  // already saved (DECISIONS → "Designing Interfaces applied").
  await tester.pump(const Duration(milliseconds: 400));
  await tester.tap(find.byTooltip('Finish'));
  await pumpUntil(tester, find.text('Session summary'));
  final itemsDone = find.ancestor(
    of: find.text('Items done'),
    matching: find.byType(Row),
  );
  expect(
    find.descendant(of: itemsDone, matching: find.text('5')),
    findsOneWidget,
  );

  await tester.tap(find.text('Back to Today'));
  await pumpUntil(tester, find.byKey(TodayPage.primaryKey));

  await tester.tap(find.byIcon(Icons.insights_outlined).last);
  await pumpUntil(tester, findText('Last 30 days: 5 answers'));

  await tester.tap(find.byIcon(Icons.wb_sunny_outlined).last);
  await pumpUntil(tester, find.byTooltip('Settings'));
  await tester.tap(find.byTooltip('Settings'));
  await pumpUntil(tester, find.text('New items per day'));
  await tester.scrollUntilVisible(
    find.text('Export backup'),
    300,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Export backup'));
  await pumpUntilTrue(tester, () => app.files.shared.isNotEmpty);
  final backup = jsonDecode(app.files.shared.single.$2) as Map<String, Object?>;
  expect((backup['reviewLogs']! as List).length, 5);
  expect(tester.takeException(), isNull);
}
