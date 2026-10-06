import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/services/facet_unlocker.dart';

import '../../helpers/content_fixture.dart';

void main() {
  late Curriculum c;
  const unlocker = FacetUnlocker(
    genderRuleTopicIds: {'gender_der', 'gender_die', 'gender_das'},
    verbTopicIds: {'verbs_regular', 'verbs_vowel_change'},
  );

  setUpAll(() async {
    c = await loadRealCurriculum();
  });

  Map<String, CardState> review(String itemId, List<Facet> facets) => {
    for (final f in facets) StudyCard.idFor(itemId, f): CardState.review,
  };

  group('nouns', () {
    test('Given a noun not yet introduced, then nothing is unlocked', () {
      final kind = c.itemOf<Noun>('noun-kind')!;
      expect(unlocker.unlockedFacets(kind, const UnlockContext()), isEmpty);
    });

    test('Given an introduced noun, then only meaning is unlocked', () {
      final kind = c.itemOf<Noun>('noun-kind')!;
      final ctx = UnlockContext(introducedItemIds: {kind.id});
      expect(unlocker.unlockedFacets(kind, ctx), [const MeaningFacet()]);
    });

    test('Given meaning in Review, then production unlocks next', () {
      final kind = c.itemOf<Noun>('noun-kind')!;
      final ctx = UnlockContext(
        introducedItemIds: {kind.id},
        cardStates: review(kind.id, [const MeaningFacet()]),
      );
      expect(unlocker.unlockedFacets(kind, ctx), [
        const MeaningFacet(),
        const ProductionFacet(),
      ]);
    });

    test('Given the full chain in Review, then all five facets exist', () {
      final kind = c.itemOf<Noun>('noun-kind')!;
      final ctx = UnlockContext(
        introducedItemIds: {kind.id},
        cardStates: review(kind.id, [
          const MeaningFacet(),
          const ProductionFacet(),
          const GenderFacet(),
          const PluralFacet(),
        ]),
      );
      expect(unlocker.unlockedFacets(kind, ctx), [
        const MeaningFacet(),
        const ProductionFacet(),
        const GenderFacet(),
        const PluralFacet(),
        const DictationFacet(),
      ]);
    });

    test('Given a gender-rule topic session, then gender unlocks at once', () {
      final kind = c.itemOf<Noun>('noun-kind')!;
      final ctx = UnlockContext(
        introducedItemIds: {kind.id},
        activeTopicId: 'gender_das',
      );
      expect(unlocker.unlockedFacets(kind, ctx), [
        const MeaningFacet(),
        const GenderFacet(),
      ]);
    });

    test('Given a gender topic the noun is not in, then gender waits', () {
      final kind = c.itemOf<Noun>('noun-kind')!;
      final ctx = UnlockContext(
        introducedItemIds: {kind.id},
        activeTopicId: 'gender_der',
      );
      expect(unlocker.unlockedFacets(kind, ctx), [const MeaningFacet()]);
    });

    test('Given singular-only and plural-only nouns, then a number check '
        'replaces the plural facet', () {
      for (final id in ['noun-obst', 'noun-eltern']) {
        final noun = c.itemOf<Noun>(id)!;
        final facets = unlocker.allFacets(noun);
        expect(facets, contains(const NumberCheckFacet()), reason: id);
        expect(facets, isNot(contains(const PluralFacet())), reason: id);
      }
    });

    test('Given a (P) noun, then it has neither plural nor number check', () {
      final noun = c.itemOf<Noun>('noun-januar')!;
      expect(unlocker.allFacets(noun), [
        const MeaningFacet(),
        const ProductionFacet(),
        const GenderFacet(),
        const DictationFacet(),
      ]);
    });

    test('Given a proper noun, then only the gender facet exists', () {
      final noun = c.itemOf<Noun>('noun-schweiz')!;
      expect(unlocker.allFacets(noun), [const GenderFacet()]);
    });

    test('Given a transfer noun, then it never gets facets', () {
      final noun = c.itemOf<Noun>('noun-zeitung')!;
      final ctx = UnlockContext(introducedItemIds: {noun.id});
      expect(unlocker.unlockedFacets(noun, ctx), isEmpty);
    });
  });

  group('verbs', () {
    test('Given a vowel-change verb, then facets are meaning → production → '
        'conjugation → form:du, form:erSieEs → Perfekt', () {
      final v = c.itemOf<Verb>('verb-lesen')!;
      expect(unlocker.allFacets(v), [
        const MeaningFacet(),
        const ProductionFacet(),
        const ConjugationFacet(),
        const FormFacet(Person.du),
        const FormFacet(Person.erSieEs),
        const PerfektFacet(),
      ]);
    });

    test('Given a regular verb, then there are no form facets', () {
      final v = c.itemOf<Verb>('verb-lernen')!;
      expect(unlocker.allFacets(v).whereType<FormFacet>(), isEmpty);
    });

    test('Given sein, then all six form facets exist', () {
      final v = c.itemOf<Verb>('verb-sein')!;
      expect(unlocker.allFacets(v).whereType<FormFacet>().length, 6);
    });

    test('Given a dental verb, then ihr gets a form facet', () {
      final v = c.itemOf<Verb>('verb-bilden')!;
      expect(unlocker.allFacets(v).whereType<FormFacet>(), [
        const FormFacet(Person.ihr),
      ]);
    });

    test('Given a meaning-only verb, then only meaning and production', () {
      final v = c.itemOf<Verb>('verb-moechten')!;
      expect(unlocker.allFacets(v), [
        const MeaningFacet(),
        const ProductionFacet(),
      ]);
    });

    test('Given conjugation in Review, then the form facets unlock', () {
      final v = c.itemOf<Verb>('verb-lesen')!;
      final ctx = UnlockContext(
        introducedItemIds: {v.id},
        cardStates: review(v.id, [
          const MeaningFacet(),
          const ProductionFacet(),
          const ConjugationFacet(),
        ]),
      );
      expect(unlocker.unlockedFacets(v, ctx).whereType<FormFacet>().length, 2);
    });

    test('Given a verb topic session, then conjugation unlocks at once', () {
      final v = c.itemOf<Verb>('verb-lesen')!;
      final ctx = UnlockContext(
        introducedItemIds: {v.id},
        activeTopicId: 'verbs_vowel_change',
      );
      expect(unlocker.unlockedFacets(v, ctx), [
        const MeaningFacet(),
        const ConjugationFacet(),
      ]);
    });
  });

  group('other kinds', () {
    test('Given an introduced letter, then its name facet is available', () {
      final l = c.itemOf<Letter>('letter-h')!;
      expect(
        unlocker.unlockedFacets(l, UnlockContext(introducedItemIds: {l.id})),
        [const LetterNameFacet()],
      );
    });

    test('Given an introduced sound rule, then its rule facet exists', () {
      final r = c.itemOf<SoundRule>('sr-final-g')!;
      expect(
        unlocker.unlockedFacets(r, UnlockContext(introducedItemIds: {r.id})),
        [const SoundRuleFacet()],
      );
    });

    test('Given a minimal pair, then it unlocks only when its sound rule is '
        'in Review (no introduction needed)', () {
      final p = c.itemOf<MinimalPair>('mp-zahlen-zaehlen')!;
      expect(unlocker.unlockedFacets(p, const UnlockContext()), isEmpty);
      final ctx = UnlockContext(
        cardStates: review(p.soundRuleId, [const SoundRuleFacet()]),
      );
      expect(unlocker.unlockedFacets(p, ctx), [const DiscriminateFacet()]);
      expect(FacetUnlocker.needsIntroduction(p), isFalse);
    });

    test('Given a gender rule, then it unlocks after its guide is opened', () {
      final r = c.itemOf<GenderRule>('rule-die-suffixes')!;
      expect(unlocker.unlockedFacets(r, const UnlockContext()), isEmpty);
      expect(
        unlocker.unlockedFacets(
          r,
          const UnlockContext(openedGuideTopicIds: {'gender_die'}),
        ),
        [const RuleApplyFacet()],
      );
    });

    test('Given pronouns, phrases, chunks and sequences, then their single '
        'facet is available once introduced', () {
      final cases = <String, Facet>{
        'pron-wir': const ProduceFacet(),
        'phrase-wie-heisst-du': const ProduceFacet(),
        'chunk-aus-der-schweiz': const ProductionFacet(),
        'seq-weekdays': const OrderFacet(),
      };
      for (final e in cases.entries) {
        final item = c.item(e.key)!;
        expect(
          unlocker.unlockedFacets(
            item,
            UnlockContext(introducedItemIds: {item.id}),
          ),
          [e.value],
          reason: e.key,
        );
      }
    });

    test('Given a word, then meaning then production', () {
      final w = c.itemOf<Word>('word-gut')!;
      expect(unlocker.allFacets(w), [
        const MeaningFacet(),
        const ProductionFacet(),
      ]);
    });
  });

  test('Given every facet key, then Facet.parse round-trips', () {
    for (final item in c.items) {
      for (final f in unlocker.allFacets(item)) {
        expect(Facet.parse(f.key), f);
      }
    }
  });
}
