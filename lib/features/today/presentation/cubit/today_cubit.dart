import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:stufe/core/events/progress_changes.dart';
import 'package:stufe/core/result/result.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/course.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/practice/domain/services/session_builder.dart';
import 'package:stufe/features/practice/domain/usecases/session_usecases.dart';
import 'package:stufe/features/progress/domain/services/streak.dart';
import 'package:stufe/features/progress/domain/services/study_stats.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';
import 'package:stufe/features/srs/domain/services/facet_unlocker.dart';
import 'package:stufe/features/srs/domain/services/spaced_repetition_scheduler.dart';
import 'package:stufe/features/today/domain/entities/today_inputs.dart';
import 'package:stufe/features/today/domain/entities/today_plan.dart';
import 'package:stufe/features/today/domain/services/study_week.dart';
import 'package:stufe/features/today/domain/services/today_planner.dart';
import 'package:stufe/features/today/domain/services/today_surface.dart';

/// An item that keeps slipping (a leech): how to show it.
final class WeakSpot extends Equatable {
  const WeakSpot({
    required this.itemId,
    required this.display,
    required this.lapses,
    this.gender,
    this.lemma,
  });

  final String itemId;

  /// The item's display form ("der Wein", "zusammen").
  final String display;
  final int lapses;

  /// For nouns: the badge and the bare lemma, so colour is never alone.
  final Gender? gender;
  final String? lemma;

  @override
  List<Object?> get props => [itemId, display, lapses, gender, lemma];
}

/// The learner's step in the course (one lesson's staircase).
final class CourseStep extends Equatable {
  const CourseStep({
    required this.unit,
    required this.step,
    required this.total,
    required this.topicId,
    required this.topicTitle,
    required this.mastery,
    required this.steps,
    required this.allStarted,
    required this.guideOpened,
  });

  /// "Unit 1".
  final String unit;

  /// 1-based position of [topicId] in its lesson.
  final int step;
  final int total;
  final String topicId;
  final String topicTitle;

  /// Mastery of the current step, 0–1.
  final double mastery;

  /// Mastery of every step in the lesson, in order (the staircase).
  final List<double> steps;

  /// Every step's items are introduced; [topicId] is the weakest step.
  final bool allStarted;
  final bool guideOpened;

  @override
  List<Object?> get props => [
    unit,
    step,
    total,
    topicId,
    topicTitle,
    mastery,
    steps,
    allStarted,
    guideOpened,
  ];
}

sealed class TodayState extends Equatable {
  const TodayState();

  @override
  List<Object?> get props => [];
}

final class TodayLoading extends TodayState {
  const TodayLoading();
}

