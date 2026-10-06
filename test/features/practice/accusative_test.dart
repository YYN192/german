import 'package:flutter_test/flutter_test.dart' hide Evaluation;
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/content/domain/entities/banks.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/practice/domain/entities/answer.dart';
import 'package:stufe/features/practice/domain/entities/evaluation.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/entities/exercise_type.dart';
import 'package:stufe/features/practice/domain/entities/session_entry.dart';
import 'package:stufe/features/practice/domain/evaluators/answer_evaluator.dart';
import 'package:stufe/features/practice/domain/generators/gen_context.dart';
import 'package:stufe/features/practice/domain/generators/grammar_generators.dart'
    as grammar;
import 'package:stufe/features/practice/domain/services/exercise_picker.dart';
import 'package:stufe/features/practice/domain/services/extras_builder.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/services/facet_unlocker.dart';

import '../../helpers/content_fixture.dart';

StudyCard _card(
  String item,
  Facet facet, {
  int reps = 0,
  CardState state = CardState.learning,
  double stability = 2,
}) => StudyCard(
  itemId: item,
  facet: facet,
  state: state,
  due: DateTime.utc(2026),
  createdAt: DateTime.utc(2026),
  reps: reps,
  stability: stability,
);

void main() {
  late Curriculum c;
  late FacetUnlocker unlocker;
  const evaluator = AnswerEvaluator();
  const settings = Settings();

  setUpAll(() async {
    c = await loadRealCurriculum();
    unlocker = FacetUnlocker(accusativeItemIds: c.accusativeItemIds);
  });

  GenContext ctx([int seed = 1]) => GenContext(curriculum: c, rng: Rng(seed));
  Noun noun(String id) => c.itemOf<Noun>(id)!;

  AccusativeExercise exercise(
    String nounId, {
    bool choice = false,
    String? gap,
    int seed = 1,
  }) {
    for (var s = seed; s < seed + 50; s++) {
      final e = grammar.accusative(
        _card(nounId, const AccusativeFacet()),
        noun(nounId),
        ctx(s),
        choice: choice,
      ) as AccusativeExercise?;
      if (e != null && (gap == null || e.answer == gap)) {
        return e;
      }
    }
    throw StateError('no "$gap" sentence for $nounId');
  }

  Evaluation typed(AccusativeExercise e, String text, {int hints = 0}) =>
      evaluator.evaluate(e, TextAnswer(text, hintsUsed: hints), settings);

  group('article forms', () {
    test('Given each article kind, then only the masculine object changes', () {
      expect(ArticleKind.definite.accusative(Gender.masculine), 'den');
      expect(ArticleKind.indefinite.accusative(Gender.masculine), 'einen');
      expect(ArticleKind.negative.accusative(Gender.masculine), 'keinen');
      for (final k in ArticleKind.values) {
        for (final g in <Gender?>[Gender.feminine, Gender.neuter, null]) {
          expect(k.accusative(g), k.nominative(g), reason: '$k $g');
        }
      }
      expect(ArticleKind.indefinite.nominative(null), isNull);
      expect(ArticleKind.negative.nominative(null), 'keine');
      expect(ArticleKind.ofForm('Einen'), ArticleKind.indefinite);
      expect(ArticleKind.ofForm('dem'), isNull);
    });
  });

  group('unlocking', () {
    test('Given a noun without an accusative sentence, then it never gets '
        'an accusative facet', () {
      expect(
        unlocker.allFacets(noun('noun-kind')),
        isNot(contains(const AccusativeFacet())),
      );
      expect(
        unlocker.allFacets(noun('noun-mond')).last,
        const AccusativeFacet(),
      );
    });

    test('Given the article card in Review but the guide unopened, then the '
        'accusative stays locked; once the guide is opened it unlocks', () {
      final mond = noun('noun-mond');
      final gender = {
        StudyCard.idFor(mond.id, const GenderFacet()): CardState.review,
      };
      final closed = UnlockContext(
        introducedItemIds: {mond.id},
        cardStates: gender,
      );
      expect(
        unlocker.unlockedFacets(mond, closed),
        isNot(contains(const AccusativeFacet())),
      );
      final opened = UnlockContext(
        introducedItemIds: {mond.id},
        cardStates: gender,
        openedGuideTopicIds: {accusativeTopicId},
      );
      expect(
        unlocker.unlockedFacets(mond, opened),
        contains(const AccusativeFacet()),
      );
    });

    test('Given the guide opened but the article not yet in Review, then '
        'the accusative waits; in the topic\'s own session it unlocks', () {
      final mond = noun('noun-mond');
      final waiting = UnlockContext(
        introducedItemIds: {mond.id},
        openedGuideTopicIds: {accusativeTopicId},
      );
      expect(
        unlocker.unlockedFacets(mond, waiting),
        isNot(contains(const AccusativeFacet())),
      );
      final topic = UnlockContext(
        introducedItemIds: {mond.id},
        activeTopicId: accusativeTopicId,
      );
      expect(
        unlocker.unlockedFacets(mond, topic),
        contains(const AccusativeFacet()),
      );
    });
  });

  group('generation', () {
    test('Given der Mond as a choice, then the gap is the article and the '
        'options are every definite form', () {
      final e = exercise('noun-mond', choice: true);
      expect(e.type, ExerciseType.accusative);
      expect(e.options, ['der', 'den', 'die', 'das']);
      expect(e.options[e.correctIndex], 'den');
      expect('${e.before}${e.answer}${e.after}', 'Ich sehe den Mond.');
      expect(e.nominativePhrase, 'der Mond');
      expect(e.feedback.ruleText, 'Masculine object: der → den.');
      expect(e.feedback.ruleTopicId, accusativeTopicId);
    });

    test('Given a trap noun, then its object article stays the same and '
        'the rule says so', () {
      final e = exercise('noun-jacke');
      expect(e.answer, 'die');
      expect(e.feedback.ruleText, 'Feminine object: die stays die.');
      final leute = exercise('noun-leute');
      expect(leute.nominativePhrase, 'die Leute');
      expect(leute.feedback.ruleText, 'Plural object: die stays die.');
    });

    test('Given a noun without accusative sentences, then there is no E28', () {
      expect(grammar.accusative(null, noun('noun-kind'), ctx()), isNull);
    });
  });

  group('grading', () {
    test('Given the right article, alone or with the noun, then it is '
        'Correct', () {
      final e = exercise('noun-computer', gap: 'einen');
      expect(typed(e, 'einen'), isA<Correct>());
      expect(typed(e, ' Einen Computer '), isA<Correct>());
    });

    test('Given the subject form for a masculine object, then the reason '
        'names the case and the article card stays put', () {
      final e = exercise('noun-mond');
      final r = typed(e, 'der');
      expect(r, isA<Wrong>());
      expect(r.reason, 'Masculine object: der → den.');
      expect(r.expected, 'den Mond');
      expect(r.bringForward, isEmpty);
    });

    test('Given the masculine object form on a trap, then the reason says '
        'only masculine changes', () {
      final e = exercise('noun-jacke');
      final r = typed(e, 'den');
      expect(r.reason, 'Only masculine changes: die Jacke stays die Jacke.');
      expect(r.bringForward, isEmpty);
    });

    test('Given an article of another gender, then the article card is '
        'brought forward', () {
      final e = exercise('noun-mond', choice: true);
      final r = evaluator.evaluate(
        e,
        ChoiceAnswer(e.options.indexOf('das')),
        settings,
      );
      expect(r, isA<Wrong>());
      expect(r.reason, startsWith('der Mond.'));
      expect(r.bringForward, [const GenderFacet()]);
    });

    test('Given a hint, then a right typed article is capped at Hard', () {
      final e = exercise('noun-mond');
      expect(typed(e, 'den', hints: 1).defaultRating, Rating.hard);
      expect(typed(e, 'den').defaultRating, Rating.good);
    });
  });

  group('spot the error', () {
    test('Given the article card, then accusative entries never appear; '
        'given the accusative card, then only they do', () {
      for (var s = 0; s < 40; s++) {
        final gender = grammar.spotError(
          _card('noun-mond', const GenderFacet()),
          noun('noun-mond'),
          ctx(s),
        ) as SpotErrorExercise;
        expect(gender.entry.grammar, isNull);
        final acc = grammar.spotError(
          _card('noun-mond', const AccusativeFacet()),
          noun('noun-mond'),
          ctx(s),
        ) as SpotErrorExercise;
        expect(acc.entry.grammar, ErrorGrammar.accusative);
      }
    });
  });

  group('ladder and topic session', () {
    test('Given a new accusative card, then it starts as a choice; a young '
        'one is typed or spot-the-error', () {
      final picker = ExercisePicker(c);
      final mond = noun('noun-mond');
      expect(picker.candidates(_card(mond.id, const AccusativeFacet()), mond), [
        const ExercisePlan(ExerciseType.accusative, choice: true),
      ]);
      final young = _card(
        mond.id,
        const AccusativeFacet(),
        reps: 4,
        state: CardState.review,
        stability: 10,
      );
      expect(picker.candidates(young, mond).map((p) => p.type), [
        ExerciseType.accusative,
        ExerciseType.spotError,
      ]);
    });

    test('Given the accusative topic, then the session adds four practice '
        'sentences: two masculine, one trap, one pronoun, two as a choice', () {
      for (var s = 0; s < 10; s++) {
        final exercises = [
          for (final e in const ExtrasBuilder().topicSpecific(
            accusativeTopicId,
            c,
            ctx(s),
          ))
            (e as PracticeEntry).exercise,
        ];
        expect(exercises, hasLength(ExtrasBuilder.accusativeCount));
        final nouns = exercises.whereType<AccusativeExercise>();
        expect(
          nouns.where((e) => e.noun.gender == Gender.masculine),
          hasLength(2),
        );
        expect(exercises.whereType<AccusativePronounExercise>(), hasLength(1));
        expect(
          exercises.where((e) => (e as AccusativeGap).choice),
          hasLength(2),
        );
      }
    });
  });

  group('pronouns', () {
    PronounItem pronoun(String id) => c.itemOf<PronounItem>(id)!;

    AccusativePronounExercise pron(String id, {bool choice = false}) =>
        grammar.accusative(
              _card(id, const AccusativeFacet()),
              pronoun(id),
              ctx(),
              choice: choice,
            )!
            as AccusativePronounExercise;

    test('Given a pronoun, then its accusative card follows production: '
        'after the guide, once production is in Review', () {
      final ich = pronoun('pron-ich');
      expect(unlocker.allFacets(ich), [
        const ProduceFacet(),
        const AccusativeFacet(),
      ]);
      final ctx0 = UnlockContext(
        introducedItemIds: {ich.id},
        openedGuideTopicIds: {accusativeTopicId},
        cardStates: {
          StudyCard.idFor(ich.id, const ProduceFacet()): CardState.review,
        },
      );
      expect(
        unlocker.unlockedFacets(ich, ctx0),
        contains(const AccusativeFacet()),
      );
    });

    test('Given ich as a choice, then the options hold mich and ich, in '
        'alphabetical order, and the gap is the pronoun', () {
      final e = pron('pron-ich', choice: true);
      expect(e.answer, 'mich');
      expect(e.options, containsAll(['mich', 'ich']));
      expect(e.options, hasLength(3));
      expect(
        e.options,
        [...e.options]
          ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase())),
      );
      expect('${e.before}${e.answer}${e.after}', e.sentence.de);
      expect(e.hint, 'ich');
      expect(e.feedback.ruleText, 'Object pronoun: ich → mich.');
    });

    test('Given the subject form, then it is wrong with the pronoun rule; '
        'sie and es stay the same', () {
      final e = pron('pron-er');
      expect(
        evaluator.evaluate(e, const TextAnswer('er'), settings).reason,
        'Object pronoun: er → ihn.',
      );
      expect(
        evaluator.evaluate(e, const TextAnswer('Ihn'), settings),
        isA<Correct>(),
      );
      expect(pron('pron-es').feedback.ruleText, 'Object pronoun: es stays es.');
    });

    test('Given formal Sie typed in lower case, then it is wrong and says '
        'why', () {
      final e = pron('pron-sie-formal');
      final r = evaluator.evaluate(e, const TextAnswer('sie'), settings);
      expect(r, isA<Wrong>());
      expect(r.reason, 'Formal Sie keeps its capital: Sie.');
      expect(
        evaluator.evaluate(e, const TextAnswer('Sie'), settings),
        isA<Correct>(),
      );
    });

    test('Given capital Sie for she, then it is wrong: Sie is the formal '
        'you', () {
      final e = pron('pron-sie-she');
      final r = evaluator.evaluate(e, const TextAnswer('Sie'), settings);
      expect(r, isA<Wrong>());
      expect(r.reason, 'Capital Sie is the formal you; here it is sie.');
    });

    test('Given a pronoun accusative card, then it starts as a choice', () {
      final picker = ExercisePicker(c);
      final du = pronoun('pron-du');
      expect(picker.candidates(_card(du.id, const AccusativeFacet()), du), [
        const ExercisePlan(ExerciseType.accusative, choice: true),
      ]);
    });
  });
}
