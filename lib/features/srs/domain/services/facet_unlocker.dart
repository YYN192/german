import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/content/domain/services/conjugation.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

/// What the unlock rules need to know besides the item itself.
final class UnlockContext {
  const UnlockContext({
    this.introducedItemIds = const {},
    this.openedGuideTopicIds = const {},
    this.activeTopicId,
    this.cardStates = const {},
  });

  /// Items whose introduction card has been shown (§4.3).
  final Set<String> introducedItemIds;

  /// Topics whose guide the learner opened.
  final Set<String> openedGuideTopicIds;

  /// The topic being practised in a blocked topic session, if any.
  final String? activeTopicId;

  /// Card id → state for every existing card.
  final Map<String, CardState> cardStates;

  bool inReview(String itemId, Facet facet) =>
      cardStates[StudyCard.idFor(itemId, facet)] == CardState.review;

  bool exists(String itemId, Facet facet) =>
      cardStates.containsKey(StudyCard.idFor(itemId, facet));
}

/// The pure unlock rules of §4.2.
final class FacetUnlocker {
  const FacetUnlocker({
    this.genderRuleTopicIds = const {},
    this.verbTopicIds = const {},
    this.accusativeItemIds = const {},
  });

  /// Topics that teach gender rules: studying one unlocks the gender facet
  /// of its nouns immediately.
  final Set<String> genderRuleTopicIds;

  /// Topics that teach conjugation: studying one unlocks the conjugation
  /// facet of its verbs immediately (see DECISIONS.md).
  final Set<String> verbTopicIds;

  /// Nouns and pronouns that have an accusative sentence (they get an
  /// accusative facet).
  final Set<String> accusativeItemIds;

  /// Items that enter study through an introduction card. The others
  /// (minimal pairs, gender rules) unlock on their own conditions.
  static bool needsIntroduction(ContentItem item) => switch (item) {
    MinimalPair() || GenderRule() => false,
    _ => !item.isTransferOnly,
  };

  /// Every facet the item can ever have, in unlock order.
  List<Facet> allFacets(ContentItem item) {
    if (item.isTransferOnly) {
      return const [];
    }
    return switch (item) {
      Noun() => _nounFacets(item),
      Verb() => _verbFacets(item),
      Word() => const [MeaningFacet(), ProductionFacet()],
      Letter() => const [LetterNameFacet()],
      SoundRule() => const [SoundRuleFacet()],
      MinimalPair() => const [DiscriminateFacet()],
      GenderRule() => const [RuleApplyFacet()],
      PronounItem() => [
        const ProduceFacet(),
        if (accusativeItemIds.contains(item.id)) const AccusativeFacet(),
      ],
      Phrase() => const [ProduceFacet()],
      Chunk() => const [ProductionFacet()],
      SequenceSet() => const [OrderFacet()],
      FreeCard() => const [RecallFacet()],
    };
  }

  List<Facet> _nounFacets(Noun noun) {
    if (noun.genderOnly) {
      return const [GenderFacet()];
    }
    return [
      ..._nounChain(noun),
      if (accusativeItemIds.contains(noun.id)) const AccusativeFacet(),
    ];
  }

  /// The facets that unlock one after another.
  List<Facet> _nounChain(Noun noun) {
    return [
      const MeaningFacet(),
      const ProductionFacet(),
      const GenderFacet(),
      if (noun.hasPractisedPlural)
        const PluralFacet()
      else if (noun.number != NounNumber.both)
        const NumberCheckFacet(),
      const DictationFacet(),
    ];
  }

  List<Facet> _verbFacets(Verb verb) {
    if (verb.meaningOnly) {
      return const [MeaningFacet(), ProductionFacet()];
    }
    final forms = unpredictablePersons(verb).toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    return [
      const MeaningFacet(),
      const ProductionFacet(),
      const ConjugationFacet(),
      for (final p in forms) FormFacet(p),
      if (verb.principalParts != null) const PerfektFacet(),
    ];
  }

