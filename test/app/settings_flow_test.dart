import 'dart:convert';

// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/app.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';
import 'package:stufe/features/today/presentation/pages/today_page.dart';

import '../helpers/fakes.dart';
import '../helpers/pump.dart';

Future<TestApp> openSettings(WidgetTester tester) async {
  tester.view.physicalSize =
      const Size(390, 844) * tester.view.devicePixelRatio;
  addTearDown(tester.view.resetPhysicalSize);
  final app = (await tester.runAsync(setUpApp))!;
  await tester.pumpWidget(const StufeApp());
  await pumpUntil(tester, find.byKey(TodayPage.primaryKey));
  await tester.tap(find.byTooltip('Settings'));
  await pumpUntil(tester, find.text('New items per day'));
  return app;
}

Future<void> scrollTo(WidgetTester tester, String text) async {
  await tester.scrollUntilVisible(
    find.text(text),
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pump();
}

Future<Map<String, String>> hooks(WidgetTester tester) async =>
    (await tester.runAsync(() => sl<StudyRepository>().mnemonics()))!
        .requireValue;

void main() {
  testWidgets('Given Settings, when a backup is exported, imported after '
      'confirming, and progress is reset twice-confirmed, then each step '
      'does exactly that', (tester) async {
    final app = await openSettings(tester);
    await tester.runAsync(
      () => sl<StudyRepository>().setMnemonic(
        'noun-tag',
        'old hook',
        DateTime.utc(2026, 10, 1),
      ),
    );

    // Export through the share sheet.
    await scrollTo(tester, 'Export backup');
    await tester.tap(find.text('Export backup'));
    await pumpUntilTrue(tester, () => app.files.shared.isNotEmpty);
    final (name, json) = app.files.shared.single;
    expect(name, startsWith('stufe-backup-'));
    final exported = jsonDecode(json) as Map<String, Object?>;
    expect(exported['format'], 'stufe-backup');
    expect(
      (exported['notes']! as List).single,
      containsPair('itemId', 'noun-tag'),
    );

    // Import a backup whose only hook is on noun-kind.
    final note = {
      ...((exported['notes']! as List).single as Map<String, Object?>),
      'itemId': 'noun-kind',
      'mnemonic': 'new hook',
    };
    app.files.toPick = jsonEncode({
      ...exported,
      'notes': [note],
    });
    await scrollTo(tester, 'Import backup');
    await tester.tap(find.text('Import backup'));
    await pumpUntil(tester, find.text('Import backup?'));
    expect(find.textContaining('0 cards, 0 reviews'), findsOneWidget);
    await tester.tap(find.text('Replace progress'));
    await pumpUntil(tester, find.text('Progress restored.'));
    expect(await hooks(tester), {'noun-kind': 'new hook'});

    // Cancelling an import changes nothing.
    await tester.pump(const Duration(seconds: 5));
    await tester.tap(find.text('Import backup'));
    await pumpUntil(tester, find.text('Import backup?'));
    await tester.tap(find.text('Cancel'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(await hooks(tester), {'noun-kind': 'new hook'});

    // A file that is not a backup is refused.
    app.files.toPick = '{"hello": 1}';
    await tester.tap(find.text('Import backup'));
    await pumpUntil(tester, find.text('This file is not a Stufe backup.'));
    expect(await hooks(tester), {'noun-kind': 'new hook'});

    // Reset needs two confirmations.
    await tester.pump(const Duration(seconds: 5));
    await scrollTo(tester, 'Reset progress');
    await tester.tap(find.text('Reset progress'));
    await pumpUntil(tester, find.text('Reset all progress?'));
    await tester.tap(find.text('Continue'));
    await pumpUntil(tester, find.text('Are you sure?'));
    await tester.tap(find.text('Keep my progress'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(await hooks(tester), isNotEmpty);

    await tester.tap(find.text('Reset progress'));
    await pumpUntil(tester, find.text('Reset all progress?'));
    await tester.tap(find.text('Continue'));
    await pumpUntil(tester, find.text('Delete everything'));
    await tester.tap(find.text('Delete everything'));
    await pumpUntil(tester, find.text('All progress was reset.'));
    expect(await hooks(tester), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Given Settings, when a study setting changes, then the TTS '
      'engine is left alone; when the voice speed changes, it is updated '
      'once', (tester) async {
    final app = await openSettings(tester);
    Future<void> change(Settings Function(Settings) f) async {
      await tester.runAsync(() => sl<SettingsCubit>().update(f));
      await tester.pump();
    }

    final before = app.tts.configured;
    await change((s) => s.copyWith(newItemsPerDay: 12));
    await change((s) => s.copyWith(maxReviewsPerSession: 200));
    await change((s) => s.copyWith(desiredRetention: 0.88));
    expect(app.tts.configured, before);

    await change((s) => s.copyWith(normalRate: 0.55));
    expect(app.tts.configured, before + 1);
  });

  testWidgets('Given the reminder switch, when turned on, then it is '
      'scheduled at the chosen time; when permission is refused, it stays '
      'off', (tester) async {
    final app = await openSettings(tester);
    await scrollTo(tester, 'Daily reminder');

    app.reminders.granted = false;
    await tester.tap(find.text('Daily reminder'));
    await pumpUntil(
      tester,
      find.textContaining('Notifications are turned off'),
    );
    expect(sl<SettingsCubit>().state.reminderEnabled, isFalse);
    expect(app.reminders.scheduledAt, isNull);

    app.reminders.granted = true;
    await tester.tap(find.text('Daily reminder'));
    await pumpUntilTrue(tester, () => app.reminders.scheduledAt != null);
    expect(sl<SettingsCubit>().state.reminderEnabled, isTrue);
    expect(app.reminders.scheduledAt, 19 * 60);

    await tester.tap(find.text('Daily reminder'));
    await pumpUntilTrue(tester, () => app.reminders.scheduledAt == null);
    expect(sl<SettingsCubit>().state.reminderEnabled, isFalse);
  });
}
