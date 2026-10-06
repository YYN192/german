import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/result/result.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/practice/domain/services/session_builder.dart';
import 'package:stufe/features/practice/domain/usecases/session_usecases.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/settings/domain/services/reminder_scheduler.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';
import 'package:stufe/features/today/domain/entities/today_inputs.dart';
import 'package:stufe/features/today/domain/services/reminder_plan.dart';
import 'package:stufe/features/today/domain/services/today_planner.dart';

/// Reschedules the reminders from the current data (at startup, after a
/// settings change or an import, and after every session). Cancels them
/// when the reminder is off.
final class RefreshReminders {
  const RefreshReminders({
    required this._repo,
    required this._curriculum,
    required this._settings,
    required this._clock,
    required this._reminders,
  });

  final StudyRepository _repo;
  final CurriculumStore _curriculum;
  final Settings Function() _settings;
  final Clock _clock;
  final ReminderScheduler _reminders;

  Future<void> call() async {
    final settings = _settings();
    if (!settings.reminderEnabled) {
      await _reminders.cancel();
      return;
    }
    final c = _curriculum.current;
    final now = _clock.nowUtc();
    final monthAgo = now.subtract(const Duration(days: 30));
    final (cardsR, studiedR, paceR, firstR, msR, introR, todayR) = await (
      _repo.allCards(),
      _repo.studiedDays(now),
      _repo.sessionPace(monthAgo),
      _repo.firstAttemptsSince(monthAgo),
      _repo.medianResponseMsSince(monthAgo),
      _repo.introducedItemIds(),
      _repo.introducedSince(startOfLocalDayUtc(now)),
    ).wait;
    for (final Result<Object?> r in [
      cardsR,
      studiedR,
      paceR,
      firstR,
      msR,
      introR,
      todayR,
    ]) {
      if (r is Err) {
        return;
      }
    }
    final studied = studiedR.requireValue;
    final first = firstR.requireValue;
    final inputs = TodayInputs(
      nowUtc: now,
      newItemsPerDay: settings.newItemsPerDay,
      maxReviewsPerSession: settings.maxReviewsPerSession,
      dueCount: 0,
      newToday: const NewItemsInfo(count: 0),
      anyNewLeft: true,
      introducedTotal: introR.requireValue.length,
      introducedToday: todayR.requireValue,
      hasHistory: true,
      studiedDays: studied,
      pace: [
        for (final p in paceR.requireValue)
          PaceSample(seconds: p.seconds, answers: p.answers, intros: p.intros),
      ],
      firstAttempts30: first.total,
      wrongFirstAttempts30: first.wrong,
      medianResponseMs: msR.requireValue,
    );
    final pace = estimatePace(inputs);
    final notes = planReminders(
      nowUtc: now,
      minutesOfDay: settings.reminderMinutes,
      studiedToday: studied.containsKey(localDay(now)),
      dueDatesUtc: [
        for (final card in cardsR.requireValue)
          if (!card.suspended && c.contains(card.itemId)) card.due,
      ],
      newItemsPerDay: settings.newItemsPerDay,
      introducedToday: todayR.requireValue,
      anyNewLeft: selectNewItems(
        c,
        introduced: introR.requireValue,
        count: 1,
      ).isNotEmpty,
      maxReviewsPerSession: settings.maxReviewsPerSession,
      budget: dailyBudget(inputs, pace),
      pace: pace,
    );
    await _reminders.schedule([
      for (final n in notes)
        (
          atUtc: n.atUtc,
          body: switch (n.kind) {
            ReminderKind.reviews => S.reminderReviews(n.reviews, n.minutes),
            ReminderKind.backlog => S.reminderBacklog(n.reviews, n.minutes),
            ReminderKind.newOnly => S.reminderNew(n.minutes),
          },
        ),
    ]);
  }
}
