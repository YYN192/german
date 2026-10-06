import 'package:stufe/core/time/clock.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';
import 'package:stufe/features/today/domain/entities/today_inputs.dart';
import 'package:stufe/features/today/domain/services/today_planner.dart';

/// How many reviews fit in about five minutes at the learner's own pace
/// (the launcher shortcut; Today computes the same in its plan).
final class QuickLimit {
  const QuickLimit({
    required this._repo,
    required this._settings,
    required this._clock,
  });

  final StudyRepository _repo;
  final Settings Function() _settings;
  final Clock _clock;

  Future<int> call() async {
    final now = _clock.nowUtc();
    final monthAgo = now.subtract(const Duration(days: 30));
    final (paceR, firstR, msR) = await (
      _repo.sessionPace(monthAgo),
      _repo.firstAttemptsSince(monthAgo),
      _repo.medianResponseMsSince(monthAgo),
    ).wait;
    final settings = _settings();
    final first = firstR.valueOrNull;
    return estimatePace(
      TodayInputs(
        nowUtc: now,
        newItemsPerDay: settings.newItemsPerDay,
        maxReviewsPerSession: settings.maxReviewsPerSession,
        dueCount: 0,
        newToday: const NewItemsInfo(count: 0),
        anyNewLeft: false,
        introducedTotal: 0,
        introducedToday: 0,
        hasHistory: true,
        pace: [
          for (final p
              in paceR.valueOrNull ??
                  const <({int seconds, int answers, int intros})>[])
            PaceSample(
              seconds: p.seconds,
              answers: p.answers,
              intros: p.intros,
            ),
        ],
        firstAttempts30: first?.total ?? 0,
        wrongFirstAttempts30: first?.wrong ?? 0,
        medianResponseMs: msR.valueOrNull,
      ),
    ).quickLimit;
  }
}
