// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/app.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/practice/presentation/pages/session_page.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/today/domain/services/app_shortcuts.dart';
import 'package:stufe/features/today/presentation/pages/today_page.dart';

import '../helpers/fakes.dart';
import '../helpers/pump.dart';

void main() {
  testWidgets('Given the launcher shortcut "Just 5 minutes", when it is '
      'used, then a quick session opens', (tester) async {
    tester.view.physicalSize =
        const Size(390, 844) * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    final shortcuts = FakeShortcuts();
    await tester.runAsync(() => setUpApp(shortcuts: shortcuts));
    await tester.pumpWidget(const StufeApp());
    await pumpUntil(tester, find.byKey(TodayPage.primaryKey));
    expect(shortcuts.handler, isNotNull);

    await tester.runAsync(() async => shortcuts.handler!(fiveMinutesShortcut));
    await pumpUntil(tester, find.byType(SessionView));
    final bloc = tester.element(find.byType(SessionView)).read<SessionBloc>();
    await pumpUntilTrue(tester, () => bloc.state is! SessionLoading);
    // A fresh install has nothing due: a quick session (reviews only) is
    // empty, where a general one would introduce new items.
    expect((bloc.state as SessionDone).emptyReason, contains('Nothing is due'));
  });

  testWidgets('Given a reminder, when it is tapped, then a session opens '
      'without going through Today', (tester) async {
    tester.view.physicalSize =
        const Size(390, 844) * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    final app = await tester.runAsync(setUpApp);
    await tester.pumpWidget(const StufeApp());
    await pumpUntil(tester, find.byKey(TodayPage.primaryKey));
    expect(app!.reminders.opened, isNotNull);

    await tester.runAsync(() async => app.reminders.opened!());
    await pumpUntil(tester, find.byType(SessionView));
    // The bar also says how many are left (Sequence Map).
    await pumpUntil(tester, find.byKey(const Key('session-left')));

    expect(find.byType(SessionView), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('session-left'))).data,
      matches(RegExp(r'^\d+ left$')),
    );
  });

  testWidgets('Given a session opened from a reminder, when the reminder is '
      'tapped again, then no second session is stacked on top', (tester) async {
    tester.view.physicalSize =
        const Size(390, 844) * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    final app = await tester.runAsync(setUpApp);
    await tester.pumpWidget(const StufeApp());
    await pumpUntil(tester, find.byKey(TodayPage.primaryKey));
    await tester.runAsync(() async => app!.reminders.opened!());
    await pumpUntil(tester, find.byType(SessionView));

    await tester.runAsync(() async => app!.reminders.opened!());
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(SessionView, skipOffstage: false), findsOneWidget);
  });
  testWidgets('Given nothing is due and no new items are allowed, when a '
      'reminder is tapped, then the session says all is caught up instead '
      'of starting empty', (tester) async {
    tester.view.physicalSize =
        const Size(390, 844) * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    final app = await tester.runAsync(setUpApp);
    await tester.runAsync(
      () => sl<SettingsCubit>().update((s) => s.copyWith(newItemsPerDay: 0)),
    );
    await tester.pumpWidget(const StufeApp());
    // Nothing to do: Today has no primary button.
    await pumpUntil(tester, find.byType(TodayPage));

    await tester.runAsync(() async => app!.reminders.opened!());
    await pumpUntil(tester, find.byType(SessionView));
    final bloc = tester.element(find.byType(SessionView)).read<SessionBloc>();
    await pumpUntilTrue(tester, () => bloc.state is! SessionLoading);

    expect((bloc.state as SessionDone).emptyReason, isNotNull);
  });
}
