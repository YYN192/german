// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/app.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/features/learn/presentation/pages/course_page.dart';
import 'package:stufe/features/practice/domain/services/auto_answer.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/practice/presentation/pages/session_page.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/today/presentation/pages/today_page.dart';

import '../helpers/fakes.dart';
import '../helpers/pump.dart';

/// Checks the Android accessibility guidelines on what is on screen.
Future<void> checkGuidelines(WidgetTester tester, String screen) async {
  await expectLater(
    tester,
    meetsGuideline(androidTapTargetGuideline),
    reason: '$screen: tap targets ≥ 48 dp',
  );
  await expectLater(
    tester,
    meetsGuideline(labeledTapTargetGuideline),
    reason: '$screen: every tap target has a label',
  );
  await expectLater(
    tester,
    meetsGuideline(textContrastGuideline),
    reason: '$screen: text contrast',
  );
}

void main() {
  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';
    testWidgets('Given the $mode theme, then the main screens meet the '
        'Android tap-target, label and contrast guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      tester.view.physicalSize =
          const Size(390, 844) * tester.view.devicePixelRatio;
      addTearDown(tester.view.resetPhysicalSize);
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
      await checkGuidelines(tester, 'Today');

      for (final (icon, name) in [
        (Icons.stairs_outlined, 'Learn'),
        (Icons.menu_book_outlined, 'Library'),
        (Icons.insights_outlined, 'Progress'),
      ]) {
        await tester.tap(find.byIcon(icon).last);
        await pumpUntil(tester, find.text(name).last);
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pumpAndSettle();
        await checkGuidelines(tester, name);
      }
      handle.dispose();
    });
  }

  for (final (dark, scale) in [(false, 1.0), (true, 1.0), (false, 1.6)]) {
    final mode = '${dark ? 'dark' : 'light'} theme at $scale× text';
    testWidgets('Given the $mode, then deeper screens (settings, topic, '
        'guide, word, tables, sound lab, card form, session, feedback) meet '
        'the guidelines too', (tester) async {
      final handle = tester.ensureSemantics();
      tester.view.physicalSize =
          const Size(390, 844) * tester.view.devicePixelRatio;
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

      Future<void> open(Finder f, Finder until, String screen) async {
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await pumpUntil(tester, until);
        await tester.pumpAndSettle();
        await checkGuidelines(tester, screen);
      }

      Future<void> back() async {
        await tester.pageBack();
        await tester.pumpAndSettle();
      }

      await open(
        find.byTooltip('Settings'),
        find.text('New items per day'),
        'Settings',
      );
      await back();

      await tester.tap(find.byIcon(Icons.stairs_outlined).last);
      await pumpUntil(tester, find.byType(TopicCard));
      await open(
        find.byType(TopicCard).first,
        find.text(S.topicReadGuide),
        'Topic',
      );
      await open(find.text(S.topicReadGuide), find.byType(PageView), 'Guide');
      await back();
      await back();

      await tester.tap(find.byIcon(Icons.menu_book_outlined).last);
      await pumpUntil(tester, find.textContaining('entries'));
      await tester.enterText(find.byType(TextField), 'Kind');
      await tester.pump();
      await open(
        find.widgetWithText(ListTile, 'Kind'),
        find.byTooltip('Play slowly'),
        'Word',
      );
      await back();
      await tester.enterText(find.byType(TextField), '');
      await tester.pump();
      await open(find.text('Tables'), find.text('Alphabet'), 'Tables');
      await back();
      await open(find.text('Sound lab'), find.text('Start'), 'Sound lab');
      await open(
        find.text('Start'),
        find.text('Which word did you hear?'),
        'Sound lab trial',
      );
      await tester.pump(const Duration(seconds: 5));
      await back();
      await open(find.text('My card'), find.text('New card'), 'Card form');
      await back();

      await tester.tap(find.byIcon(Icons.wb_sunny_outlined).last);
      await pumpUntil(tester, find.byKey(TodayPage.primaryKey));
      await open(
        find.byKey(TodayPage.primaryKey),
        find.text('Continue'),
        'Intro card',
      );
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('Continue'));
        await pumpUntil(tester, find.byType(SessionView));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 300));
      }
      final bloc = tester.element(find.byType(SessionView)).read<SessionBloc>();
      await pumpUntilTrue(
        tester,
        () =>
            bloc.state is SessionRunning &&
            (bloc.state as SessionRunning).exercise != null,
      );
      await tester.pumpAndSettle();
      await checkGuidelines(tester, 'Exercise');
      final exercise = (bloc.state as SessionRunning).exercise!;
      bloc.add(AnswerSubmitted(wrongAnswerFor(exercise)));
      await pumpUntil(tester, find.text('Not quite'));
      await tester.pumpAndSettle();
      await checkGuidelines(tester, 'Feedback');
      await tester.pump(const Duration(seconds: 15));
      handle.dispose();
    });
  }
}
