import 'package:stufe/features/content/domain/entities/banks.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/entities/session_entry.dart';
import 'package:stufe/features/practice/domain/generators/exercise_factory.dart';
import 'package:stufe/features/practice/domain/generators/gen_context.dart';
import 'package:stufe/features/practice/domain/generators/grammar_generators.dart'
    as grammar;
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

  /// How many transfer items a topic session adds.
  static const transferCount = 3;

  /// Transfer items and sentence builders for the topic (§5):
  /// - gender-rule topics: unseen transfer nouns → E06;
  /// - special-stem / vowel-change topics: transfer verbs → E15;
  /// - verbs_regular: E26 builders, each followed by E27 on the same
  ///   sentence;
  /// - the accusative: E28 on two masculine objects, one trap and one
  ///   pronoun, the first two as a choice;
  /// - the Perfekt: E29 on three haben verbs and one sein verb, the first
  ///   two as a choice.
  List<SessionEntry> topicSpecific(
    String topicId,
    Curriculum curriculum,
    GenContext ctx,
  ) {
    final ruleIds = {
      for (final r in curriculum.itemsOfType<GenderRule>())
        if (r.gender != null && r.topicIds.contains(topicId)) r.id,
    };
    final out = <SessionEntry>[];
    if (ruleIds.isNotEmpty) {
      final nouns = ctx.rng.shuffled([
        for (final n in curriculum.itemsOfType<Noun>())
          if (n.isTransferOnly && n.ruleIds.any(ruleIds.contains)) n,
      ]);
      for (final n in nouns) {
        if (out.length == transferCount) {
          break;
        }
        final e = grammar.genderRule(null, n, ctx);
        if (e != null) {
          out.add(PracticeEntry(e));
        }
      }
    }
    if (topicId == 'verbs_special_stems' || topicId == 'verbs_vowel_change') {
      final verbs = ctx.rng.shuffled([
        for (final v in curriculum.itemsOfType<Verb>())
          if (v.isTransferOnly && v.topicIds.contains(topicId)) v,
      ]);
      for (final v in verbs.take(transferCount)) {
        final e = grammar.verbGroupSort(null, v, ctx);
        if (e != null) {
          out.add(PracticeEntry(e));
        }
      }
    }
    if (topicId == 'verbs_regular') {
      out.addAll(_builderPairs(curriculum, ctx));
    }
    if (topicId == accusativeTopicId) {
      out.addAll(_accusativeTasters(curriculum, ctx));
    }
    if (topicId == perfektTopicId) {
      out.addAll(_perfektTasters(curriculum, ctx));
    }
    return out;
  }

  /// How many Perfekt verbs a topic session adds.
  static const perfektCount = 4;

  List<SessionEntry> _perfektTasters(Curriculum curriculum, GenContext ctx) {
    final verbs = ctx.rng.shuffled([
      for (final v in curriculum.itemsInTopic(perfektTopicId))
        if (v is Verb && v.principalParts != null) v,
    ]);
    bool sein(Verb v) => v.principalParts!.auxiliary == 'sein';
    final picked = [
      ...verbs.where((v) => !sein(v)).take(perfektCount - 1),
      ...verbs.where(sein).take(1),
    ];
    final out = <SessionEntry>[];
    for (final (i, v) in ctx.rng.shuffled(picked).indexed) {
      final e = grammar.perfekt(null, v, ctx, choice: i < 2);
      if (e != null) {
        out.add(PracticeEntry(e));
      }
    }
    return out;
  }

  /// How many accusative sentences a topic session adds.
  static const accusativeCount = 4;

  List<SessionEntry> _accusativeTasters(Curriculum curriculum, GenContext ctx) {
    final sentences = ctx.rng.shuffled(curriculum.caseSentences);
    Gender? gender(CaseSentence s) =>
        curriculum.itemOf<Noun>(s.targetId)?.gender;
    bool isNoun(CaseSentence s) => s.nounId != null;
    // Two masculine objects, one trap that does not change, one pronoun.
    final picked = [
      ...sentences
          .where((s) => isNoun(s) && gender(s) == Gender.masculine)
          .take(accusativeCount - 2),
      ...sentences
          .where((s) => isNoun(s) && gender(s) != Gender.masculine)
          .take(1),
      ...sentences.where((s) => !isNoun(s)).take(1),
    ];
    final out = <SessionEntry>[];
    for (final (i, s) in ctx.rng.shuffled(picked).indexed) {
      final item = curriculum.item(s.targetId);
      final e = item == null
          ? null
          : grammar.accusative(null, item, ctx, choice: i < 2, fixed: s);
      if (e != null) {
        out.add(PracticeEntry(e));
      }
    }
    return out;
  }

  /// B1 B2 T1 B3 T2 … Tn: every builder is followed by its translation,
  /// one exercise later so the sentence is not copied from the screen.
  List<SessionEntry> _builderPairs(Curriculum curriculum, GenContext ctx) {
    final builders = <Exercise>[];
    final translations = <Exercise>[];
    for (final s in curriculum.sentences.where((s) => s.builder)) {
      final verb = s.verbId == null ? null : curriculum.item(s.verbId!);
      if (verb == null) {
        continue;
      }
      final b = grammar.sentenceBuilder(s, ctx);
      final t = grammar.translate(null, verb, ctx, fixed: s);
      if (b != null && t != null) {
        builders.add(b);
        translations.add(t);
      }
    }
    final out = <SessionEntry>[];
    for (var i = 0; i < builders.length; i++) {
      out.add(PracticeEntry(builders[i]));
      if (i > 0) {
        out.add(PracticeEntry(translations[i - 1]));
      }
    }
    if (translations.isNotEmpty) {
      out.add(PracticeEntry(translations.last));
    }
    return out;
  }
}