final class TodayFailed extends TodayState {
  const TodayFailed(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

final class TodayReady extends TodayState {
  const TodayReady({
    required this.plan,
    required this.today,
    required this.streak,
    required this.xp,
    required this.surface,
    required this.week,
    required this.course,
    required this.weakSpots,
    required this.reminderOffer,
  });

  final TodayPlan plan;

  /// Today's local date (midnight).
  final DateTime today;
  final StreakInfo streak;

  /// XP earned in total.
  final int xp;
  final SurfaceText surface;

  /// Null on the first run (no week before the first studied day).
  final StudyWeek? week;
  final CourseStep? course;
  final List<WeakSpot> weakSpots;

  /// Offer the daily reminder (once ever, in the first finished state).
  final bool reminderOffer;

  @override
  List<Object?> get props => [
    plan,
    today,
    streak,
    xp,
    surface,
    week,
    course,
    weakSpots,
    reminderOffer,
  ];
}

class TodayCubit extends Cubit<TodayState>
    with ReloadsOnProgressChange<TodayState> {
  TodayCubit({
    required this._repo,
    required this._curriculum,
    required this._settings,
    required this._clock,
    required this._unlocker,
    required this._scheduler,
    Stream<void>? changes,
  }) : super(const TodayLoading()) {
    reloadOn(changes);
  }

  @override
  Future<void> reload() => load();

  final StudyRepository _repo;
  final CurriculumStore _curriculum;
  final Settings Function() _settings;
  final Clock _clock;
  final FacetUnlocker _unlocker;
  final SpacedRepetitionScheduler _scheduler;

  Future<void> load() async {
    final c = _curriculum.current;
    final now = _clock.nowUtc();
    final settings = _settings();
    final dayStart = startOfLocalDayUtc(now);
    final monthAgo = now.subtract(const Duration(days: 30));
    final today = localDay(now);
    final endOfTomorrow = DateTime(
      today.year,
      today.month,
      today.day + 2,
    ).toUtc();
    // Independent reads, in parallel (all SQL aggregates but allCards).
    final (
      (dueR, introR, todayIntroR, paceMsR, xpR),
      (cardsR, studiedR, countsR, paceR, guidesR),
    ) = await (
      (
        _repo.dueCards(now),
        _repo.introducedItemIds(),
        _repo.introducedSince(dayStart),
        _repo.medianResponseMsSince(monthAgo),
        _repo.xpTotals(now),
      ).wait,
      (
        _repo.allCards(),
        _repo.studiedDays(now),
        _repo.todayCounts(
          nowUtc: now,
          dayStartUtc: dayStart,
          monthAgoUtc: monthAgo,
          weekEndUtc: now.add(const Duration(days: 7)),
          tomorrowEndUtc: endOfTomorrow,
        ),
        _repo.sessionPace(monthAgo),
        _repo.openedGuideTopicIds(),
      ).wait,
    ).wait;
    if (isClosed) {
      return;
    }
    for (final Result<Object?> r in [
      dueR,
      introR,
      todayIntroR,
      paceMsR,
      xpR,
      cardsR,
      studiedR,
      countsR,
      paceR,
      guidesR,
    ]) {
      if (r case Err(:final failure)) {
        emit(TodayFailed(failure.message));
        return;
      }
    }
    final introduced = introR.requireValue;
    final cards = cardsR.requireValue;
    final due = dueR.requireValue.where((d) => c.contains(d.itemId)).length;
    final introducedToday = todayIntroR.requireValue;
    final cap = settings.newItemsPerDay - introducedToday;
    final newItems = selectNewItems(
      c,
      introduced: introduced,
      count: cap > 0 ? cap : 0,
    );
    final nextNew = selectNewItems(c, introduced: introduced, count: 1);
    final nextTopic = nextNew.isEmpty ? null : _topicOf(c, nextNew.first);
    final newTopic = newItems.isEmpty ? null : _topicOf(c, newItems.first);
    final guides = guidesR.requireValue;
    final byItem = <String, List<StudyCard>>{};
    for (final card in cards) {
      (byItem[card.itemId] ??= []).add(card);
    }
    final course = _courseStep(c, nextTopic, byItem, guides);
    final weak = _weakSpots(c, cards);
    final studied = studiedR.requireValue;
    final counts = countsR.requireValue;
    final review = [
      for (final card in cards)
        if (!card.suspended &&
            card.state == CardState.review &&
            c.contains(card.itemId))
          card,
    ];
    final guideTopic =
        nextTopic != null &&
            !guides.contains(nextTopic.id) &&
            c.guideFor(nextTopic.id) != null
        ? nextTopic
        : null;
    TodayInputs inputs(double? meanRecall) => TodayInputs(
      nowUtc: now,
      newItemsPerDay: settings.newItemsPerDay,
      maxReviewsPerSession: settings.maxReviewsPerSession,
      dueCount: due,
      newToday: NewItemsInfo(
        count: newItems.length,
        topicId: newTopic?.id,
        topicTitle: newTopic?.title,
        nounOne: newTopic?.newNounOne ?? 'item',
        nounOther: newTopic?.newNounOther ?? 'items',
      ),
      anyNewLeft: nextNew.isNotEmpty,
      introducedTotal: introduced.length,
      introducedToday: introducedToday,
      hasHistory: cards.isNotEmpty || studied.isNotEmpty,
      today: TodayTotals(
        answers: counts.answers,
        firstAttempts: counts.firstAttempts,
        firstTryCorrect: counts.firstTryCorrect,
        catchUpFirstAttempts: counts.catchUpFirstAttempts,
        minutes: counts.minutes,
      ),
      studiedDays: studied,
      pace: [
        for (final p in paceR.requireValue)
          PaceSample(seconds: p.seconds, answers: p.answers, intros: p.intros),
      ],
      firstAttempts30: counts.monthFirstAttempts,
      wrongFirstAttempts30: counts.monthWrong,
      medianResponseMs: paceMsR.requireValue,
      dueSoon7: counts.dueWeek,
      tomorrowDue: counts.dueTomorrow,
      nextDue: counts.nextDue,
      leechItemIds: [for (final w in weak) w.itemId],
      nextGuideTopicId: guideTopic?.id,
      nextGuideTopicTitle: guideTopic?.title,
      stepTopicId: course?.allStarted ?? true ? null : course!.topicId,
      stepTopicTitle: course?.topicTitle,
      stepMastery: course?.mastery ?? 1,
      meanRecall: meanRecall,
      reviewCards: review.length,
    );
    var plan = planToday(inputs(null));
    // Mean recall is only shown when welcoming back after a break, so it
    // is only computed then (1.4 ms over a year's Review cards).
    if (plan.hero case CatchUpHero(welcome: true) when review.isNotEmpty) {
      final recall =
          review.fold<double>(
            0,
            (sum, card) => sum + _scheduler.retrievability(card, now),
          ) /
          review.length;
      plan = planToday(inputs(recall));
    }
    emit(
      TodayReady(
        plan: plan,
        today: today,
        streak: streak(today: today, studiedDays: studied.keys),
        xp: xpR.requireValue.total,
        surface: surfaceText(
          local: now.toLocal(),
          surface: c.course.todaySurface,
          introduced: introduced,
          lemmaOf: (id) => switch (c.item(id)) {
            final Noun n => n.lemma,
            _ => null,
          },
        ),
        week: plan.hero is FirstRunHero && studied.isEmpty
            ? null
            : studyWeek(
                today: today,
                studiedDays: studied.keys,
                target: settings.weeklyTarget,
              ),
        course: course,
        weakSpots: weak,
        reminderOffer:
            plan.hero is FinishedHero &&
            !settings.reminderEnabled &&
            !settings.reminderOfferShown,
      ),
    );
  }

  /// The course topic [item] is introduced from (the first in course order
  /// that holds it), or null for the learner's own cards.
  static Topic? _topicOf(Curriculum c, ContentItem item) {
    for (final t in c.topics) {
      if (item.topicIds.contains(t.id)) {
        return t;
      }
    }
    return null;
  }

  CourseStep? _courseStep(
    Curriculum c,
    Topic? next,
    Map<String, List<StudyCard>> byItem,
    Set<String> guides,
  ) {
    final lessons = c.course.lessons;
    if (lessons.isEmpty) {
      return null;
    }
    final lesson = next == null
        ? lessons.last
        : lessons.firstWhere(
            (l) => l.id == next.lessonId,
            orElse: () => lessons.last,
          );
    final steps = [
      for (final t in lesson.topics)
        topicMastery(
          c,
          t.id,
          byItem,
          (id) => _unlocker.allFacets(c.item(id)!).length,
        ),
    ];
    if (lesson.topics.isEmpty) {
      return null;
    }
    var index = next == null ? -1 : lesson.topics.indexOf(next);
    final allStarted = index < 0;
    if (allStarted) {
      // Everything introduced: point at the weakest step.
      index = 0;
      for (var k = 1; k < steps.length; k++) {
        if (steps[k] < steps[index]) {
          index = k;
        }
      }
    }
    final topic = lesson.topics[index];
    final unit = lesson.title.split(' — ').first;
    return CourseStep(
      unit: unit,
      step: index + 1,
      total: lesson.topics.length,
      topicId: topic.id,
      topicTitle: topic.title,
      mastery: steps[index],
      steps: steps,
      allStarted: allStarted,
      guideOpened: guides.contains(topic.id),
    );
  }

  static List<WeakSpot> _weakSpots(Curriculum c, List<StudyCard> cards) {
    final leeches =
        cards.where((card) => card.isLeech && !card.suspended).toList()
          ..sort((a, b) => b.lapses.compareTo(a.lapses));
    final seen = <String>{};
    final weak = <WeakSpot>[];
    for (final l in leeches) {
      final item = c.item(l.itemId);
      if (item == null || !seen.add(item.id)) {
        continue;
      }
      weak.add(
        WeakSpot(
          itemId: item.id,
          display: item.display,
          lapses: l.lapses,
          gender: item is Noun ? item.gender : null,
          lemma: item is Noun ? item.lemma : null,
        ),
      );
      if (weak.length == 5) {
        break;
      }
    }
    return weak;
  }
}
