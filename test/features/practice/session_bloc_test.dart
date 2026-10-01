import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/features/practice/domain/entities/evaluation.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/services/auto_answer.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';

import '../../helpers/fakes.dart';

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

void main() {
  late StudyRepository repo;

  setUp(() async {
    await setUpApp();
    repo = sl<StudyRepository>();
  });

  test('Given a fresh install, when a session starts, then it opens with an '
      'intro card for the first letter', () async {
    final bloc = sl<SessionBloc>()..add(const SessionStarted());
    final s = await next<SessionRunning>(bloc);
    expect(s.intro?.id, 'letter-a');
    expect(s.remaining, 20); // 10 intros + 10 first retrievals
    await bloc.close();
  });

  test(
    'Given an exercise, when answered correctly and continued, then the '
    'attempt is saved with an FSRS rating and the session moves on',
    () async {
      final bloc = sl<SessionBloc>()..add(const SessionStarted());
      final s = await nextExercise(bloc);
      bloc.add(
        AnswerSubmitted(correctAnswerFor(s.exercise!), responseMs: 2500),
      );
      final fb = await next<SessionRunning>(
        bloc,
        (x) => x.phase == SessionPhase.feedback,
      );
      expect(fb.pending!.evaluation, isA<Correct>());
      bloc.add(const FeedbackContinued());
      await next<SessionRunning>(bloc, (x) => x.entryKey != fb.entryKey);
      final logs = (await repo.attemptsForItem(s.exercise!.itemId))
          .requireValue;
      expect(logs.single.rating, isNotNull);
      expect(logs.single.responseMs, 2500);
      expect(logs.single.firstAttempt, isTrue);
      await bloc.close();
    },
  );

  test('Given a double tap on Check, then the answer is graded once', () async {
    final bloc = sl<SessionBloc>()..add(const SessionStarted());
    final s = await nextExercise(bloc);
    final answer = correctAnswerFor(s.exercise!);
    bloc
      ..add(AnswerSubmitted(answer))
      ..add(AnswerSubmitted(answer));
    await next<SessionRunning>(bloc, (x) => x.phase == SessionPhase.feedback);
    bloc
      ..add(const FeedbackContinued())
      ..add(const FeedbackContinued());
    await next<SessionRunning>(bloc, (x) => x.entryKey != s.entryKey);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final logs = (await repo.attemptsForItem(s.exercise!.itemId)).requireValue;
    expect(logs.length, 1);
    await bloc.close();
  });

  test('Given a wrong answer, then the item comes back 3–5 items later as a '
      'retry that does not re-rate FSRS', () async {
    final bloc = sl<SessionBloc>()..add(const SessionStarted());
    final s = await nextExercise(bloc);
    final itemId = s.exercise!.itemId;
    bloc.add(AnswerSubmitted(wrongAnswerFor(s.exercise!)));
    await next<SessionRunning>(bloc, (x) => x.phase == SessionPhase.feedback);
    bloc.add(const FeedbackContinued());
    var seen = 0;
    SessionRunning? retry;
    while (retry == null) {
      final e = await nextExercise(bloc);
      seen++;
      if (e.isRetry && e.exercise!.itemId == itemId) {
        retry = e;
        break;
      }
      bloc.add(AnswerSubmitted(correctAnswerFor(e.exercise!)));
      await next<SessionRunning>(
        bloc,
        (x) => x.phase == SessionPhase.feedback || x.entryKey != e.entryKey,
      );
      if (bloc.state case SessionRunning(phase: SessionPhase.feedback)) {
        bloc.add(const FeedbackContinued());
      }
      expect(seen, lessThan(20));
    }
    bloc.add(AnswerSubmitted(correctAnswerFor(retry.exercise!)));
    await next<SessionRunning>(
      bloc,
      (x) => x.phase == SessionPhase.feedback || x.entryKey != retry!.entryKey,
    );
    if (bloc.state case SessionRunning(phase: SessionPhase.feedback)) {
      bloc.add(const FeedbackContinued());
    }
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final logs = (await repo.attemptsForItem(itemId)).requireValue;
    expect(logs.first.verdict, Verdict.wrong);
    expect(logs.first.rating, isNotNull);
    final retries = logs.where((l) => !l.firstAttempt);
    expect(retries, isNotEmpty);
    expect(retries.every((l) => l.rating == null), isTrue);
    await bloc.close();
  });

  test('Given a wrong objective answer, when "I knew it" is pressed, then it '
      'is logged as an override rated Good and not retried', () async {
    final bloc = sl<SessionBloc>()..add(const SessionStarted());
    var s = await nextExercise(bloc);
    // Find an objective exercise (not a self-graded flashcard).
    while (s.exercise is FlashcardExercise) {
      bloc.add(AnswerSubmitted(correctAnswerFor(s.exercise!)));
      s = await nextExercise(bloc);
    }
    bloc.add(AnswerSubmitted(wrongAnswerFor(s.exercise!)));
    final fb = await next<SessionRunning>(
      bloc,
      (x) => x.phase == SessionPhase.feedback,
    );
    expect(fb.canOverride, isTrue);
    bloc.add(const AnswerOverridden());
    await next<SessionRunning>(bloc, (x) => x.pending?.overridden ?? false);
    bloc.add(const FeedbackContinued());
    await next<SessionRunning>(bloc, (x) => x.entryKey != fb.entryKey);
    final log = (await repo.attemptsForItem(s.exercise!.itemId))
        .requireValue
        .single;
    expect(log.verdict, Verdict.override);
    await bloc.close();
  });

  blocTest<SessionBloc, SessionState>(
    'Given a running session, when Finish is requested, then a summary is '
    'shown and the session row is closed',
    build: () => sl<SessionBloc>(),
    act: (bloc) async {
      bloc.add(const SessionStarted());
      await next<SessionRunning>(bloc);
      bloc.add(const SessionFinishRequested());
    },
    wait: const Duration(milliseconds: 300),
    verify: (bloc) async {
      expect(bloc.state, isA<SessionDone>());
      final sessions = (await repo.sessions()).requireValue;
      expect(sessions.single.endedAt, isNotNull);
    },
  );

  test('Given a reviewed card, when "Say it" results are logged, then the '
      'card and its review log are untouched: speaking never reaches FSRS '
      '(§5 E12)', () async {
    final bloc = sl<SessionBloc>()..add(const SessionStarted());
    final s = await nextExercise(bloc);
    final itemId = s.exercise!.itemId;
    bloc.add(AnswerSubmitted(correctAnswerFor(s.exercise!)));
    await next<SessionRunning>(bloc, (x) => x.phase == SessionPhase.feedback);
    bloc.add(const FeedbackContinued());
    await next<SessionRunning>(bloc, (x) => x.phase != SessionPhase.feedback);

    final cards = (await repo.cardsForItem(itemId)).requireValue;
    final logs = (await repo.attemptsForItem(itemId)).requireValue;
    bloc
      ..add(
        SpeechAttemptLogged(itemId: itemId, transcript: 'x', matched: false),
      )
      ..add(
        SpeechAttemptLogged(itemId: itemId, transcript: 'y', matched: true),
      );
    // Events run in order: once a later event is handled, both are saved.
    bloc.add(const SessionFinishRequested());
    await next<SessionDone>(bloc);

    expect((await repo.cardsForItem(itemId)).requireValue, cards);
    expect((await repo.attemptsForItem(itemId)).requireValue, logs);
    expect((await repo.speechStats()).requireValue, (attempts: 2, matched: 1));
    await bloc.close();
  });
}
