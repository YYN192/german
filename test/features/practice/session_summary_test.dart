// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/theme/app_theme.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/practice/presentation/widgets/session_widgets.dart';
import 'package:stufe/features/progress/domain/services/streak.dart';

SessionSummary _summary({
  int itemsDone = 12,
  Duration elapsed = const Duration(minutes: 6),
  List<Milestone> milestones = const [],
}) => SessionSummary(
  itemsDone: itemsDone,
  firstAttempts: 10,
  correctFirstTry: 8,
  elapsed: elapsed,
  newLearned: const [],
  toWatch: const [(id: 'noun-tag', display: 'der Tag')],
  xpEarned: 84,
  streakDays: 7,
  milestones: milestones,
);

/// The summary inside a router, so its word links can be followed.
Future<List<String>> _pump(WidgetTester tester, SessionSummary s) async {
  final visited = <String>[];
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(
          body: SessionSummaryView(summary: s, onDone: () {}),
        ),
      ),
      GoRoute(
        path: '/library/word/:id',
        builder: (_, state) {
          visited.add(state.pathParameters['id']!);
          return const Scaffold(body: Text('word page'));
        },
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(theme: AppTheme.light(), routerConfig: router),
  );
  await tester.pump();
  // Runs the zero-length timers that start the summary's entrance.
  await tester.pump(Duration.zero);
  return visited;
}

void main() {
  testWidgets('Given a word to watch, when it is tapped, then its word page '
      'opens, where a memory hook can be added', (tester) async {
    final visited = await _pump(tester, _summary());

    expect(find.text(S.addHookHint), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('watch-noun-tag')));
    await tester.pumpAndSettle();

    expect(visited, ['noun-tag']);
  });

  testWidgets('Given milestones, then at most two lines show, most '
      'important first, instead of the streak day', (tester) async {
    await _pump(
      tester,
      _summary(
        milestones: const [TodayCounts(), StreakMilestone(7), NewBestStreak(7)],
      ),
    );

    expect(find.text(S.todayCounts), findsOneWidget);
    expect(find.text(S.streakMilestone(7)), findsOneWidget);
    expect(find.text(S.newBestStreak(7)), findsNothing);
    expect(find.text(S.streakDay(7)), findsNothing);
  });

  testWidgets('Given a 45-minute session, then the long-session note shows; '
      'given 44 minutes, then it does not', (tester) async {
    await _pump(tester, _summary(elapsed: const Duration(minutes: 45)));
    expect(find.byKey(const Key('summary-long')), findsOneWidget);

    await _pump(tester, _summary(elapsed: const Duration(minutes: 44)));
    expect(find.byKey(const Key('summary-long')), findsNothing);
  });

  testWidgets('Given a long session with nothing done, then no long-session '
      'note shows', (tester) async {
    await _pump(
      tester,
      _summary(itemsDone: 0, elapsed: const Duration(minutes: 50)),
    );

    expect(find.byKey(const Key('summary-long')), findsNothing);
  });
}
