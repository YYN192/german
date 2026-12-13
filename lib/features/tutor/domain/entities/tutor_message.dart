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
