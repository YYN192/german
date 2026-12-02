import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/core/events/progress_changes.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/progress/domain/services/study_stats.dart';
import 'package:stufe/features/progress/presentation/cubit/progress_cubit.dart';
import 'package:stufe/features/progress/presentation/pages/progress_page.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';

import '../../helpers/fakes.dart';
import '../../helpers/widget_harness.dart';

final _now = DateTime.utc(2026, 10, 1, 8);

AttemptLog log(
  String item,
  int msAgoMinutes, {
  Rating? rating = Rating.good,
  CardState? before = CardState.review,
  int ms = 3000,
  bool first = true,
}) => AttemptLog(
  itemId: item,
  exerciseType: 'E02',
  verdict: rating == Rating.again ? Verdict.wrong : Verdict.correct,
  rating: rating,
  responseMs: ms,
  reviewedAt: _now.subtract(Duration(minutes: msAgoMinutes)),
  stateBefore: before,
  firstAttempt: first,
);

StudyCard card(String item, {DateTime? due, int lapses = 0, double? s}) =>
    StudyCard(
      itemId: item,
      facet: const MeaningFacet(),
      state: s == null ? CardState.learning : CardState.review,
      due: due ?? _now,
      createdAt: _now,
      lapses: lapses,
      stability: s,
    );

