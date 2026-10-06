part of 'session_bloc.dart';

sealed class SessionEvent extends Equatable {
  const SessionEvent();

  @override
  List<Object?> get props => [];
}

final class SessionStarted extends SessionEvent {
  const SessionStarted({
    this.kind = SessionKind.general,
    this.topicId,
    this.limit,
    this.itemIds = const [],
  });

  final SessionKind kind;
  final String? topicId;

  /// Review cap ("Just 5 minutes": about five minutes' worth; catch-up:
  /// today's budget).
  final int? limit;

  /// The items a `weak` session practises.
  final List<String> itemIds;

  @override
  List<Object?> get props => [kind, topicId, limit, itemIds];
}

/// The learner read an introduction card (optionally adding a mnemonic).
final class IntroContinued extends SessionEvent {
  const IntroContinued({this.mnemonic});
  final String? mnemonic;

  @override
  List<Object?> get props => [mnemonic];
}

final class AnswerSubmitted extends SessionEvent {
  const AnswerSubmitted(this.answer, {this.responseMs = 0});

  final Answer answer;

  /// From the exercise becoming visible to Check (§4.9).
  final int responseMs;

  @override
  List<Object?> get props => [answer, responseMs];
}

/// "I knew it": mark a wrong objective answer correct, once.
final class AnswerOverridden extends SessionEvent {
  const AnswerOverridden();
}

/// Continue from the feedback panel.
final class FeedbackContinued extends SessionEvent {
  const FeedbackContinued();
}

/// The one-off "Make it stick" sheet was closed.
final class LeechResolved extends SessionEvent {
  const LeechResolved({this.mnemonic, this.suspend = false});
  final String? mnemonic;
  final bool suspend;

  @override
  List<Object?> get props => [mnemonic, suspend];
}

/// A "Say it" attempt finished (stats only; never graded, §5 E12).
final class SpeechAttemptLogged extends SessionEvent {
  const SpeechAttemptLogged({
    required this.itemId,
    required this.transcript,
    required this.matched,
  });

  final String itemId;
  final String transcript;
  final bool matched;

  @override
  List<Object?> get props => [itemId, transcript, matched];
}

final class SessionFinishRequested extends SessionEvent {
  const SessionFinishRequested();
}
