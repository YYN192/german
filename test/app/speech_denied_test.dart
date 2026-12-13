import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/app.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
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
}
