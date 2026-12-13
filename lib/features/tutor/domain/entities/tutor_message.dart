import 'package:equatable/equatable.dart';

/// No `system` role: the server alone writes the instructions.
enum TutorRole { user, assistant }

final class TutorMessage extends Equatable {
  const TutorMessage(this.role, this.text);

  const TutorMessage.user(this.text) : role = TutorRole.user;

  const TutorMessage.assistant(this.text) : role = TutorRole.assistant;

  final TutorRole role;
  final String text;

  @override
  List<Object?> get props => [role, text];
}

/// The caps of `docs/contracts/tutor-chat.md`. Starting values; the
/// contract, its fixtures and these change together.
abstract final class TutorLimits {
  static const version = 1;
  static const learnerMessages = 20;
  static const userChars = 600;
  static const assistantChars = 2000;
  static const recentTopics = 5;
  static const missed = 20;
  static const lemmaChars = 40;
  static const minMinutesPerDay = 5;
  static const maxMinutesPerDay = 60;
}

// Listed, not String.trim(): Dart's trim also drops U+0085 and
// JavaScript's does not, and both sides must agree.
final _blank = RegExp(r'^[ \t\n\r]*$');

/// True when [text] holds nothing but spaces, tabs and line breaks.
bool isBlankTutorText(String text) => _blank.hasMatch(text);
