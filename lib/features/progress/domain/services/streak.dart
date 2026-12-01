/// The streak and XP (BRIEF R10 as amended 2026-12-01). Both are computed
/// from data the app already stores, so nothing new is saved or backed up.
library;

import 'package:equatable/equatable.dart';

import 'package:stufe/features/srs/domain/entities/attempt_log.dart';

final class StreakInfo extends Equatable {
  const StreakInfo({
    required this.current,
    required this.longest,
    required this.todayDone,
    required this.forgiven,
  });

  static const none = StreakInfo(
    current: 0,
    longest: 0,
    todayDone: false,
    forgiven: {},
  );

  /// Studied days in the current run. Today, not studied yet, doesn't end it.
  final int current;
  final int longest;
  final bool todayDone;

  /// Days without practice that the current run forgave (one per week).
  final Set<DateTime> forgiven;

  @override
  List<Object?> get props => [current, longest, todayDone, forgiven];
}

DateTime _addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

DateTime _monday(DateTime d) => _addDays(d, -(d.weekday - DateTime.monday));

/// Days in a row that count as studied ([studiedDays], local midnights, as
/// `StudyRepository.studiedDays` returns them) up to [today]. One day
/// without practice in each Monday–Sunday week is forgiven, because one
/// missed day doesn't harm a habit (Lally et al. 2010); a second one in
/// the same week ends the run. Today never ends it: it is still open.
StreakInfo streak({
  required DateTime today,
  required Iterable<DateTime> studiedDays,
}) {
  final studied = studiedDays.where((d) => !d.isAfter(today)).toSet();
  if (studied.isEmpty) return StreakInfo.none;
  final first = studied.reduce((a, b) => a.isBefore(b) ? a : b);
  var run = 0;
  var longest = 0;
  var forgiven = <DateTime>{};
  for (var d = first; !d.isAfter(today); d = _addDays(d, 1)) {
    if (studied.contains(d)) {
      run++;
      if (run > longest) longest = run;
    } else if (d == today) {
      // Still open.
    } else if (run > 0 && !forgiven.any((f) => _monday(f) == _monday(d))) {
      forgiven = {...forgiven, d};
    } else {
      run = 0;
      forgiven = {};
    }
  }
  return StreakInfo(
    current: run,
    longest: longest,
    todayDone: studied.contains(today),
    forgiven: forgiven,
  );
}

/// XP for one answer: only first attempts earn it, weighted by the
/// result, so repeats and retries can't farm it. A wrong first attempt
/// still earns a little: the retrieval attempt itself helps (R1).
int xpFor(Verdict verdict, {required bool firstAttempt}) {
  if (!firstAttempt) return 0;
  return switch (verdict) {
    Verdict.correct || Verdict.override => 10,
    Verdict.almost => 5,
    Verdict.wrong => 2,
  };
}
