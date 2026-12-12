// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/text/text_helpers.dart';
import 'package:stufe/features/content/domain/entities/course.dart';
import 'package:stufe/features/learn/presentation/cubit/course_cubit.dart';
import 'package:stufe/features/learn/presentation/pages/course_page.dart';

import '../../helpers/content_fixture.dart';
import '../../helpers/widget_harness.dart';

const _topic = Topic(
  id: 'alphabet',
  lessonId: 'lesson01',
  title: 'The German alphabet',
  subtitle: 'Letter names',
  order: 1,
);

TopicInfo _info({double mastery = 0, int introduced = 0}) => TopicInfo(
  topic: _topic,
  mastery: mastery,
  itemCount: 30,
  introduced: introduced,
  guideOpened: false,
);

void main() {
  Future<void> pumpCard(
    WidgetTester tester,
    TopicInfo info, {
    bool isNext = false,
  }) async {
    final curriculum = await tester.runAsync(loadRealCurriculum);
    await pumpWithProviders(
      tester,
      Scaffold(
        body: TopicCard(info: info, step: 3, isNext: isNext, onTap: () {}),
      ),
      curriculum: curriculum!,
    );
  }

  testWidgets('Given the next step, then it says "Next" with its progress', (
    tester,
  ) async {
    await pumpCard(tester, _info(introduced: 3), isNext: true);
    expect(
      find.text('${S.learnNext} · ${nb('3 of 30 started')}'),
      findsOneWidget,
    );
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('Given an untouched topic, then no percentage and no "Next"', (
    tester,
  ) async {
    await pumpCard(tester, _info());
    expect(find.text(nb('0 of 30 started')), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
    expect(find.textContaining(S.learnNext), findsNothing);
  });

  testWidgets('Given a fully secure topic, then a check replaces the number', (
    tester,
  ) async {
    await pumpCard(tester, _info(mastery: 1, introduced: 30));
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.text(nb('30 of 30 started · 100% secure')), findsOneWidget);
  });
}
