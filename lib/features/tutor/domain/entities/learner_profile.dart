import 'package:equatable/equatable.dart';

/// The exam track the learner follows (`docs/VISION.md`).
enum TutorTrack { igcse, testdaf }

/// Provisional: the onboarding spec sets the final list
/// (`docs/contracts/tutor-chat.md`).
enum LearnerGoal { exam, level, practice }

/// Provisional, like [LearnerGoal].
enum LearnerReason { school, university, work, travel, family, interest, other }

enum CefrLevel {
  a1('A1'),
  a1Plus('A1+'),
  a2('A2');

  const CefrLevel(this.wire);

  /// The value in the tutor contract.
  final String wire;
}

/// What onboarding knows about the learner. A null field is unknown and
/// is left out of the tutor request; onboarding does not exist yet, so
/// [LearnerProfile.unknown] is all the app has.
final class LearnerProfile extends Equatable {
  const LearnerProfile({
    this.track,
    this.goal,
    this.reason,
    this.examMonth,
    this.level,
    this.minutesPerDay,
  });

  static const unknown = LearnerProfile();

  final TutorTrack? track;
  final LearnerGoal? goal;
  final LearnerReason? reason;

  /// `YYYY-MM`.
  final String? examMonth;
  final CefrLevel? level;

  /// 5 to 60.
  final int? minutesPerDay;

  @override
  List<Object?> get props => [
    track,
    goal,
    reason,
    examMonth,
    level,
    minutesPerDay,
  ];
}
