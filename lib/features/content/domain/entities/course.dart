import 'package:equatable/equatable.dart';

final class Course extends Equatable {
  const Course({
    required this.contentVersion,
    required this.lessons,
    this.todaySurface,
  });

  final String contentVersion;
  final List<Lesson> lessons;

  /// The German on Today's header (`todaySurface` in course.json), or null.
  final TodaySurface? todaySurface;

  /// Topics across all lessons, in course order.
  List<Topic> get topics => [for (final l in lessons) ...l.topics];

  @override
  List<Object?> get props => [contentVersion, lessons, todaySurface];
}

final class Lesson extends Equatable {
  const Lesson({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.topics,
  });

  final String id;
  final String title;
  final String subtitle;
  final List<Topic> topics;

  @override
  List<Object?> get props => [id, title, subtitle, topics];
}

final class Topic extends Equatable {
  const Topic({
    required this.id,
    required this.lessonId,
    required this.title,
    required this.subtitle,
    required this.order,
    this.newNounOne,
    this.newNounOther,
  });

  final String id;
  final String lessonId;
  final String title;
  final String subtitle;

  /// Position in the whole course (0-based); new items follow this order.
  final int order;

  /// What the topic's new items are called on Today ("letter"/"letters"),
  /// from the optional `newNoun` in course.json.
  final String? newNounOne;
  final String? newNounOther;

  @override
  List<Object?> get props => [
    id,
    lessonId,
    title,
    subtitle,
    order,
    newNounOne,
    newNounOther,
  ];
}

/// Item ids whose German forms Today's header uses, and the greetings
/// with the items each one needs (TODAY_DECISION.md → Teaching on the
/// surface).
final class TodaySurface extends Equatable {
  const TodaySurface({
    required this.weekdayItemIds,
    required this.monthItemIds,
    required this.greetings,
  });

  /// Monday first, 7 ids.
  final List<String> weekdayItemIds;

  /// January first, 12 ids.
  final List<String> monthItemIds;
  final List<SurfaceGreeting> greetings;

  @override
  List<Object?> get props => [weekdayItemIds, monthItemIds, greetings];
}

final class SurfaceGreeting extends Equatable {
  const SurfaceGreeting({
    required this.fromMinute,
    required this.toMinute,
    required this.german,
    required this.requires,
  });

  /// Local minutes after midnight, [fromMinute] inclusive, [toMinute]
  /// exclusive.
  final int fromMinute;
  final int toMinute;
  final String german;
  final List<String> requires;

  @override
  List<Object?> get props => [fromMinute, toMinute, german, requires];
}
