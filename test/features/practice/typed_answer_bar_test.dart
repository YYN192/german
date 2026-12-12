// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/practice/presentation/exercises/common.dart';

import '../../helpers/content_fixture.dart';
import '../../helpers/widget_harness.dart';

void main() {
  late Curriculum c;
  setUpAll(() async => c = await loadRealCurriculum());

  testWidgets('Given an empty answer field, then it prompts for an answer '
      'and Check is off; when something is typed, then Check turns on', (
    tester,
  ) async {
    final checked = <String>[];
    await pumpWithProviders(
      tester,
      TypedAnswerBar(onCheck: (text, _) => checked.add(text)),
      curriculum: c,
    );
    FilledButton check() =>
        tester.widget<FilledButton>(find.byKey(TypedAnswerBar.checkKey));

    expect(find.text(S.typeAnswerPrompt), findsOneWidget);
    expect(check().onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'Kind');
    await tester.pump();
    await tester.tap(find.byKey(TypedAnswerBar.checkKey));

    expect(check().onPressed, isNotNull);
    expect(checked, ['Kind']);
  });
}
