// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/app.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/features/practice/domain/services/auto_answer.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/practice/presentation/pages/session_page.dart';
import 'package:stufe/features/practice/presentation/widgets/session_widgets.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';
import 'package:stufe/features/today/presentation/pages/today_page.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump.dart';

final _now = DateTime.utc(2026, 10, 1, 8);

void main() {
  testWidgets('Given "Make it stick" is open, when it is swiped away, then '
      'the leech is resolved without a hook and marked as prompted, so it '
      'is not shown again', (tester) async {
    tester.view.physicalSize =
        const Size(390, 844) * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.runAsync(() async {
      await setUpApp(now: _now);
      // Only the seeded card, one lapse short of a leech.
      await sl<SettingsCubit>().update((s) => s.copyWith(newItemsPerDay: 0));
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
          lapses: leechThreshold - 1,
        ),
      ]);
    });
    await tester.pumpWidget(const StufeApp());
    await pumpUntil(tester, find.byKey(TodayPage.primaryKey));
    await tester.tap(find.byKey(TodayPage.primaryKey));
    await pumpUntil(tester, find.byType(SessionView));
    final bloc = tester.element(find.byType(SessionView)).read<SessionBloc>();
    await pumpUntilTrue(
      tester,
      () => switch (bloc.state) {
        SessionRunning(:final exercise?, phase: SessionPhase.answering) =>
          exercise.itemId == 'noun-kind',
        _ => false,
      },
    );

    final exercise = (bloc.state as SessionRunning).exercise!;
    bloc.add(AnswerSubmitted(wrongAnswerFor(exercise)));
    await pumpUntilTrue(
      tester,
      () =>
          bloc.state is SessionRunning &&
          (bloc.state as SessionRunning).phase == SessionPhase.feedback,
    );
    bloc.add(const FeedbackContinued());
    await pumpUntil(tester, find.byType(LeechSheet));
    // Let it finish sliding in, or the drag starts below the screen.
    await tester.pump(const Duration(seconds: 1));

    await tester.fling(find.text(S.makeItStick), const Offset(0, 800), 2000);
    await pumpUntilTrue(
      tester,
      () =>
          find.byType(LeechSheet).evaluate().isEmpty &&
          switch (bloc.state) {
            SessionRunning(:final leech) => leech == null,
            _ => true,
          },
    );

    final card = (await tester.runAsync(
      () => sl<StudyRepository>().cardsForItem('noun-kind'),
    ))!.requireValue.single;
    expect(card.leechPromptedAt, isNotNull);
    expect(card.suspended, isFalse);
    final notes = (await tester.runAsync(
      () => sl<StudyRepository>().mnemonics(),
    ))!.requireValue;
    expect(notes.containsKey('noun-kind'), isFalse);
  });
}
