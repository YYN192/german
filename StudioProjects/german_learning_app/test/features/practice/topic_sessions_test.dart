import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/learn/presentation/cubit/course_cubit.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/entities/exercise_type.dart';
import 'package:stufe/features/practice/domain/services/auto_answer.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';

import '../../helpers/fakes.dart';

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

void main() {
  test('Given a fresh install, when each topic is practised from its guide, '
      'then the session runs to the end with only correct answers', () async {
    var app = await setUpApp();
    final topics = sl<CurriculumStore>().current.topics;
    final types = <ExerciseType>{};
    for (final t in topics) {
      await app.db.close();
      app = await setUpApp();
      // Learn → Topic → Guide: opening the guide unlocks its rule cards.
      await sl<CourseCubit>().markGuideOpened(t.id);
      final bloc = sl<SessionBloc>()
        ..add(SessionStarted(kind: SessionKind.topic, topicId: t.id));
      final r = await runSession(bloc);
      expect(r.done.emptyReason, isNull, reason: t.id);
      expect(r.exercises, isNotEmpty, reason: t.id);
      expect(r.done.summary.correctFirstTry, r.done.summary.firstAttempts);
      types.addAll(r.exercises.map((e) => e.type));
      await bloc.close();
    }
    await app.db.close();
    // New items start at the bottom of the ladder; the transfer and builder
    // extras add the practice-only types.
    expect(
      types,
      containsAll([
        ExerciseType.genderRule,
        // E23 is not listed: its rule card rotates randomly between E23
        // and E06, and app sessions use an unseeded Rng.
        ExerciseType.capitalisation,
        ExerciseType.verbGroupSort,
        ExerciseType.sentenceBuilder,
        ExerciseType.translate,
      ]),
    );
  }, timeout: const Timeout(Duration(minutes: 3)));
}
