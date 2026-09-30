import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/practice/domain/services/distractor_service.dart';
import 'package:stufe/features/practice/domain/services/feedback_factory.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';

/// Everything a generator may use. Generators are pure functions of
/// `(content, card, rng, settings)` (§6.3).
final class GenContext {
  GenContext({
    required this.curriculum,
    required this.rng,
    this.settings = const Settings(),
    this.seenItemIds = const {},
    this.mnemonics = const {},
    this.hour = 12,
  }) : distractors = DistractorService(curriculum),
       feedback = FeedbackFactory(curriculum);

  final Curriculum curriculum;
  final Rng rng;
  final Settings settings;

  /// Items the learner has already met (distractors prefer these).
  final Set<String> seenItemIds;
  final Map<String, String> mnemonics;

  /// Local hour, for time-of-day prompts (E20c) that need a clock time.
  final int hour;

  final DistractorService distractors;
  final FeedbackFactory feedback;

  String? mnemonicFor(String itemId) => mnemonics[itemId];
}
