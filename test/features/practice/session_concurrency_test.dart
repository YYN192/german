import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/features/practice/domain/services/auto_answer.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';

import '../../helpers/fakes.dart';
import '../../helpers/gated_repository.dart';
import 'session_bloc_test.dart' show next, nextExercise;

/// W1: event handlers used to be sequential per event type only, so events
/// of different types could interleave at every await.
void main() {
  late GatedStudyRepository gated;

  setUp(() async {
    await setUpApp();
    final real = sl<StudyRepository>();
    gated = GatedStudyRepository(real);
    sl
      ..unregister<StudyRepository>()
      ..registerSingleton<StudyRepository>(gated);
  });

  Future<(SessionBloc, SessionRunning)> toFeedback() async {
    final bloc = sl<SessionBloc>()..add(const SessionStarted());
    final s = await nextExercise(bloc);
    bloc.add(AnswerSubmitted(correctAnswerFor(s.exercise!)));
    final fb = await next<SessionRunning>(
      bloc,
      (x) => x.phase == SessionPhase.feedback,
    );
    return (bloc, fb);
  }

  test('Given Continue is still saving, when Finish arrives, then the '
      'answer is saved exactly once and the session ends', () async {
    final (bloc, fb) = await toFeedback();
    final itemId = fb.exercise!.itemId;

    gated.hold();
    bloc.add(const FeedbackContinued());
    await gated.reached; // Continue's handler is suspended mid-write.
    bloc.add(const SessionFinishRequested());
    await Future<void>.delayed(const Duration(milliseconds: 20));
    gated.release();

    final done = await next<SessionDone>(bloc);
    final logs = (await gated.attemptsForItem(itemId)).requireValue;
    expect(logs, hasLength(1));
    expect(done.summary.itemsDone, 1);
    await bloc.close();
  });

  test('Given Continue is still saving, when "I knew it" arrives, then it '
      'does not change an answer that is already being saved', () async {
    final (bloc, fb) = await toFeedback();
    final itemId = fb.exercise!.itemId;

    gated.hold();
    bloc.add(const FeedbackContinued());
    await gated.reached;
    bloc.add(const AnswerOverridden());
    await Future<void>.delayed(const Duration(milliseconds: 20));
    gated.release();

    await next<SessionRunning>(bloc, (x) => x.entryKey != fb.entryKey);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final logs = (await gated.attemptsForItem(itemId)).requireValue;
    expect(logs, hasLength(1));
    // The next item is shown in its answering phase, not "overridden".
    expect((bloc.state as SessionRunning).pending, isNull);
    await bloc.close();
  });
}
