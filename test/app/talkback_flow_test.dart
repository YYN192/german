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
import '../helpers/pump.dart';
import '../helpers/talkback.dart';

/// The TalkBack path of issue #10: Today → session → feedback → summary →
/// Progress, checked on each screen as TalkBack would meet it.
void main() {
  testWidgets('Given a first session, when it is walked with TalkBack from '
      'Today to Progress, then every screen meets the guidelines and every '
      'button can be pressed (#10)', (tester) async {
    final handle = tester.ensureSemantics();
    tester.view.physicalSize =
        const Size(390, 844) * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.runAsync(setUpApp);
    await tester.pumpWidget(const StufeApp());
    await pumpUntil(tester, find.byKey(TodayPage.primaryKey));
    await tester.pumpAndSettle();
    await checkTalkBack(tester, 'Today');

    await tester.tap(find.byKey(TodayPage.primaryKey));
    await pumpUntil(tester, find.byType(SessionView));
    await tester.pumpAndSettle();
    await checkTalkBack(tester, 'Intro card');
    final bloc = tester.element(find.byType(SessionView)).read<SessionBloc>();
    var feedbacks = 0;
    while (feedbacks < 2) {
      final s = bloc.state as SessionRunning;
      if (s.intro != null) {
        bloc.add(const IntroContinued());
      } else if (s.exercise != null && s.phase == SessionPhase.answering) {
        await checkTalkBack(tester, 'Exercise ${s.exercise!.type.code}');
        bloc.add(AnswerSubmitted(wrongAnswerFor(s.exercise!)));
        await pumpUntil(tester, find.text(S.notQuite));
        await tester.pumpAndSettle();
        await checkTalkBack(tester, 'Feedback');
        feedbacks++;
        bloc.add(const FeedbackContinued());
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.byTooltip(S.finish));
    await pumpUntil(tester, find.text(S.summaryTitle));
    await tester.pumpAndSettle();
    await checkTalkBack(tester, 'Summary');
    expect(
      tester.getSemantics(find.text(S.summaryTitle)),
      matchesSemantics(label: S.summaryTitle, isHeader: true),
      reason: 'the summary title is a heading',
    );
    expect(
      find.bySemanticsLabel(RegExp('^${S.itemsDone}\n')),
      findsOneWidget,
      reason: 'a stat and its value are one TalkBack stop',
    );

    await tester.tap(find.text(S.backToToday));
    await pumpUntil(tester, find.byKey(TodayPage.primaryKey));
    await tester.pumpAndSettle();
    await checkTalkBack(tester, 'Today after the session');

    await tester.tap(find.byIcon(Icons.insights_outlined).last);
    await pumpUntil(tester, find.text(S.progress).last);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    await checkTalkBack(tester, 'Progress');
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -700));
    await tester.pumpAndSettle();
    final row = find.bySemanticsLabel(RegExp(r'% mastered$'));
    await checkTalkBack(tester, 'Progress, mastery by topic');
    expect(
      tester.getSemantics(row.first),
      matchesSemantics(
        label: 'The German alphabet: 0% mastered',
        isButton: true,
        hasTapAction: true,
      ),
      reason: 'a topic row opens its topic with TalkBack too',
    );
    handle.dispose();
  });
}
