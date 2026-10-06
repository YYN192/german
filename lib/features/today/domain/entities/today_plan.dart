import 'package:equatable/equatable.dart';

import 'package:stufe/features/today/domain/entities/today_inputs.dart';

/// Something Today can start. The presentation layer maps each one to a
/// route; the domain never knows about routes.
sealed class TodayAction extends Equatable {
  const TodayAction();

  @override
  List<Object?> get props => [];
}

/// A general session: due reviews (capped) plus today's new items.
final class StartGeneral extends TodayAction {
  const StartGeneral();
}

/// About five minutes of due reviews.
final class StartQuick extends TodayAction {
  const StartQuick(this.limit);
  final int limit;

  @override
  List<Object?> get props => [limit];
}

/// Reviews only, highest retrievability first, at most [limit].
final class StartCatchUp extends TodayAction {
  const StartCatchUp(this.limit);
  final int limit;

  @override
  List<Object?> get props => [limit];
}

/// Practise the given (leech) items.
final class PractiseWeak extends TodayAction {
  const PractiseWeak(this.itemIds);
  final List<String> itemIds;

  @override
  List<Object?> get props => [itemIds];
}

/// Open a topic's guide.
final class ReadGuide extends TodayAction {
  const ReadGuide(this.topicId, this.title);
  final String topicId;
  final String title;

  @override
  List<Object?> get props => [topicId, title];
}

/// A blocked practice session of one topic.
final class PractiseTopic extends TodayAction {
  const PractiseTopic(this.topicId, this.title);
  final String topicId;
  final String title;

  @override
  List<Object?> get props => [topicId, title];
}

/// One ruled line of today's plan.
final class PlanLine extends Equatable {
  const PlanLine.reviews(this.count, {this.done = false})
    : kind = PlanLineKind.reviews,
      topicTitle = null,
      of = null;

  const PlanLine.newItems(this.count, this.topicTitle, {this.done = false})
    : kind = PlanLineKind.newItems,
      of = null;

  const PlanLine.catchUp(this.count, int this.of)
    : kind = PlanLineKind.catchUp,
      topicTitle = null,
      done = false;

  final PlanLineKind kind;
  final int count;
  final String? topicTitle;

  /// For catch-up: the size of the backlog.
  final int? of;
  final bool done;

  @override
  List<Object?> get props => [kind, count, topicTitle, of, done];
}

enum PlanLineKind { reviews, newItems, catchUp }

/// How the catch-up pace line reads.
sealed class CatchUpPace extends Equatable {
  const CatchUpPace();

  @override
  List<Object?> get props => [];
}

/// "At this pace you're caught up in about {days} days."
final class CaughtUpIn extends CatchUpPace {
  const CaughtUpIn(this.days);
  final int days;

  @override
  List<Object?> get props => [days];
}

/// "This will take a while at your usual pace."
final class CatchUpSlow extends CatchUpPace {
  const CatchUpSlow();
}

/// No pace line (one day, or too uncertain to print).
final class NoPaceLine extends CatchUpPace {
  const NoPaceLine();
}

/// When the next reviews come (Finished and Nothing due).
sealed class NextReviews extends Equatable {
  const NextReviews();

  @override
  List<Object?> get props => [];
}

final class ReviewsTomorrow extends NextReviews {
  const ReviewsTomorrow(this.count, this.minutes);
  final int count;
  final int minutes;

  @override
  List<Object?> get props => [count, minutes];
}

/// Tomorrow is a catch-up: the next [take] of [waiting].
final class CatchUpTomorrow extends NextReviews {
  const CatchUpTomorrow(this.take, this.waiting);
  final int take;
  final int waiting;

  @override
  List<Object?> get props => [take, waiting];
}

final class ReviewsOn extends NextReviews {
  const ReviewsOn(this.localDay);
  final DateTime localDay;

  @override
  List<Object?> get props => [localDay];
}

final class NothingScheduled extends NextReviews {
  const NothingScheduled();
}

/// The top of the page: one variant per situation, so the view never
/// infers its state from numbers (TODAY_DECISION.md → States).
sealed class TodayHero extends Equatable {
  const TodayHero();

  @override
  List<Object?> get props => [];
}

final class FirstRunHero extends TodayHero {
  const FirstRunHero({required this.newItems, required this.minutes});
  final NewItemsInfo newItems;
  final int minutes;

  @override
  List<Object?> get props => [newItems, minutes];
}

/// What [PlanHero] says under the hero sentence.
enum PlanNote {
  none,

  /// Reviews only: today's new items are used up.
  capReached,

  /// Reviews only: every item is introduced.
  courseIntroduced,

  /// New only: nothing to review yet.
  newOnly,
}

final class PlanHero extends TodayHero {
  const PlanHero({
    required this.reviews,
    required this.newItems,
    required this.minutes,
    required this.note,
    this.cap = 0,
  });

  final int reviews;
  final NewItemsInfo newItems;
  final int minutes;
  final PlanNote note;

  /// New items per day ("You've had today's {cap} new.").
  final int cap;

  @override
  List<Object?> get props => [reviews, newItems, minutes, note, cap];
}

/// Something done today and more still planned.
final class ContinueHero extends TodayHero {
  const ContinueHero({
    required this.done,
    required this.left,
    required this.minutes,
  });

  final int done;
  final int left;
  final int minutes;

  @override
  List<Object?> get props => [done, left, minutes];
}

/// Catch-up after a break ([welcome]) or when overloaded.
final class CatchUpHero extends TodayHero {
  const CatchUpHero({
    required this.welcome,
    required this.take,
    required this.due,
    required this.minutes,
    required this.pace,
    this.recallTenths,
  });

  final bool welcome;
  final int take;
  final int due;
  final int minutes;
  final CatchUpPace pace;

  /// About this many in 10 words still recalled (welcome only), or null.
  final int? recallTenths;

  @override
  List<Object?> get props => [welcome, take, due, minutes, pace, recallTenths];
}

final class FinishedHero extends TodayHero {
  const FinishedHero({
    required this.answers,
    required this.firstTryCorrect,
    required this.minutes,
    required this.next,
  });

  final int answers;
  final int firstTryCorrect;
  final int minutes;
  final NextReviews next;

  @override
  List<Object?> get props => [answers, firstTryCorrect, minutes, next];
}

final class NothingDueHero extends TodayHero {
  const NothingDueHero({required this.next});
  final NextReviews next;

  @override
  List<Object?> get props => [next];
}

/// The planner's answer: what Today says and what it offers.
final class TodayPlan extends Equatable {
  const TodayPlan({
    required this.hero,
    required this.lines,
    this.primary,
    this.secondary,
    this.extras = const [],
    this.welcomeBack = false,
    this.late = false,
    required this.reason,
  });

  final TodayHero hero;
  final List<PlanLine> lines;
  final TodayAction? primary;
  final TodayAction? secondary;
  final List<TodayAction> extras;

  /// Replace the greeting with "Welcome back." (a small gap, no catch-up).
  final bool welcomeBack;

  /// Local 22:00–04:59.
  final bool late;

  /// Why this plan was chosen; for tests and debugging only.
  final String reason;

  @override
  List<Object?> get props => [
    hero,
    lines,
    primary,
    secondary,
    extras,
    welcomeBack,
    late,
    reason,
  ];
}
