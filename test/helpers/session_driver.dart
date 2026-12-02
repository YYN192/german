import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/services/auto_answer.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';

/// Drives a session to the end with correct answers; returns what was shown.
Future<({List<Exercise> exercises, SessionDone done})> runSession(
  SessionBloc bloc,
) async {
  final shown = <Exercise>[];
  var lastKey = -1;
  var lastPhase = SessionPhase.answering;
  for (var steps = 0; steps < 400; steps++) {
    final s = bloc.state;
    switch (s) {
      case SessionDone():
        return (exercises: shown, done: s);
      case SessionFailed(:final message):
        fail('session failed: $message');
      case SessionRunning(leech: _?):
        bloc.add(const LeechResolved());
      case SessionRunning(:final intro?) when s.entryKey != lastKey:
        lastKey = s.entryKey;
        expect(intro.id, isNotEmpty);
        bloc.add(const IntroContinued());
      case SessionRunning(:final exercise?, phase: SessionPhase.answering)
          when s.entryKey != lastKey || lastPhase != SessionPhase.answering:
        lastKey = s.entryKey;
        lastPhase = SessionPhase.answering;
        shown.add(exercise);
        bloc.add(AnswerSubmitted(correctAnswerFor(exercise), responseMs: 900));
      case SessionRunning(phase: SessionPhase.feedback)
          when lastPhase != SessionPhase.feedback:
        lastPhase = SessionPhase.feedback;
        bloc.add(const FeedbackContinued());
      default:
        break;
    }
    await bloc.stream.first.timeout(
      const Duration(seconds: 5),
      onTimeout: () => bloc.state,
    );
  }
  fail('session did not finish');
}

/// Waits for the next state matching [test].
Future<T> next<T extends SessionState>(
  SessionBloc bloc, [
  bool Function(T)? test,
]) async {
  final s = bloc.state;
  if (s is T && (test?.call(s) ?? true)) {
    return s;
  }
  return await bloc.stream.firstWhere((x) => x is T && (test?.call(x) ?? true))
      as T;
}

/// Continues through intro cards until an exercise is shown.
Future<SessionRunning> nextExercise(SessionBloc bloc) async {
  while (true) {
    final s = await next<SessionState>(bloc, (x) => x is! SessionLoading);
    if (s is SessionRunning &&
        s.exercise != null &&
        s.phase == SessionPhase.answering &&
        s.leech == null) {
      return s;
    }
    if (s is SessionRunning && s.intro != null) {
      bloc.add(const IntroContinued());
      await bloc.stream.firstWhere(
        (x) => x is! SessionRunning || x.entryKey != s.entryKey,
      );
      continue;
    }
    if (s is SessionDone) {
      throw StateError('session ended');
    }
    await bloc.stream.first;
  }
}
