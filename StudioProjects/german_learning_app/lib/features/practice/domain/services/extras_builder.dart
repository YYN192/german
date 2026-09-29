import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/practice/domain/entities/session_entry.dart';
import 'package:stufe/features/practice/domain/generators/exercise_factory.dart';
import 'package:stufe/features/practice/domain/generators/gen_context.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

/// Practice-only extras for blocked topic sessions: the topic's not-yet-due
/// cards (ungraded) when the session would otherwise be short, plus the
/// topic's transfer and sentence-builder items.
final class ExtrasBuilder {
  const ExtrasBuilder({this.minimumSession = 12});

  /// Topic sessions are topped up to about this many exercises.
  final int minimumSession;

  List<SessionEntry> topicExtras({
    required String topicId,
    required Curriculum curriculum,
    required GenContext ctx,
    required ExerciseFactory factory,
    required int queueSize,
    required List<StudyCard> notDueCards,
  }) {
    final extras = <SessionEntry>[...topicSpecific(topicId, curriculum, ctx)];
    final missing = minimumSession - queueSize - extras.length;
    if (missing > 0 && notDueCards.isNotEmpty) {
      // Weakest first: lowest stability.
      final sorted = [...notDueCards]
        ..sort((a, b) => a.stabilityDays.compareTo(b.stabilityDays));
      for (final card in sorted.take(missing)) {
        final item = curriculum.item(card.itemId);
        if (item == null) {
          continue;
        }
        extras.add(
          CardEntry(
            card,
            plan: factory.planFor(card, item, ctx),
            topicId: topicId,
            graded: false,
          ),
        );
      }
    }
    return extras;
  }

  /// Transfer items and sentence builders for the topic (filled in with the
  /// grammar exercises).
  List<SessionEntry> topicSpecific(
    String topicId,
    Curriculum curriculum,
    GenContext ctx,
  ) => const [];
}