void main() {
  group('study stats', () {
    /// Stores [logs] through the real repository (the filters are SQL).
    Future<StudyRepository> stored(List<AttemptLog> logs) async {
      await setUpApp(now: _now);
      final repo = sl<StudyRepository>();
      for (final l in logs) {
        await repo.logAttempt(l);
      }
      return repo;
    }

    test('Given first attempts, then the median ignores retries and '
        'answers over two minutes', () async {
      final repo = await stored([
        log('a', 1, ms: 1000),
        log('a', 1, ms: 3000),
        log('a', 1, ms: 2000),
        log('a', 1, ms: 9000, first: false),
        log('a', 1, ms: 500000),
      ]);
      final since = _now.subtract(const Duration(days: 1));
      expect((await repo.medianResponseMsSince(since)).requireValue, 2000);
      // An even count: the mean of the middle two, rounded.
      // (2000 + 2001) / 2 = 2000.5 → 2001.
      await repo.logAttempt(log('a', 1, ms: 2001));
      expect((await repo.medianResponseMsSince(since)).requireValue, 2001);
    });

    test('Given no attempts, then there is no median (Today falls back to '
        '$defaultSecondsPerItem s per item)', () async {
      final repo = await stored([]);
      expect(
        (await repo.medianResponseMsSince(DateTime.utc(2000))).requireValue,
        isNull,
      );
    });

    test('Given several items, then each gets its own median over plausible '
        'first attempts only', () async {
      final repo = await stored([
        log('a', 1, ms: 2000),
        log('a', 1, ms: 4000),
        log('a', 1, ms: 9000, first: false),
        log('b', 1, ms: 9000),
        log('b', 1, ms: 7000),
        log('b', 1, ms: 1000),
        log('c', 1, ms: 500000),
      ]);
      final pace = (await repo.itemPaceSince(
        _now.subtract(const Duration(days: 1)),
      )).requireValue;
      expect(
        {for (final p in pace) p.itemId: (p.medianMs, p.attempts)},
        {'a': (3000, 2), 'b': (7000, 3)},
      );
    });

    test('Given attempts around local midnight, then SQL groups them into '
        'the same local days as Dart does', () async {
      // Every 37 minutes for two days: crosses both midnights at uneven
      // offsets, so a day boundary off by any whole or half hour shows.
      final times = [
        for (var m = 0; m < 60 * 48; m += 37)
          _now.subtract(Duration(minutes: m)),
      ];
      final repo = await stored([
        for (final t in times) log('a', _now.difference(t).inMinutes),
      ]);
      final perDay = (await repo.attemptsPerLocalDaySince(
        _now.subtract(const Duration(days: 3)),
      )).requireValue;
      final expected = <DateTime, int>{};
      for (final t in times) {
        final d = localDay(t);
        expected[d] = (expected[d] ?? 0) + 1;
      }
      expect(perDay, expected);
    });

    test('Given review answers, then true retention counts only first '
        'attempts on cards that were in Review', () async {
      final repo = await stored([
        log('a', 1),
        log('b', 1, rating: Rating.hard),
        log('c', 1, rating: Rating.again),
        log('d', 1, before: CardState.learning),
        log('e', 1, first: false),
        log('f', 1, rating: null),
        // Outside the window: not counted.
        log('g', 60 * 24 * 100),
      ]);
      final r = trueRetention(
        (await repo.retentionSince(_now.subtract(const Duration(days: 90))))
            .requireValue,
      );
      expect(r.total, 3);
      expect(r.correct, 2);
      expect(r.rate, closeTo(2 / 3, 1e-9));
    });

    test('Given overdue and future cards, then the forecast puts overdue '
        'on day 0 and skips suspended cards', () {
      final f = dueForecast(
        [
          card('a', due: _now.subtract(const Duration(days: 3))),
          card('b', due: _now.add(const Duration(days: 2))),
          card('c', due: _now.add(const Duration(days: 40))),
          card('d', due: _now).copyWith(suspended: true),
        ],
        nowUtc: _now,
        days: 14,
      );
      expect(f, hasLength(14));
      expect(f[0].count, 1);
      expect(f[2].count, 1);
      expect(f.fold(0, (a, d) => a + d.count), 2);
    });

    test('Given logs over several days, then daily counts has one entry '
        'per day, oldest first', () {
      final today = localDay(_now);
      final d = dailyCounts(
        {today: 2, DateTime(today.year, today.month, today.day - 2): 1},
        nowUtc: _now,
        days: 30,
      );
      expect(d, hasLength(30));
      expect(d.last.count, 2);
      expect(d[d.length - 3].count, 1);
    });

    test('Given two items, then the slowest comes first and single answers '
        'are left out', () {
      final s = slowestItems([
        (itemId: 'a', medianMs: 3000, attempts: 2),
        (itemId: 'b', medianMs: 8000, attempts: 2),
        (itemId: 'c', medianMs: 20000, attempts: 1),
      ]);
      expect(s.map((x) => x.itemId), ['b', 'a']);
      expect(s.first.medianMs, 8000);
    });
  });

  group('ProgressCubit', () {
    setUp(() async => setUpApp(now: _now));

    Future<void> seed() async {
      final repo = sl<StudyRepository>();
      await repo.saveCards([
        card('noun-kind', s: 30),
        card('noun-tag', lapses: 5, s: 2),
        card('verb-lesen', due: _now.add(const Duration(days: 1))),
      ]);
      for (final l in [
        log('noun-kind', 5, ms: 2000),
        log('noun-kind', 60 * 24, ms: 2400),
        log('noun-tag', 10, rating: Rating.again, ms: 9000),
        log('noun-tag', 60 * 24 * 3, ms: 11000),
      ]) {
        await repo.logAttempt(l);
      }
    }

    test('Given some history, then the numbers match it', () async {
      await seed();
      final cubit = sl<ProgressCubit>();
      await cubit.load();
      final s = cubit.state as ProgressReady;
      expect(s.reviewsLast30, 4);
      expect(s.reviewsPerDay.last.count, 2);
      expect(s.retention.total, 4);
      expect(s.retention.correct, 3);
      expect(s.forecast[0].count, 2);
      expect(s.forecast[1].count, 1);
      expect(s.slowest.first.itemId, 'noun-tag');
      expect(s.leeches.single.display, 'der Tag');
      expect(s.matureCards, 1);
      expect(s.mastery.map((m) => m.topicId), contains('alphabet_words'));
      await cubit.close();
    });

    test('Given a progress change, then the cubit reloads', () async {
      final cubit = sl<ProgressCubit>();
      await cubit.load();
      expect((cubit.state as ProgressReady).cards, 0);
      await seed();
      sl<ProgressChanges>().notify();
      await cubit.stream.firstWhere((s) => s is ProgressReady && s.cards == 3);
      await cubit.close();
    });
  });

  for (final (name, size, scale, dark) in [
    ('a 360 dp phone at 1.6× text', const Size(360, 640), 1.6, false),
    ('dark mode', const Size(390, 844), 1.0, true),
  ]) {
    testWidgets('Given history, when Progress is shown on $name, then it '
        'renders without overflow', (tester) async {
      await tester.runAsync(() async {
        await setUpApp(now: _now);
        final repo = sl<StudyRepository>();
        await repo.saveCards([card('noun-tag', lapses: 5, s: 2)]);
        await repo.logAttempt(log('noun-tag', 10, ms: 9000));
        await repo.logAttempt(log('noun-tag', 20, ms: 8000));
      });
      final cubit = sl<ProgressCubit>();
      await tester.runAsync(cubit.load);
      await pumpWithProviders(
        tester,
        BlocProvider.value(value: cubit, child: const ProgressPage()),
        curriculum: sl<CurriculumStore>().current,
        size: size,
        textScale: scale,
        dark: dark,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('progress-streak')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('True retention'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.scrollUntilVisible(
        find.text('Leeches'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('der Tag'), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.runAsync(cubit.close);
    });
  }
}
