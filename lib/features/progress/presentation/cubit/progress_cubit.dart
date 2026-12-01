import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:stufe/core/events/progress_changes.dart';
import 'package:stufe/core/result/result.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/progress/domain/services/streak.dart';
import 'package:stufe/features/progress/domain/services/study_stats.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';
import 'package:stufe/features/srs/domain/services/facet_unlocker.dart';

sealed class ProgressState extends Equatable {
  const ProgressState();

  @override
  List<Object?> get props => [];
}

final class ProgressLoading extends ProgressState {
  const ProgressLoading();
}

final class ProgressFailed extends ProgressState {
  const ProgressFailed(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

typedef DayCount = ({DateTime day, int count});

/// A row of the slowest-items or leech list.
final class ItemStat extends Equatable {
  const ItemStat({
    required this.itemId,
    required this.display,
    required this.detail,
  });

  final String itemId;
  final String display;

  /// "4.2 s over 6 answers", "form: du · 5 lapses".
  final String detail;

  @override
  List<Object?> get props => [itemId, display, detail];
}

final class ProgressReady extends ProgressState {
  const ProgressReady({
    required this.reviewsPerDay,
    required this.retention,
    required this.desiredRetention,
    required this.forecast,
    required this.mastery,
    required this.slowest,
    required this.leeches,
    required this.cards,
    required this.matureCards,
    required this.speaking,
    this.streak = StreakInfo.none,
    this.xp = 0,
  });

  /// Last 30 days, oldest first.
  final List<DayCount> reviewsPerDay;

  /// Review-state first attempts in the last 90 days.
  final ({int total, int correct, double rate}) retention;
  final double desiredRetention;

  /// Next 14 days; day 0 includes everything overdue.
  final List<DayCount> forecast;

  /// `(topicId, title, share)`, in course order.
  final List<({String topicId, String title, double share})> mastery;
  final List<ItemStat> slowest;
  final List<ItemStat> leeches;
  final int cards;
  final int matureCards;
  final ({int attempts, int matched}) speaking;
  final StreakInfo streak;

  /// XP earned in total.
  final int xp;

  int get reviewsLast30 => reviewsPerDay.fold(0, (a, d) => a + d.count);

  @override
  List<Object?> get props => [
    reviewsPerDay,
    retention,
    desiredRetention,
    forecast,
    mastery,
    slowest,
    leeches,
    cards,
    matureCards,
    speaking,
    streak,
    xp,
  ];
}

/// The Progress tab (§3.5).
class ProgressCubit extends Cubit<ProgressState>
    with ReloadsOnProgressChange<ProgressState> {
  ProgressCubit({
    required this._repo,
    required this._curriculum,
    required this._unlocker,
    required this._clock,
    required this._desiredRetention,
    Stream<void>? changes,
  }) : super(const ProgressLoading()) {
    reloadOn(changes);
  }

  final StudyRepository _repo;
  final CurriculumStore _curriculum;
  final FacetUnlocker _unlocker;
  final Clock _clock;
  final double Function() _desiredRetention;

  @override
  Future<void> reload() => load();

  Future<void> load() async {
    final now = _clock.nowUtc();
    final c = _curriculum.current;
    final last30 = now.subtract(const Duration(days: 30));
    final last90 = now.subtract(const Duration(days: 90));
    // Independent reads, in parallel; statistics read only what they count.
    final (timesR, retentionR, paceR, cardsR, speechR, studiedR, xpR) = await (
      _repo.attemptsPerLocalDaySince(last30),
      _repo.retentionSince(last90),
      _repo.itemPaceSince(last90),
      _repo.allCards(),
      _repo.speechStats(),
      _repo.studiedDays(now),
      _repo.xpTotals(now),
    ).wait;
    for (final Result<Object?> r in [
      timesR,
      retentionR,
      paceR,
      cardsR,
      speechR,
      studiedR,
      xpR,
    ]) {
      if (r case Err(:final failure)) {
        emit(ProgressFailed(failure.message));
        return;
      }
    }
    final cards = cardsR.requireValue;
    final byItem = <String, List<StudyCard>>{};
    for (final card in cards) {
      (byItem[card.itemId] ??= []).add(card);
    }
    String display(String itemId) => c.item(itemId)?.display ?? itemId;

    if (isClosed) {
      return;
    }
    emit(
      ProgressReady(
        reviewsPerDay: dailyCounts(timesR.requireValue, nowUtc: now, days: 30),
        retention: trueRetention(retentionR.requireValue),
        desiredRetention: _desiredRetention(),
        forecast: dueForecast(cards, nowUtc: now, days: 14),
        mastery: [
          for (final t in c.topics)
            (
              topicId: t.id,
              title: t.title,
              share: topicMastery(
                c,
                t.id,
                byItem,
                (id) => _unlocker.allFacets(c.item(id)!).length,
              ),
            ),
        ],
        slowest: [
          for (final s in slowestItems(paceR.requireValue))
            if (c.contains(s.itemId))
              ItemStat(
                itemId: s.itemId,
                display: display(s.itemId),
                detail:
                    '${(s.medianMs / 1000).toStringAsFixed(1)} s '
                    'over ${s.attempts} answers',
              ),
        ],
        leeches: [
          for (final card in [
            ...cards.where((x) => x.isLeech && c.contains(x.itemId)),
          ]..sort((a, b) => b.lapses.compareTo(a.lapses)))
            ItemStat(
              itemId: card.itemId,
              display: display(card.itemId),
              detail:
                  '${card.facet.label} · ${card.lapses} lapses'
                  '${card.suspended ? ' · paused' : ''}',
            ),
        ],
        cards: cards.length,
        matureCards: cards.where((x) => x.isMastered).length,
        speaking: speechR.requireValue,
        streak: streak(
          today: localDay(now),
          studiedDays: studiedR.requireValue.keys,
        ),
        xp: xpR.requireValue.total,
      ),
    );
  }
}
