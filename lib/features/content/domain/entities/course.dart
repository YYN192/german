import 'package:equatable/equatable.dart';

final class Course extends Equatable {
  const Course({required this.contentVersion, required this.lessons});

  final String contentVersion;
  final List<Lesson> lessons;

  /// Topics across all lessons, in course order.
  List<Topic> get topics => [for (final l in lessons) ...l.topics];

  @override
  List<Object?> get props => [contentVersion, lessons];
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
  });

  final String id;
  final String lessonId;
  final String title;
  final String subtitle;

  /// Position in the whole course (0-based); new items follow this order.
  final int order;

  @override
  List<Object?> get props => [id, lessonId, title, subtitle, order];
}
