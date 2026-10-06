import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:stufe/core/events/progress_changes.dart';
import 'package:stufe/core/result/result.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/practice/domain/services/session_builder.dart';
import 'package:stufe/features/practice/domain/usecases/session_usecases.dart';
import 'package:stufe/features/progress/domain/services/study_stats.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';

final class WeakSpot extends Equatable {
  const WeakSpot({
    required this.itemId,
    required this.display,
    required this.lapses,
  });

  final String itemId;
  final String display;
  final int lapses;

  @override
  List<Object?> get props => [itemId, display, lapses];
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
    required this.dueCount,
    required this.newAvailable,
    required this.estimatedMinutes,
    required this.quickLimit,
    required this.weakSpots,
    required this.calendar,
    required this.newCapReached,
  });

  final int dueCount;
  final int newAvailable;
  final int estimatedMinutes;

  /// Review cap for Quick 5 (about five minutes at the median pace).
  final int quickLimit;
  final List<WeakSpot> weakSpots;

  /// The last 14 local days, oldest first: attempts per day.
  final List<({DateTime day, int count})> calendar;
  final bool newCapReached;

  bool get nothingToDo => dueCount == 0 && newAvailable == 0;

  @override
  List<Object?> get props => [
    dueCount,
    newAvailable,
    estimatedMinutes,
    quickLimit,
    weakSpots,
    calendar,
    newCapReached,
  ];
}

class TodayCubit extends Cubit<TodayState>
    with ReloadsOnProgressChange<TodayState> {
  TodayCubit({
    required this._repo,
    required this._curriculum,
    required this._settings,
    required this._clock,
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

  Future<void> load() async {
    final c = _curriculum.current;
    final now = _clock.nowUtc();
    final settings = _settings();
    // Independent reads, in parallel. The calendar shows 14 days.
    final (dueR, introR, todayR, paceR, timesR, cardsR) = await (
      _repo.dueCards(now),
      _repo.introducedItemIds(),
      _repo.introducedSince(startOfLocalDayUtc(now)),
      _repo.medianResponseMsSince(now.subtract(const Duration(days: 30))),
      _repo.attemptsPerLocalDaySince(now.subtract(const Duration(days: 14))),
      _repo.allCards(),
    ).wait;
    if (isClosed) {
      return;
    }
    for (final r in [dueR, introR, todayR, paceR, timesR, cardsR]) {
      if (r case Err(:final failure)) {
        emit(TodayFailed(failure.message));
        return;
      }
    }
    final due = dueR.requireValue.where((d) => c.contains(d.itemId)).length;
    final cap = settings.newItemsPerDay - todayR.requireValue;
    final newItems = selectNewItems(
      c,
      introduced: introR.requireValue,
      count: cap > 0 ? cap : 0,
    ).length;
    final anyNew = selectNewItems(
      c,
      introduced: introR.requireValue,
      count: 1,
    ).isNotEmpty;
    final median = paceR.requireValue ?? defaultSecondsPerItem * 1000;
    final reviews = due > settings.maxReviewsPerSession
        ? settings.maxReviewsPerSession
        : due;
    // New items take two screens (intro + first retrieval).
    final seconds = (reviews + newItems * 2) * median / 1000;
    final minutes = seconds == 0 ? 0 : (seconds / 60).ceil();
    final leeches =
        cardsR.requireValue
            .where((card) => card.isLeech && !card.suspended)
            .toList()
          ..sort((a, b) => b.lapses.compareTo(a.lapses));
    final seen = <String>{};
    final weak = <WeakSpot>[];
    for (final l in leeches) {
      final item = c.item(l.itemId);
      if (item == null || !seen.add(item.id)) {
        continue;
      }
      weak.add(
        WeakSpot(itemId: item.id, display: item.display, lapses: l.lapses),
      );
      if (weak.length == 5) {
        break;
      }
    }
    final quick = (300000 / median).floor();
    emit(
      TodayReady(
        dueCount: due,
        newAvailable: newItems,
        estimatedMinutes: minutes,
        quickLimit: quick < 5 ? 5 : quick,
        weakSpots: weak,
        calendar: dailyCounts(timesR.requireValue, nowUtc: now, days: 14),
        newCapReached: cap <= 0 && anyNew,
      ),
    );
  }
}
