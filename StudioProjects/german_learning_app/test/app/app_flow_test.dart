import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/app.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/features/practice/domain/services/auto_answer.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/practice/presentation/pages/session_page.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';

import '../helpers/fakes.dart';

/// Pumps until [finder] shows up (real async DB work runs in between).
Future<void> pumpUntil(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 100; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) {
      return;
    }
  }
  fail('Timed out waiting for $finder');
}

void main() {
  testWidgets('Given a fresh install, when the learner starts a session and '
      'answers, then feedback appears and the attempt is saved', (
    tester,
  ) async {
    tester.view.physicalSize =
        const Size(390, 844) * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.runAsync(setUpApp);
    await tester.pumpWidget(const StufeApp());
    await pumpUntil(tester, find.text('Start session').last);
    expect(find.textContaining('10 new available'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Start session'));
    await pumpUntil(tester, find.text('Continue'));
    // Three intro cards, then the first retrieval.
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Continue'));
      await pumpUntil(tester, find.byType(SessionView));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
    final context = tester.element(find.byType(SessionView));
    final bloc = context.read<SessionBloc>();
    await pumpUntil(
      tester,
      find.byWidgetPredicate(
        (_) =>
            bloc.state is SessionRunning &&
            (bloc.state as SessionRunning).exercise != null,
      ),
    );
    final exercise = (bloc.state as SessionRunning).exercise!;
    bloc.add(AnswerSubmitted(correctAnswerFor(exercise)));
    await pumpUntil(tester, find.text('Correct'));
    await tester.pump(const Duration(milliseconds: 400));
    final before = (bloc.state as SessionRunning).entryKey;
    await tester.tap(find.text('Continue'));
    await pumpUntil(
      tester,
      find.byWidgetPredicate(
        (_) =>
            bloc.state is! SessionRunning ||
            (bloc.state as SessionRunning).entryKey != before,
      ),
    );
    final logs = await tester.runAsync(
      () => sl<StudyRepository>().attemptsForItem(exercise.itemId),
    );
    expect(logs!.requireValue, isNotEmpty);
    expect(tester.takeException(), isNull);
  });
}
