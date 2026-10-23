import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';

import '../../helpers/content_fixture.dart';
import 'today_page_fixtures.dart';

/// The Android guidelines on the Today states, in the test font. The
/// contrast check counts exact pixel colours around each text; real fonts
/// are anti-aliased differently on macOS and Linux, so with them a rule
/// line or an edge shade can win the count on CI and fail ink on paper.
void main() {
  late Curriculum curriculum;

  setUpAll(() async {
    curriculum = await loadRealCurriculum();
  });

  for (final dark in [false, true]) {
    testWidgets('Given Today (${dark ? 'dark' : 'light'}), then tap targets, '
        'labels and text contrast meet the Android guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      for (final i in [0, 1, 5, 7]) {
        await pumpToday(
          tester,
          todayStates[i].$2,
          curriculum: curriculum,
          dark: dark,
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      handle.dispose();
    });
  }
}
