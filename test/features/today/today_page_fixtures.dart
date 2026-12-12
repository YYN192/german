import 'package:bloc_test/bloc_test.dart';
// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/progress/domain/services/streak.dart';
import 'package:stufe/features/today/domain/entities/today_inputs.dart';
import 'package:stufe/features/today/domain/services/study_week.dart';
import 'package:stufe/features/today/domain/services/today_planner.dart';
import 'package:stufe/features/today/domain/services/today_surface.dart';
import 'package:stufe/features/today/presentation/cubit/today_cubit.dart';
import 'package:stufe/features/today/presentation/pages/today_page.dart';

import '../../helpers/widget_harness.dart';

/// The Today states and the pump shared by the Today page tests.

final class _MockToday extends MockCubit<TodayState> implements TodayCubit {}

/// Tuesday 6 October 2026, 19:00 local.
final _now = DateTime(2026, 10, 6, 19).toUtc();
final _today = DateTime(2026, 10, 6);

TodayInputs _inputs({
  int due = 12,
  int newCount = 5,
  bool hasHistory = true,
  int introducedTotal = 100,
  int introducedToday = 0,
  TodayTotals today = const TodayTotals(),
  int lastAgo = 1,
  double? meanRecall,
  List<String> leeches = const [],
  int tomorrowDue = 18,
}) => TodayInputs(
  nowUtc: _now,
  newItemsPerDay: 10,
  maxReviewsPerSession: 150,
  dueCount: due,
  newToday: NewItemsInfo(
    count: newCount,
    topicId: 'gender_die',
    topicTitle: 'Which nouns are die',
    nounOne: 'noun',
    nounOther: 'nouns',
  ),
  anyNewLeft: true,
  introducedTotal: introducedTotal,
  introducedToday: introducedToday,
  hasHistory: hasHistory,
  today: today,
  studiedDays: {
    for (var k = 0; k < 20; k++) DateTime(2026, 10, 6 - lastAgo - k): 50,
  },
  pace: const [
    PaceSample(seconds: 600, answers: 50, intros: 0),
    PaceSample(seconds: 600, answers: 50, intros: 0),
    PaceSample(seconds: 600, answers: 50, intros: 0),
  ],
  firstAttempts30: 100,
  wrongFirstAttempts30: 15,
  dueSoon7: 140,
  tomorrowDue: tomorrowDue,
  leechItemIds: leeches,
  meanRecall: meanRecall,
  reviewCards: 400,
  stepTopicId: 'gender_die',
  stepTopicTitle: 'Which nouns are die',
  stepMastery: 0.38,
);

TodayReady _ready(TodayInputs i, {bool firstRun = false}) => TodayReady(
  plan: planToday(i),
  today: _today,
  streak: firstRun
      ? StreakInfo.none
      : StreakInfo(
          current: 12,
          longest: 20,
          todayDone: false,
          forgiven: {DateTime(2026, 10, 4)},
        ),
  xp: firstRun ? 0 : 1240,
  surface: firstRun
      ? const SurfaceText(slot: GreetingSlot.evening)
      : const SurfaceText(
          slot: GreetingSlot.evening,
          germanDate: 'Dienstag, 6. Oktober',
          germanGreeting: 'Guten Abend!',
        ),
  week: firstRun
      ? null
      : studyWeek(
          today: _today,
          studiedDays: [DateTime(2026, 10, 5)],
          target: 5,
        ),
  course: CourseStep(
    unit: 'Unit 1',
    step: firstRun ? 1 : 7,
    total: 19,
    topicId: firstRun ? 'alphabet' : 'gender_die',
    topicTitle: firstRun ? 'The German alphabet' : 'Which nouns are die',
    mastery: firstRun ? 0 : 0.38,
    steps: [for (var k = 0; k < 19; k++) firstRun ? 0.0 : (k < 6 ? 0.9 : 0)],
    allStarted: false,
    guideOpened: !firstRun,
  ),
  weakSpots: i.leechItemIds.isEmpty
      ? const []
      : const [
          WeakSpot(
            itemId: 'noun-wein',
            display: 'der Wein',
            lapses: 6,
            gender: Gender.masculine,
            lemma: 'Wein',
          ),
          WeakSpot(itemId: 'word-ja', display: 'ja', lapses: 5),
        ],
  reminderOffer: false,
);

/// The states of TODAY_DECISION.md → States, with a phrase each must show.
final todayStates = <(String, TodayState, String)>[
  (
    'first run',
    _ready(
      _inputs(due: 0, newCount: 10, hasHistory: false, introducedTotal: 0),
      firstRun: true,
    ),
    S.firstRunHero,
  ),
  ('plan', _ready(_inputs(leeches: ['noun-wein'])), S.planBoth(12, 5)),
  (
    'cap reached',
    _ready(_inputs(newCount: 0, introducedToday: 10)),
    S.capReached(10),
  ),
  ('new only', _ready(_inputs(due: 0)), S.planNew(5)),
  (
    'continue',
    _ready(
      _inputs(
        due: 8,
        newCount: 0,
        today: const TodayTotals(answers: 14, firstAttempts: 12),
      ),
    ),
    S.continuing(12, 8),
  ),
  (
    'catch-up after a break',
    _ready(_inputs(due: 274, lastAgo: 11, meanRecall: 0.82)),
    S.recallHigh(8),
  ),
  ('overloaded', _ready(_inputs(due: 312)), S.overloadedHero(43, 312)),
  (
    'finished',
    _ready(
      _inputs(
        due: 0,
        newCount: 0,
        introducedToday: 5,
        today: const TodayTotals(
          answers: 34,
          firstAttempts: 31,
          firstTryCorrect: 27,
          minutes: 9,
        ),
        leeches: ['noun-wein'],
      ),
    ),
    S.finishedHero,
  ),
  (
    'nothing due',
    _ready(_inputs(due: 0, newCount: 0, tomorrowDue: 0)),
    S.nothingScheduled,
  ),
  ('failed', const TodayFailed('disk on fire'), S.loadFailed),
];

/// Pumps [TodayPage] showing [state].
Future<void> pumpToday(
  WidgetTester tester,
  TodayState state, {
  required Curriculum curriculum,
  Size size = const Size(360, 800),
  double scale = 1,
  bool dark = false,
}) async {
  final cubit = _MockToday();
  when(() => cubit.state).thenReturn(state);
  await pumpWithProviders(
    tester,
    BlocProvider<TodayCubit>.value(value: cubit, child: const TodayPage()),
    curriculum: curriculum,
    size: size,
    textScale: scale,
    dark: dark,
  );
  await tester.pump(const Duration(milliseconds: 300));
}
