// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/app.dart';
import 'package:stufe/features/learn/presentation/pages/course_page.dart';
import 'package:stufe/features/learn/presentation/pages/topic_page.dart';
import 'package:stufe/features/library/presentation/pages/word_detail_page.dart';
import 'package:stufe/features/practice/domain/services/auto_answer.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/practice/presentation/pages/session_page.dart';
import 'package:stufe/features/settings/presentation/pages/settings_pages.dart';
import 'package:stufe/features/today/presentation/pages/today_page.dart';

import 'pump.dart';

/// Runs [act] (a tap), then waits until [ready] holds. On a device it also
/// times the step (integration_test/perf_screens_test.dart); headless it
/// only drives the app.
typedef MeasureStep = Future<void> Function(
  String name,
  Future<void> Function() act,
  bool Function() ready,
);

/// A loading spinner. Mastery rings are determinate, so they don't count.
final _spinner = find.byWidgetPredicate(
  (w) => w is CircularProgressIndicator && w.value == null,
);

/// [content] is on screen and nothing on screen is still loading.
bool _shows(Finder content) =>
    content.evaluate().isNotEmpty && _spinner.evaluate().isEmpty;

/// The per-screen benchmark's path (docs/PERF_LOG.md, "Per-screen"): every
/// screen's tap → content, once in a fresh process, then the reloads after
/// a session. Every step is a [measure]; [answers] reviews in between are
/// answered through the bloc and not timed.
Future<void> runScreenScenario(
  WidgetTester tester, {
  required MeasureStep measure,
  int answers = 10,
}) async {
  Future<void> tap(Finder f) => tester.tap(f.last);
  Future<void> tab(IconData icon) => tap(find.byIcon(icon));
  final back = find.byTooltip('Back');
  final startSession = find.byKey(TodayPage.primaryKey);
  final entries = find.textContaining('entries');
  final retention = find.text('True retention');

  await measure(
    'Today (first frame)',
    () => tester.pumpWidget(const StufeApp()),
    () => _shows(startSession),
  );
  await measure(
    'Learn',
    () => tab(Icons.stairs_outlined),
    () => _shows(find.byType(TopicCard)),
  );
  await measure(
    'Topic',
    () => tester.tap(find.byType(TopicCard).first),
    () => _shows(find.byType(TopicPage)),
  );
  await measure(
    'Topic → back',
    () => tap(back),
    () => find.byType(TopicPage).evaluate().isEmpty,
  );
  await measure(
    'Library',
    () => tab(Icons.menu_book_outlined),
    () => _shows(entries),
  );
  await measure(
    'Word page',
    () => tester.tap(find.byType(ListTile).first),
    () => _shows(find.byType(WordDetailPage)),
  );
  await measure(
    'Word page → back',
    () => tap(back),
    () => find.byType(WordDetailPage).evaluate().isEmpty,
  );
  await measure(
    'Progress',
    () => tab(Icons.insights_outlined),
    () => _shows(retention),
  );
  await measure(
    'Today',
    () => tab(Icons.wb_sunny_outlined),
    () => _shows(startSession),
  );
  await measure(
    'Settings',
    () => tap(find.byTooltip('Settings')),
    () => _shows(find.byType(SettingsPage)),
  );
  await measure(
    'Settings → back',
    () => tap(back),
    () => find.byType(SettingsPage).evaluate().isEmpty,
  );
  await measure(
    'Session start',
    () => tap(startSession),
    () => _shows(find.byType(SessionView)) && _sessionShowsCard(tester),
  );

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
      bloc.add(const FeedbackContinued());
    }
  }

  // ✕ ends the session at once (no confirmation since 2026-12-01), so
  // the tap on ✕ itself is what is timed.
  await measure(
    'Session summary',
    () => tap(find.byTooltip('Finish')),
    () => _shows(find.text('Session summary')),
  );
  await measure(
    'Today after a session',
    () => tap(find.text('Back to Today')),
    () => _shows(startSession),
  );
  await measure(
    'Progress after a session',
    () => tab(Icons.insights_outlined),
    () => _shows(retention),
  );
  await measure(
    'Library after a session',
    () => tab(Icons.menu_book_outlined),
    () => _shows(entries),
  );
  expect(tester.takeException(), isNull);
}

/// The session shows its first intro or exercise, not its loading state.
bool _sessionShowsCard(WidgetTester tester) {
  final view = find.byType(SessionView);
  if (view.evaluate().isEmpty) {
    return false;
  }
  final s = tester.element(view).read<SessionBloc>().state;
  return s is SessionRunning && (s.intro != null || s.exercise != null);
}
