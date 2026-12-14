import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/features/practice/domain/services/auto_answer.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';

import '../helpers/fakes.dart';
import '../helpers/session_driver.dart';

const _overnight = Duration(hours: 19, minutes: 48);

void main() {
  test('Given a session left open overnight with nothing done, when it is '
      'finished, then the night counts as two minutes', () async {
    final app = await setUpApp();
    final bloc = sl<SessionBloc>()..add(const SessionStarted());
    await nextExercise(bloc);
    app.clock.advance(_overnight);

    bloc.add(const SessionFinishRequested());
    final done = await next<SessionDone>(bloc);

    expect(done.summary.itemsDone, 0);
    expect(done.summary.elapsed, const Duration(minutes: 2));
    await bloc.close();
  });

  test('Given pauses shorter than two minutes, when the session ends, then '
      'they all count in full', () async {
    final app = await setUpApp();
    final bloc = sl<SessionBloc>()..add(const SessionStarted());
    final shown = await nextExercise(bloc);
    app.clock.advance(const Duration(seconds: 90));
    bloc.add(AnswerSubmitted(correctAnswerFor(shown.exercise!)));
    await bloc.stream.first;
    app.clock.advance(const Duration(seconds: 90));

    bloc.add(const SessionFinishRequested());
    final done = await next<SessionDone>(bloc);

    expect(done.summary.elapsed, const Duration(minutes: 3));
    await bloc.close();
  });

  test('Given the device clock is set back during a session, when it ends, '
      'then the time is not negative', () async {
    final app = await setUpApp();
    final bloc = sl<SessionBloc>()..add(const SessionStarted());
    await nextExercise(bloc);
    app.clock.advance(const Duration(hours: -1));

    bloc.add(const SessionFinishRequested());
    final done = await next<SessionDone>(bloc);

    expect(done.summary.elapsed, Duration.zero);
    await bloc.close();
  });
}
