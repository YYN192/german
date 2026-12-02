import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:stufe/core/events/progress_changes.dart';
import 'package:stufe/core/result/result.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/content/domain/entities/course.dart';
import 'package:stufe/features/practice/domain/services/session_builder.dart';
import 'package:stufe/features/progress/domain/services/study_stats.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';
import 'package:stufe/features/srs/domain/services/facet_unlocker.dart';

/// A topic with the learner's progress in it.
final class TopicInfo extends Equatable {
  const TopicInfo({
    required this.topic,
    required this.mastery,
    required this.itemCount,
    required this.introduced,
    required this.guideOpened,
  });

  final Topic topic;

  /// Share of facets in Review with stability ≥ 7 days (§3.2).
  final double mastery;
  final int itemCount;
  final int introduced;
  final bool guideOpened;

  @override
  List<Object?> get props => [
    topic,
    mastery,
    itemCount,
    introduced,
    guideOpened,
  ];
}

sealed class CourseState extends Equatable {
  const CourseState();

  @override
  List<Object?> get props => [];
}

final class CourseLoading extends CourseState {
  const CourseLoading();
}

final class CourseFailed extends CourseState {
  const CourseFailed(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

final class CourseReady extends CourseState {
  const CourseReady({
    required this.course,
    required this.topics,
    required this.cards,
    this.nextTopicId,
  });

  final Course course;

  /// The topic the next new item comes from, as on Today's course step;
  /// null when everything is started (or the next item is the learner's
  /// own card).
  final String? nextTopicId;
  final Map<String, TopicInfo> topics;

  /// Cards per item (for the topic item list).
  final Map<String, List<StudyCard>> cards;

  @override
  List<Object?> get props => [course, topics, cards.length, nextTopicId];
}

class CourseCubit extends Cubit<CourseState>
    with ReloadsOnProgressChange<CourseState> {
  CourseCubit({
    required this._repo,
    required this._curriculum,
    required this._unlocker,
    required this._clock,
    Stream<void>? changes,
  }) : super(const CourseLoading()) {
    reloadOn(changes);
  }

  @override
  Future<void> reload() => load();

  final StudyRepository _repo;
  final CurriculumStore _curriculum;
  final FacetUnlocker _unlocker;
  final Clock _clock;

  Future<void> load() async {
    final c = _curriculum.current;
    final cardsR = await _repo.allCards();
    final introR = await _repo.introducedItemIds();
    final guidesR = await _repo.openedGuideTopicIds();
    // The topic page's cubit closes when the page is popped mid-load.
    if (isClosed) {
      return;
    }
    for (final r in [cardsR, introR, guidesR]) {
      if (r case Err(:final failure)) {
        emit(CourseFailed(failure.message));
        return;
      }
    }
    final byItem = <String, List<StudyCard>>{};
    for (final card in cardsR.requireValue) {
      (byItem[card.itemId] ??= []).add(card);
    }
    final introduced = introR.requireValue;
    final guides = guidesR.requireValue;
    final infos = <String, TopicInfo>{};
    for (final t in c.topics) {
      final items = c.itemsInTopic(t.id).where((i) => !i.isTransferOnly);
      infos[t.id] = TopicInfo(
        topic: t,
        mastery: topicMastery(
          c,
          t.id,
          byItem,
          (id) => _unlocker.allFacets(c.item(id)!).length,
        ),
        itemCount: items.length,
        introduced: items
            .where((i) => introduced.contains(i.id) || byItem.containsKey(i.id))
            .length,
        guideOpened: guides.contains(t.id),
      );
    }
    final next = selectNewItems(c, introduced: introduced, count: 1);
    emit(
      CourseReady(
        course: c.course,
        topics: infos,
        cards: byItem,
        nextTopicId: next.isEmpty ? null : c.primaryTopic(next.first)?.id,
      ),
    );
  }

  /// Opening a guide unlocks its gender rules (§4.2).
  Future<void> markGuideOpened(String topicId) async {
    await _repo.markGuideOpened(topicId, _clock.nowUtc());
  }
}
