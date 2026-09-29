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
