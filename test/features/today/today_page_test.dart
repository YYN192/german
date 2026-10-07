import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/today/domain/entities/today_inputs.dart';
import 'package:stufe/features/today/domain/services/study_week.dart';
import 'package:stufe/features/today/domain/services/today_planner.dart';
import 'package:stufe/features/today/domain/services/today_surface.dart';
import 'package:stufe/features/today/presentation/cubit/today_cubit.dart';
import 'package:stufe/features/today/presentation/pages/today_page.dart';

import '../../helpers/content_fixture.dart';
import '../../helpers/widget_harness.dart';

final class _MockToday extends MockCubit<TodayState> implements TodayCubit {}

Future<void> _font(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    final bytes = File('assets/fonts/$f.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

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
  page: firstRun ? 1 : 41,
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
final _states = <(String, TodayState, String)>[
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

void main() {
  late Curriculum curriculum;

  setUpAll(() async {
    curriculum = await loadRealCurriculum();
    await _font('NotoSans', [
      'NotoSans-Regular',
      'NotoSans-SemiBold',
      'NotoSans-Bold',
    ]);
    await _font('Fraunces', ['Fraunces-Regular', 'Fraunces-SemiBold']);
  });

  Future<void> pumpState(
    WidgetTester tester,
    TodayState state, {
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

  for (final (name, state, phrase) in _states) {
    for (final size in const [Size(360, 800), Size(1200, 800)]) {
      for (final scale in const [1.0, 2.0]) {
        for (final dark in const [false, true]) {
          final label =
              '${size.width.toInt()} dp, ${scale}x, '
              '${dark ? 'dark' : 'light'}';
          testWidgets('Given "$name" at $label, then it renders its copy '
              'without overflow', (tester) async {
            await pumpState(
              tester,
              state,
              size: size,
              scale: scale,
              dark: dark,
            );
            expect(tester.takeException(), isNull);
            expect(find.textContaining(phrase), findsWidgets);
          });
        }
      }
    }
  }

  testWidgets('Given the normal plan at 2.0x on 360 x 800, then the primary '
      'button is fully on screen without scrolling', (tester) async {
    await pumpState(tester, _states[1].$2, scale: 2);
    final rect = tester.getRect(find.byKey(TodayPage.primaryKey));
    expect(rect.bottom, lessThanOrEqualTo(800));
    // The greeting is dropped at large text.
    expect(find.text('Guten Abend!'), findsNothing);
  });

  testWidgets('Given the first run, then no zero counts, no week and no '
      'disabled control', (tester) async {
    await pumpState(tester, _states[0].$2);
    expect(find.textContaining('0 reviews'), findsNothing);
    expect(find.text(S.weekTitle), findsNothing);
    final buttons = tester.widgetList<ButtonStyleButton>(
      find.byWidgetPredicate((w) => w is ButtonStyleButton),
    );
    expect(buttons.every((b) => b.onPressed != null), isTrue);
    expect(find.text(S.btnBegin), findsOneWidget);
  });

  testWidgets('Given the finished state, then no disabled button, no "0 '
      'min", the tomorrow line and the extras', (tester) async {
    await pumpState(tester, _states[7].$2);
    expect(find.textContaining('0 min'), findsNothing);
    expect(find.byKey(TodayPage.primaryKey), findsNothing);
    expect(find.textContaining('Tomorrow: about 18 reviews'), findsOneWidget);
    expect(find.text(S.ifYouWantMore), findsOneWidget);
    expect(find.text(S.practiseSlipping(1)), findsOneWidget);
  });

  testWidgets('Given the week and the course, then TalkBack hears one '
      'sentence for each, never dots', (tester) async {
    final handle = tester.ensureSemantics();
    // Wide, so the record column is on screen (lists build lazily).
    await pumpState(tester, _states[1].$2, size: const Size(1200, 800));
    expect(
      find.bySemanticsLabel('This week: studied on Monday. 1 of 5 days.'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Unit 1, step 7 of 19, Which nouns are die, 38 percent secure',
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('12 reviews, not done'), findsOneWidget);
    handle.dispose();
  });

  for (final dark in [false, true]) {
    testWidgets('Given Today (${dark ? 'dark' : 'light'}), then tap targets, '
        'labels and text contrast meet the Android guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      for (final i in [0, 1, 5, 7]) {
        await pumpState(tester, _states[i].$2, dark: dark);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      handle.dispose();
    });
  }

  testWidgets('Given the first run, then TalkBack reads the page in order: '
      'settings, header, hero, Begin, explainer, course', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpState(tester, _states[0].$2);
    final labels = [
      for (final n in tester.semantics.simulatedAccessibilityTraversal())
        if (n.label.isNotEmpty || n.tooltip.isNotEmpty)
          '${n.label}${n.tooltip}',
    ];
    int at(String part) => labels.indexWhere((l) => l.contains(part));
    // The app bar (Today, settings) comes first, as on every tab.
    expect(at(S.settings), lessThan(at('Page 1')));
    expect(at('Page 1'), lessThan(at(S.firstRunHero)));
    expect(at(S.firstRunHero), lessThan(at(S.btnBegin)));
    expect(at(S.btnBegin), lessThan(at('Each day, Stufe')));
    expect(at('Each day, Stufe'), lessThan(at('Unit 1, step 1')));
    handle.dispose();
  });

  testWidgets('Given German on the header, then it is marked German for '
      'TalkBack and can be heard', (tester) async {
    await pumpState(tester, _states[1].$2);
    final date = tester.widget<Text>(find.text('Dienstag, 6. Oktober'));
    expect(date.locale, const Locale('de'));
    expect(find.byTooltip(S.hearInGerman), findsOneWidget);
  });
}
