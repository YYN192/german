// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/progress/presentation/cubit/progress_cubit.dart';
import 'package:stufe/features/progress/presentation/pages/progress_page.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';

import '../../helpers/fakes.dart';
import '../../helpers/widget_harness.dart';

final _now = DateTime.utc(2026, 10, 1, 8);

AttemptLog log(
  String item,
  int msAgoMinutes, {
  Rating? rating = Rating.good,
  CardState? before = CardState.review,
  int ms = 3000,
  bool first = true,
}) => AttemptLog(
  itemId: item,
  exerciseType: 'E02',
  verdict: rating == Rating.again ? Verdict.wrong : Verdict.correct,
  rating: rating,
  responseMs: ms,
  reviewedAt: _now.subtract(Duration(minutes: msAgoMinutes)),
  stateBefore: before,
  firstAttempt: first,
);

StudyCard card(String item, {DateTime? due, int lapses = 0, double? s}) =>
    StudyCard(
      itemId: item,
      facet: const MeaningFacet(),
      state: s == null ? CardState.learning : CardState.review,
      due: due ?? _now,
      createdAt: _now,
      lapses: lapses,
      stability: s,
    );

void main() {
  for (final (name, size, scale, dark) in [
    ('a 360 dp phone at 1.6× text', const Size(360, 640), 1.6, false),
    ('dark mode', const Size(390, 844), 1.0, true),
  ]) {
    testWidgets('Given history, when Progress is shown on $name, then it '
        'renders without overflow', (tester) async {
      await tester.runAsync(() async {
        await setUpApp(now: _now);
        final repo = sl<StudyRepository>();
        await repo.saveCards([card('noun-tag', lapses: 5, s: 2)]);
        await repo.logAttempt(log('noun-tag', 10, ms: 9000));
        await repo.logAttempt(log('noun-tag', 20, ms: 8000));
      });
      final cubit = sl<ProgressCubit>();
      await tester.runAsync(cubit.load);
      await pumpWithProviders(
        tester,
        BlocProvider.value(value: cubit, child: const ProgressPage()),
        curriculum: sl<CurriculumStore>().current,
        size: size,
        textScale: scale,
        dark: dark,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('progress-streak')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('True retention'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.scrollUntilVisible(
        find.text('Leeches'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('der Tag'), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.runAsync(cubit.close);
    });
  }
}
