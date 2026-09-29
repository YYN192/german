import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

/// The scheduling algorithm behind a domain interface (§4.8), so the domain
/// never imports the FSRS package and the algorithm could be swapped.
abstract interface class SpacedRepetitionScheduler {
  StudyCard newCard(String itemId, Facet facet, DateTime nowUtc);

  ({StudyCard card, ReviewRecord record}) review(
    StudyCard card,
    Rating rating,
    DateTime nowUtc,
  );

  /// `due - now` for each rating, computed on copies (E01 buttons).
  Map<Rating, Duration> previewIntervals(StudyCard card, DateTime nowUtc);

  double retrievability(StudyCard card, DateTime nowUtc);
}

/// Formats an interval like `10m`, `1d`, `3d`, `2w`, `3mo` (§4.8).
String formatInterval(Duration d) {
  final minutes = d.inMinutes;
  if (minutes < 60) {
    return '${minutes < 1 ? 1 : minutes}m';
  }
  final hours = d.inHours;
  if (hours < 24) {
    return '${hours}h';
  }
  final days = (d.inHours / 24).round();
  if (days < 14) {
    return '${days}d';
  }
  if (days < 60) {
    return '${(days / 7).round()}w';
  }
  if (days < 365) {
    return '${(days / 30).round()}mo';
  }
  return '${(days / 365).toStringAsFixed(days % 365 == 0 ? 0 : 1)}y';
}
