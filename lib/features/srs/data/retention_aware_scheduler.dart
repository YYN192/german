import 'package:stufe/features/srs/data/fsrs_scheduler_adapter.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/services/spaced_repetition_scheduler.dart';

/// Follows the "desired retention" setting: rebuilds the FSRS scheduler
/// whenever the value changes.
final class RetentionAwareScheduler implements SpacedRepetitionScheduler {
  RetentionAwareScheduler(this._retention, {this.enableFuzzing = true});

  final double Function() _retention;
  final bool enableFuzzing;
  FsrsSchedulerAdapter? _adapter;

  FsrsSchedulerAdapter get _current {
    final r = _retention();
    final a = _adapter;
    if (a != null && a.desiredRetention == r) {
      return a;
    }
    return _adapter = FsrsSchedulerAdapter(
      desiredRetention: r,
      enableFuzzing: enableFuzzing,
    );
  }

  @override
  StudyCard newCard(String itemId, Facet facet, DateTime nowUtc) =>
      _current.newCard(itemId, facet, nowUtc);

  @override
  ({StudyCard card, ReviewRecord record}) review(
    StudyCard card,
    Rating rating,
    DateTime nowUtc,
  ) => _current.review(card, rating, nowUtc);

  @override
  Map<Rating, Duration> previewIntervals(StudyCard card, DateTime nowUtc) =>
      _current.previewIntervals(card, nowUtc);

  @override
  double retrievability(StudyCard card, DateTime nowUtc) =>
      _current.retrievability(card, nowUtc);
}
