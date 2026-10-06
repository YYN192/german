import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:stufe/core/random/rng.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/practice/domain/entities/answer.dart';
import 'package:stufe/features/practice/domain/entities/evaluation.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/evaluators/answer_evaluator.dart';
import 'package:stufe/features/practice/domain/generators/audio_generators.dart'
    as audio;
import 'package:stufe/features/practice/domain/generators/gen_context.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';

/// Accuracy for one contrast (ü/u, long/short a, …).
typedef ContrastScore = ({String contrast, int right, int total});

sealed class SoundLabState extends Equatable {
  const SoundLabState();

  @override
  List<Object?> get props => [];
}

final class SoundLabIdle extends SoundLabState {
  const SoundLabIdle();
}

final class SoundLabTrial extends SoundLabState {
  const SoundLabTrial({
    required this.index,
    required this.total,
    required this.exercise,
    this.evaluation,
  });

  /// 0-based.
  final int index;
  final int total;
  final MinimalPairExercise exercise;

  /// Set after the answer.
  final Evaluation? evaluation;

  @override
  List<Object?> get props => [index, total, exercise, evaluation];
}

final class SoundLabResults extends SoundLabState {
  const SoundLabResults(this.scores);

  /// Weakest contrast first.
  final List<ContrastScore> scores;

  int get right => scores.fold(0, (a, s) => a + s.right);
  int get total => scores.fold(0, (a, s) => a + s.total);

  @override
  List<Object?> get props => [scores];
}

/// Free minimal-pair training (§3.4, §5 E11): 20 unscheduled trials from all
/// pairs, logged for stats only, never touching FSRS.
class SoundLabCubit extends Cubit<SoundLabState> {
  SoundLabCubit({
    required this._curriculum,
    required this._repo,
    required this._clock,
    required this._newId,
    Rng? rng,
  }) : _rng = rng ?? Rng(),
       super(const SoundLabIdle());

  static const trials = 20;

  final CurriculumStore _curriculum;
  final StudyRepository _repo;
  final Clock _clock;
  final String Function() _newId;
  final Rng _rng;
  final _evaluator = const AnswerEvaluator();

  final _queue = <MinimalPairExercise>[];
  final _results = <(String contrast, bool right)>[];
  String? _sessionId;

  /// The letters, for the alphabet speller.
  List<Letter> get letters =>
      _curriculum.current.itemsOfType<Letter>().toList();

  Future<void> start() async {
    final c = _curriculum.current;
    final pairs = c.itemsOfType<MinimalPair>().toList();
    if (pairs.isEmpty) {
      return;
    }
    final ctx = GenContext(curriculum: c, rng: _rng);
    // Every pair once in random order, repeated until there are 20.
    final order = <MinimalPair>[];
    while (order.length < trials) {
      order.addAll(_rng.shuffled(pairs));
    }
    _queue
      ..clear()
      ..addAll([
        for (final p in order.take(trials))
          audio.minimalPair(null, p, ctx)! as MinimalPairExercise,
      ]);
    _results.clear();
    final id = _newId();
    _sessionId = id;
    await _repo.startSession(
      StudySession(
        id: id,
        kind: SessionKind.soundlab,
        startedAt: _clock.nowUtc(),
      ),
    );
    if (isClosed) {
      return;
    }
    emit(SoundLabTrial(index: 0, total: trials, exercise: _queue.first));
  }

  Future<void> answer(int choice, {int responseMs = 0}) async {
    final s = state;
    if (s is! SoundLabTrial || s.evaluation != null) {
      return;
    }
    final e = _evaluator.evaluate(
      s.exercise,
      ChoiceAnswer(choice),
      const Settings(),
    );
    _results.add((s.exercise.pair.contrast, e is Correct));
    await _repo.logAttempt(
      AttemptLog(
        itemId: s.exercise.itemId,
        exerciseType: s.exercise.type.code,
        verdict: e is Correct ? Verdict.correct : Verdict.wrong,
        responseMs: responseMs,
        reviewedAt: _clock.nowUtc(),
        sessionId: _sessionId,
      ),
    );
    if (isClosed) {
      return;
    }
    emit(
      SoundLabTrial(
        index: s.index,
        total: s.total,
        exercise: s.exercise,
        evaluation: e,
      ),
    );
  }

  Future<void> next() async {
    final s = state;
    if (s is! SoundLabTrial || s.evaluation == null) {
      return;
    }
    final i = s.index + 1;
    if (i < _queue.length) {
      emit(SoundLabTrial(index: i, total: s.total, exercise: _queue[i]));
      return;
    }
    final byContrast = <String, (int, int)>{};
    for (final (contrast, right) in _results) {
      final (r, t) = byContrast[contrast] ?? (0, 0);
      byContrast[contrast] = (r + (right ? 1 : 0), t + 1);
    }
    final scores = [
      for (final e in byContrast.entries)
        (contrast: e.key, right: e.value.$1, total: e.value.$2),
    ]..sort((a, b) => (a.right / a.total).compareTo(b.right / b.total));
    final id = _sessionId;
    if (id != null) {
      await _repo.finishSession(
        id,
        endedAt: _clock.nowUtc(),
        itemsDone: _results.length,
        correctFirstTry: _results.where((r) => r.$2).length,
      );
    }
    if (isClosed) {
      return;
    }
    emit(SoundLabResults(scores));
  }

  void reset() => emit(const SoundLabIdle());
}
