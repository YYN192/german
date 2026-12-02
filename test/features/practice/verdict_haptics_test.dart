import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/app.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/features/practice/domain/services/answer_sounds.dart';
import 'package:stufe/features/practice/domain/services/auto_answer.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/practice/presentation/pages/session_page.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';
import 'package:stufe/features/today/presentation/pages/today_page.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump.dart';

final _now = DateTime.utc(2026, 10, 1, 8);

void main() {
  for (final soundsOn in [true, false]) {
    testWidgets(
      'Given a session with answer sounds ${soundsOn ? 'on' : 'off'}, '
      'when a wrong answer is checked, then the reject vibration'
      '${soundsOn ? ' and the wrong tone' : ''}; when the retry is right, '
      'then the confirm vibration'
      '${soundsOn ? ' and the correct tone' : ''}',
      (tester) async {
        final sounds = FakeAnswerSounds();
        tester.view.physicalSize =
            const Size(390, 844) * tester.view.devicePixelRatio;
        addTearDown(tester.view.resetPhysicalSize);
        final haptics = <Object?>[];
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'HapticFeedback.vibrate') {
              haptics.add(call.arguments);
            }
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          ),
        );
        await tester.runAsync(() async {
          await setUpApp(now: _now);
          sl
            ..unregister<AnswerSounds>()
            ..registerSingleton<AnswerSounds>(sounds);
          // One due card and no new items, so the retry comes straight back.
          await sl<SettingsCubit>().update(
            (s) => s.copyWith(newItemsPerDay: 0, answerSounds: soundsOn),
          );
          await sl<StudyRepository>().saveCards([
            StudyCard(
              itemId: 'noun-kind',
              facet: const GenderFacet(),
              state: CardState.review,
              due: _now.subtract(const Duration(hours: 1)),
              createdAt: DateTime.utc(2026, 8, 1),
              lastReview: DateTime.utc(2026, 9, 20),
              stability: 6,
              difficulty: 7,
              reps: 9,
            ),
          ]);
        });
        await tester.pumpWidget(const StufeApp());
        await pumpUntil(tester, find.byKey(TodayPage.primaryKey));
        await tester.tap(find.byKey(TodayPage.primaryKey));
        await pumpUntil(tester, find.byType(SessionView));
        final bloc = tester
            .element(find.byType(SessionView))
            .read<SessionBloc>();

        Future<SessionRunning> answering(int after) async {
          await pumpUntilTrue(
            tester,
            () => switch (bloc.state) {
              SessionRunning(:final exercise?, :final entryKey) =>
                exercise.itemId == 'noun-kind' &&
                    entryKey != after &&
                    (bloc.state as SessionRunning).phase ==
                        SessionPhase.answering,
              _ => false,
            },
          );
          return bloc.state as SessionRunning;
        }

        Future<void> feedback() => pumpUntilTrue(
          tester,
          () =>
              bloc.state is SessionRunning &&
              (bloc.state as SessionRunning).phase == SessionPhase.feedback,
        );

        final first = await answering(-1);
        bloc.add(AnswerSubmitted(wrongAnswerFor(first.exercise!)));
        await feedback();
        expect(haptics, ['HapticFeedbackType.errorNotification']);
        expect(sounds.played, soundsOn ? [AnswerSound.wrong] : isEmpty);

        bloc.add(const FeedbackContinued());
        final retry = await answering(first.entryKey);
        bloc.add(AnswerSubmitted(correctAnswerFor(retry.exercise!)));
        await feedback();
        expect(haptics, [
          'HapticFeedbackType.errorNotification',
          'HapticFeedbackType.successNotification',
        ]);
        expect(
          sounds.played,
          soundsOn ? [AnswerSound.wrong, AnswerSound.correct] : isEmpty,
        );
      },
    );
  }
}
