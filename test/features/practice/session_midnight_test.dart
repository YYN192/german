import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/progress/domain/services/streak.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';

import '../../helpers/fakes.dart';
import '../../helpers/session_driver.dart';

void main() {
  test('Given a session started at 23:50 and finished after midnight, then '
      'its streak and milestones are judged on the day it ended, the day '
      'it counts for', () async {
    // Local times, so the test means the same in any time zone.
    final app = await setUpApp(now: DateTime(2026, 10, 1, 23, 50));
    final bloc = sl<SessionBloc>()..add(const SessionStarted());
    await bloc.stream.firstWhere((s) => s is! SessionLoading);
    app.clock.advance(const Duration(minutes: 20));

    final r = await runSession(bloc);

    final studied = (await sl<StudyRepository>().studiedDays(
      app.clock.nowUtc(),
    )).requireValue.keys;
    expect(studied, [DateTime(2026, 10, 2)]);
    expect(r.done.summary.streakDays, 1);
    expect(r.done.summary.milestones, [const TodayCounts()]);
    await bloc.close();
  });
}
