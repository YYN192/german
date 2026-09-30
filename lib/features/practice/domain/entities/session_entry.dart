import 'package:equatable/equatable.dart';

import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/services/exercise_picker.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

/// One slot of a session queue.
sealed class SessionEntry extends Equatable {
  const SessionEntry();

  /// The content item this entry is about.
  String get itemId;
}

/// The introduction card of a new item (§4.3).
final class IntroEntry extends SessionEntry {
  const IntroEntry(this.itemId);

  @override
  final String itemId;

  @override
  List<Object?> get props => ['intro', itemId];
}

/// The first retrieval of a just-introduced item: resolves at runtime to
/// the item's first card (it does not exist until the intro is shown).
final class FirstRetrievalEntry extends SessionEntry {
  const FirstRetrievalEntry(this.itemId);

  @override
  final String itemId;

  @override
  List<Object?> get props => ['first', itemId];
}

/// A scheduled card. [plan] was chosen when the queue was built, so
/// interleaving can look at exercise types.
final class CardEntry extends SessionEntry {
  const CardEntry(this.card, {this.plan, this.topicId, this.graded = true});

  final StudyCard card;
  final ExercisePlan? plan;
  final String? topicId;

  /// False for extra, not-yet-due practice in a topic session.
  final bool graded;

  @override
  String get itemId => card.itemId;

  @override
  List<Object?> get props => ['card', card.id, plan, graded];
}

/// A ready-made practice-only exercise (transfer items, sentence builder).
final class PracticeEntry extends SessionEntry {
  const PracticeEntry(this.exercise);

  final Exercise exercise;

  @override
  String get itemId => exercise.itemId;

  @override
  List<Object?> get props => ['practice', exercise];
}

/// A failed exercise coming back (§4.5 step 5). Never re-rates FSRS.
final class RetryEntry extends SessionEntry {
  const RetryEntry(this.exercise, {this.card});

  final Exercise exercise;

  /// The card (if any) so a fresh variant can be generated.
  final StudyCard? card;

  @override
  String get itemId => exercise.itemId;

  @override
  List<Object?> get props => ['retry', exercise, card?.id];
}
