import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/app.dart';
import 'package:stufe/features/practice/domain/services/auto_answer.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/practice/presentation/pages/session_page.dart';
import 'package:stufe/features/today/presentation/pages/today_page.dart';

import 'pump.dart';

/// The frame benchmark's path (docs/PERF_LOG.md, "Frames"): Today → a
/// session of [answers] reviews → summary → every tab → a Library fling.
/// [trace] wraps the measured part; headless it just runs it, on a device
/// it is `binding.traceAction`.
Future<void> runPerfScenario(
  WidgetTester tester, {
  required Future<void> Function(Future<void> Function() body) trace,
  int answers = 20,
}) async {
  await tester.pumpWidget(const StufeApp());
  await pumpUntil(tester, find.byKey(TodayPage.primaryKey));

  await trace(() async {
    await tester.tap(find.byKey(TodayPage.primaryKey));
    await pumpUntil(tester, find.byType(SessionView));
    final bloc = tester.element(find.byType(SessionView)).read<SessionBloc>();

    var answered = 0;
    var lastKey = -1;
    while (answered < answers) {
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
        bloc.add(const IntroContinued());
        continue;
      }
      bloc.add(AnswerSubmitted(correctAnswerFor(s.exercise!)));
      answered++;
      await pumpUntilTrue(tester, () {
        final x = bloc.state;
        return x is! SessionRunning ||
            x.phase == SessionPhase.feedback ||
            x.entryKey != lastKey;
      });
      if (bloc.state case SessionRunning(phase: SessionPhase.feedback)) {
        // Let the feedback panel slide in: that animation is measured too.
        await tester.pump(const Duration(milliseconds: 300));
        bloc.add(const FeedbackContinued());
      }
    }

    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byTooltip('Finish'));
    await pumpUntil(tester, find.text('Finish this session?'));
    await tester.tap(find.widgetWithText(FilledButton, 'Finish'));
    await pumpUntil(tester, find.text('Session summary'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Back to Today'));
    await pumpUntil(tester, find.byKey(TodayPage.primaryKey));

    for (final icon in [
      Icons.stairs_outlined,
      Icons.menu_book_outlined,
      Icons.insights_outlined,
      Icons.wb_sunny_outlined,
      Icons.menu_book_outlined,
    ]) {
      await tester.tap(find.byIcon(icon).last);
      await tester.pump(const Duration(milliseconds: 500));
    }
    await pumpUntil(tester, find.textContaining('entries'));
    final list = find.byType(Scrollable).first;
    for (var i = 0; i < 3; i++) {
      await tester.fling(list, const Offset(0, -800), 3000);
      await tester.pump(const Duration(milliseconds: 800));
    }
  });
  expect(tester.takeException(), isNull);
}
