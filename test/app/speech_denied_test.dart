// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/app.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/settings/presentation/pages/settings_pages.dart';
import 'package:stufe/features/speech/domain/services/speech_recognizer.dart';
import 'package:stufe/features/speech/presentation/cubit/speech_availability_cubit.dart';
import 'package:stufe/features/today/presentation/pages/today_page.dart';

import '../helpers/fakes.dart';
import '../helpers/pump.dart';

/// #9: the recogniser state lives only in memory, so after a refusal and a
/// restart "Say it" came back and Android asked again.
void main() {
  testWidgets('Given the microphone refused, when the first Say it asks, '
      'then speaking exercises are turned off in Settings', (tester) async {
    await tester.runAsync(
      () => setUpApp(
        stt: FakeRecognizer(
          state: const RecognizerState(RecognizerStatus.denied),
        ),
      ),
    );
    await tester.pumpWidget(const StufeApp());
    await pumpUntil(tester, find.byKey(TodayPage.primaryKey));

    await tester.runAsync(sl<SpeechAvailabilityCubit>().ensureRecognizer);
    await tester.pump();

    expect(sl<SettingsCubit>().state.speakingEnabled, isFalse);
  });

  testWidgets('Given speaking turned off by a refusal, when the learner '
      'turns it on in Settings, then it is on without a restart', (
    tester,
  ) async {
    await tester.runAsync(
      () => setUpApp(
        stt: FakeRecognizer(
          state: const RecognizerState(RecognizerStatus.denied),
        ),
      ),
    );
    await tester.pumpWidget(const StufeApp());
    await pumpUntil(tester, find.byKey(TodayPage.primaryKey));
    await tester.runAsync(sl<SpeechAvailabilityCubit>().ensureRecognizer);
    await tester.pump();
    await tester.tap(find.byTooltip(S.settings));
    await pumpUntil(tester, find.byType(SettingsPage));
    final toggle = find.widgetWithText(SwitchListTile, 'Speaking exercises');
    await tester.scrollUntilVisible(
      toggle,
      200,
      scrollable: find
          .descendant(
            of: find.byType(SettingsPage),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    await tester.ensureVisible(toggle);
    await tester.pumpAndSettle();
    await tester.tap(toggle);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();

    expect(sl<SettingsCubit>().state.speakingEnabled, isTrue);
    expect(
      sl<SpeechAvailabilityCubit>().state.recognizer.status,
      RecognizerStatus.unknown,
    );
  });
}
