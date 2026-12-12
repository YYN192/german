// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/app.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/features/learn/presentation/pages/course_page.dart';
import 'package:stufe/features/practice/domain/services/auto_answer.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/practice/presentation/pages/session_page.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/today/presentation/pages/today_page.dart';

import '../helpers/fakes.dart';
import '../helpers/fonts.dart';
import '../helpers/pump.dart';

/// A 360 dp phone at 1.0, 1.3 and 2.0 text scale, both themes: the four tab
/// pages, a word, Tables and a session screen must lay out without a
/// RenderFlex overflow (Flutter reports it as an exception in tests).
void main() {
  setUpAll(loadStufeFonts);

  for (final dark in [false, true]) {
    for (final scale in [1.0, 1.3, 2.0]) {
      final mode = '${dark ? 'dark' : 'light'} at $scale×';
      testWidgets('Given a 360 dp phone, $mode text, then Today, Learn, '
          'Library, a word, Tables, Progress and a session screen do not '
          'overflow', (tester) async {
        tester.view.physicalSize =
            const Size(360, 780) * tester.view.devicePixelRatio;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.runAsync(setUpApp);
        await tester.runAsync(
          () => sl<SettingsCubit>().update(
            (s) => s.copyWith(
              themeMode: dark ? AppThemeMode.dark : AppThemeMode.light,
            ),
          ),
        );
        await tester.pumpWidget(const StufeApp());
        await pumpUntil(tester, find.byKey(TodayPage.primaryKey));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Today');

        Future<void> tab(IconData icon, Finder until, String name) async {
          await tester.tap(find.byIcon(icon).last);
          await pumpUntil(tester, until);
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: name);
        }

        await tab(Icons.stairs_outlined, find.byType(TopicCard), 'Learn');
        await tab(Icons.menu_book_outlined, find.byType(TextField), 'Library');
        await tester.ensureVisible(find.byType(TextField));
        await tester.enterText(find.byType(TextField), 'Kind');
        await tester.pump();
        final row = find.widgetWithText(ListTile, 'Kind');
        await tester.ensureVisible(row);
        await tester.pumpAndSettle();
        await tester.tap(row);
        await pumpUntil(tester, find.byTooltip('Play slowly'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Word');
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), '');
        await tester.pump();
        await tester.ensureVisible(find.text('Tables'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Tables'));
        await pumpUntil(tester, find.text('Alphabet'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Tables');
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tab(
          Icons.insights_outlined,
          find.text('Progress').last,
          'Progress',
        );

        await tester.tap(find.byIcon(Icons.wb_sunny_outlined).last);
        await pumpUntil(tester, find.byKey(TodayPage.primaryKey));
        await tester.ensureVisible(find.byKey(TodayPage.primaryKey));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(TodayPage.primaryKey));
        await pumpUntil(tester, find.text('Continue'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Intro card');
        for (var i = 0; i < 3; i++) {
          await tester.tap(find.text('Continue'));
          await pumpUntil(tester, find.byType(SessionView));
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump(const Duration(milliseconds: 300));
        }
        final bloc = tester
            .element(find.byType(SessionView))
            .read<SessionBloc>();
        await pumpUntilTrue(
          tester,
          () =>
              bloc.state is SessionRunning &&
              (bloc.state as SessionRunning).exercise != null,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Exercise');
        final exercise = (bloc.state as SessionRunning).exercise!;
        bloc.add(AnswerSubmitted(wrongAnswerFor(exercise)));
        await pumpUntil(tester, find.text('Not quite'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Feedback');
        await tester.pump(const Duration(seconds: 15));
      });
    }
  }
}
