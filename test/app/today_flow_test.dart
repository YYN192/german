// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/app.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/features/practice/domain/services/auto_answer.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/practice/presentation/pages/session_page.dart';
import 'package:stufe/features/today/presentation/pages/today_page.dart';

import '../helpers/fakes.dart';
import '../helpers/finders.dart';
import '../helpers/pump.dart';

void main() {
  testWidgets('Given a fresh install, when the learner begins, finishes the '
      'session and goes back, then Today shows the day as done, with the '
      'plan crossed off and when to come back', (tester) async {
    tester.view.physicalSize =
        const Size(390, 844) * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.runAsync(setUpApp);
    await tester.pumpWidget(const StufeApp());
    await pumpUntil(tester, find.byKey(TodayPage.primaryKey));
    expect(findText(S.firstRunHero), findsOneWidget);
    expect(find.text(S.btnBegin), findsOneWidget);

    await tester.tap(find.byKey(TodayPage.primaryKey));
    await pumpUntil(tester, find.byType(SessionView));
    final bloc = tester.element(find.byType(SessionView)).read<SessionBloc>();
    // Answer everything correctly through the bloc, as the smoke test does.
    for (var step = 0; step < 400 && bloc.state is! SessionDone; step++) {
      final s = bloc.state;
      if (s is SessionRunning) {
        if (s.leech != null) {
          bloc.add(const LeechResolved());
        } else if (s.intro != null) {
          bloc.add(const IntroContinued());
        } else if (s.phase == SessionPhase.feedback) {
          bloc.add(const FeedbackContinued());
        } else if (s.exercise != null) {
          bloc.add(AnswerSubmitted(correctAnswerFor(s.exercise!)));
        }
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(bloc.state, isA<SessionDone>());
    await pumpUntil(tester, find.text(S.backToToday));
    await tester.tap(find.text(S.backToToday));
    await pumpUntil(tester, findText(S.finishedHero));
    await tester.pump(const Duration(milliseconds: 300));

    expect(findText(S.firstRunHero), findsNothing);
    expect(find.textContaining('right the first time'), findsOneWidget);
    // Fresh items are in learning steps: some come back later today or
    // tomorrow, and Today says so instead of a dead end.
    expect(
      find.textContaining(RegExp('Tomorrow|Next reviews|Nothing is')),
      findsOneWidget,
    );
    expect(find.byKey(TodayPage.primaryKey), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