  /// Facets of [item] that are unlocked now.
  List<Facet> unlockedFacets(ContentItem item, UnlockContext ctx) {
    final all = allFacets(item);
    if (all.isEmpty) {
      return const [];
    }
    switch (item) {
      case MinimalPair(:final soundRuleId):
        return ctx.inReview(soundRuleId, const SoundRuleFacet())
            ? all
            : const [];
      case GenderRule(:final topicIds):
        return topicIds.any(ctx.openedGuideTopicIds.contains) ? all : const [];
      default:
        break;
    }
    if (!ctx.introducedItemIds.contains(item.id)) {
      return const [];
    }
    return switch (item) {
      Noun() => [
        ..._chain(
          item,
          all.where((f) => f is! AccusativeFacet).toList(),
          ctx,
          eager: _eagerNounFacets(item, ctx),
        ),
        if (all.contains(const AccusativeFacet()) &&
            _accusativeUnlocked(item, const GenderFacet(), ctx))
          const AccusativeFacet(),
      ],
      PronounItem() => [
        ..._chain(item, all.where((f) => f is! AccusativeFacet).toList(), ctx),
        if (all.contains(const AccusativeFacet()) &&
            _accusativeUnlocked(item, const ProduceFacet(), ctx))
          const AccusativeFacet(),
      ],
      Verb() => _verbUnlocked(item, all, ctx),
      _ => _chain(item, all, ctx),
    };
  }

  Set<Facet> _eagerNounFacets(Noun noun, UnlockContext ctx) {
    final active = ctx.activeTopicId;
    if (active != null &&
        genderRuleTopicIds.contains(active) &&
        noun.topicIds.contains(active)) {
      return {const GenderFacet()};
    }
    return const {};
  }

  /// After the accusative guide, once [known] (a noun's article, a
  /// pronoun's production) is in Review; in the accusative topic's own
  /// session, straight away.
  bool _accusativeUnlocked(ContentItem item, Facet known, UnlockContext ctx) =>
      ctx.activeTopicId == accusativeTopicId ||
      (ctx.openedGuideTopicIds.contains(accusativeTopicId) &&
          ctx.inReview(item.id, known));

  List<Facet> _verbUnlocked(Verb verb, List<Facet> all, UnlockContext ctx) {
    final active = ctx.activeTopicId;
    final eager =
        active != null &&
            verbTopicIds.contains(active) &&
            verb.topicIds.contains(active)
        ? {const ConjugationFacet()}
        : const <Facet>{};
    final base = _chain(
      verb,
      all.where((f) => f is! FormFacet && f is! PerfektFacet).toList(),
      ctx,
      eager: eager,
    );
    final tableKnown = ctx.inReview(verb.id, const ConjugationFacet());
    // The Perfekt: after its guide, once the present table is in Review;
    // in the Perfekt topic's own session, straight away.
    final perfekt =
        all.contains(const PerfektFacet()) &&
        (ctx.activeTopicId == perfektTopicId ||
            (tableKnown && ctx.openedGuideTopicIds.contains(perfektTopicId)));
    return [
      ...base,
      // Form facets unlock together once the table is in Review.
      if (tableKnown) ...all.whereType<FormFacet>(),
      if (perfekt) const PerfektFacet(),
    ];
  }

  /// First facet always; each next one when the previous is in Review.
  /// [eager] facets unlock regardless (and count as unlocked links).
  List<Facet> _chain(
    ContentItem item,
    List<Facet> ordered,
    UnlockContext ctx, {
    Set<Facet> eager = const {},
  }) {
    final result = <Facet>[];
    for (var i = 0; i < ordered.length; i++) {
      final facet = ordered[i];
      final unlocked =
          i == 0 ||
          eager.contains(facet) ||
          ctx.inReview(item.id, ordered[i - 1]);
      if (unlocked) {
        result.add(facet);
      }
    }
    return result;
  }
}
