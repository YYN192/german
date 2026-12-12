// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/app.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/learn/presentation/pages/course_page.dart';
import 'package:stufe/features/practice/domain/entities/exercise_type.dart';
import 'package:stufe/features/practice/domain/services/auto_answer.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/practice/presentation/pages/session_page.dart';
import 'package:stufe/features/today/presentation/pages/today_page.dart';

import 'pump.dart';

/// The grammar frame benchmark's path (docs/PERF_LOG.md, "E28 and E29"):
/// Learn → the accusative topic → its session, then the Perfekt topic →
/// its session. Each session answers up to [answers] exercises through the
/// bloc (E28 and E29 come from the due cards and the topic extras), then
/// finishes, back to the topic. [trace] wraps the measured part. Returns
/// the exercise types answered.
Future<Set<ExerciseType>> runGrammarScenario(
  WidgetTester tester, {
  required Future<void> Function(Future<void> Function() body) trace,
  required Curriculum curriculum,
  int answers = 15,
}) async {
  await tester.pumpWidget(const StufeApp());
  await pumpUntil(tester, find.byKey(TodayPage.primaryKey));

  final seen = <ExerciseType>{};
  await trace(() async {
    await tester.tap(find.byIcon(Icons.stairs_outlined).last);
    for (final topicId in [accusativeTopicId, perfektTopicId]) {
      final title = find.text(curriculum.topic(topicId)!.title);
      await pumpUntil(tester, find.byType(TopicCard));
      await tester.scrollUntilVisible(
        title,
        400,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(title);
      await pumpUntil(tester, find.text(S.topicPractise));
      await tester.tap(find.text(S.topicPractise));
      await pumpUntil(tester, find.byType(SessionView));
      final bloc = tester.element(find.byType(SessionView)).read<SessionBloc>();
      var answered = 0;
      var lastKey = -1;
      while (answered < answers) {
        await pumpUntilTrue(tester, () {
          final s = bloc.state;
          return s is! SessionRunning ||
              (s.entryKey != lastKey &&
                  s.leech == null &&
                  (s.intro != null ||
                      (s.exercise != null &&
                          s.phase == SessionPhase.answering)));
        });
        final s = bloc.state;
        if (s is! SessionRunning) {
          break;
        }
        lastKey = s.entryKey;
        if (s.intro != null) {
          bloc.add(const IntroContinued());
          continue;
        }
        seen.add(s.exercise!.type);
        bloc.add(AnswerSubmitted(correctAnswerFor(s.exercise!)));
        answered++;
        await pumpUntilTrue(tester, () {
          final x = bloc.state;
          return x is! SessionRunning ||
              x.phase == SessionPhase.feedback ||
              x.entryKey != lastKey;
        });
        if (bloc.state case SessionRunning(phase: SessionPhase.feedback)) {
          // Let the feedback panel slide in: that animation is measured.
          await tester.pump(const Duration(milliseconds: 300));
          bloc.add(const FeedbackContinued());
        }
      }
      if (bloc.state is SessionRunning) {
        // ✕ ends the session at once (no confirmation since 2026-12-01).
        await tester.tap(find.byTooltip('Finish'));
      }
      await pumpUntil(tester, find.text('Session summary'));
      await tester.pump(const Duration(milliseconds: 500));
      // A topic session returns to its topic page; back to the course list.
      await tester.tap(find.text('Back to Today'));
      await pumpUntil(tester, find.text(S.topicPractise));
      await tester.tap(find.byTooltip('Back').last);
    }
  });
  expect(tester.takeException(), isNull);
  return seen;
}
