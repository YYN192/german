import 'package:flutter_test/flutter_test.dart' hide Evaluation;
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/practice/domain/entities/answer.dart';
import 'package:stufe/features/practice/domain/entities/evaluation.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/entities/exercise_type.dart';
import 'package:stufe/features/practice/domain/entities/session_entry.dart';
import 'package:stufe/features/practice/domain/evaluators/answer_evaluator.dart';
import 'package:stufe/features/practice/domain/evaluators/typed_answer_evaluator.dart';
import 'package:stufe/features/practice/domain/generators/exercise_factory.dart';
import 'package:stufe/features/practice/domain/generators/gen_context.dart';
import 'package:stufe/features/practice/domain/generators/grammar_generators.dart'
    as grammar;
import 'package:stufe/features/practice/domain/services/auto_answer.dart';
import 'package:stufe/features/practice/domain/services/exercise_picker.dart';
import 'package:stufe/features/practice/domain/services/extras_builder.dart';
import 'package:stufe/features/practice/domain/services/session_builder.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/services/facet_unlocker.dart';

import '../../helpers/content_fixture.dart';

final _t0 = DateTime.utc(2026, 10, 1);

StudyCard card(String item, Facet facet, {int reps = 0, double? stability}) =>
    StudyCard(
      itemId: item,
      facet: facet,
      state: reps == 0 ? CardState.learning : CardState.review,
      due: _t0,
      createdAt: _t0,
      reps: reps,
      stability: stability,
    );

void main() {
  late Curriculum c;
  late ExerciseFactory factory;
  const evaluator = AnswerEvaluator();
  const settings = Settings();

  setUpAll(() async {
    c = await loadRealCurriculum();
    factory = ExerciseFactory(ExercisePicker(c));
  });

  GenContext ctx([int seed = 1]) => GenContext(curriculum: c, rng: Rng(seed));
  Evaluation grade(Exercise e, Answer a) => evaluator.evaluate(e, a, settings);
  Verb verb(String id) => c.itemOf<Verb>(id)!;
  Noun noun(String id) => c.itemOf<Noun>(id)!;

  group('every generated exercise', () {
    test('Given every card, stage and ladder plan, then the right answer is '
        'Correct and a wrong one is not; every M5 type occurs', () {
      final unlocker = FacetUnlocker(accusativeNounIds: c.accusativeNounIds);
      final picker = ExercisePicker(c);
      final stages = [
        (reps: 0, stability: null),
        (reps: 1, stability: 2.0),
        (reps: 5, stability: 10.0),
        (reps: 9, stability: 40.0),
      ];
      final seen = <ExerciseType>{};
      var seed = 0;
      for (final item in c.schedulableItems) {
        for (final facet in unlocker.allFacets(item)) {
          for (final s in stages) {
            final cd = card(
              item.id,
              facet,
              reps: s.reps,
              stability: s.stability,
            );
            for (final plan in picker.candidates(cd, item)) {
              final e = factory.build(plan, cd, item, ctx(seed++));
              if (e == null) {
                continue;
              }
              seen.add(e.type);
              final right = grade(e, correctAnswerFor(e));
              expect(
                right,
                isA<Correct>(),
                reason: '${e.type.code} ${item.id} ${facet.key}: $right',
              );
              final wrong = grade(e, wrongAnswerFor(e));
              expect(
                wrong,
                isNot(isA<Correct>()),
                reason: '${e.type.code} ${item.id} ${facet.key}',
              );
            }
          }
        }
      }
      expect(
        seen,
        containsAll([
          ExerciseType.genderRule,
          ExerciseType.conjugationGrid,
          ExerciseType.quickConjugate,
          ExerciseType.verbGroupSort,
          ExerciseType.spotError,
          ExerciseType.pronounSwap,
          ExerciseType.whoCouldItBe,
          ExerciseType.register,
          ExerciseType.sequence,
          ExerciseType.compass,
          ExerciseType.capitalisation,
          ExerciseType.nominalise,
          ExerciseType.animalFamily,
          ExerciseType.countryChunk,
          ExerciseType.translate,
          ExerciseType.caseArticle,
          ExerciseType.perfekt,
        ]),
      );
    });

    test('Given every topic, then its extras round-trip as well', () {
      const extras = ExtrasBuilder();
      for (final t in c.topics) {
        for (final entry in extras.topicSpecific(t.id, c, ctx(3))) {
          final e = (entry as PracticeEntry).exercise;
          expect(e.graded, isFalse);
          expect(grade(e, correctAnswerFor(e)), isA<Correct>());
          expect(grade(e, wrongAnswerFor(e)), isNot(isA<Correct>()));
        }
      }
    });
  });

  group('E06 gender-rule detective', () {
    test('Given a rule card with exceptions, then about 25% of items are '
        'traps', () {
      final rule = c.itemOf<GenderRule>('rule-die-e-ending')!;
      var traps = 0;
      const n = 400;
      for (var i = 0; i < n; i++) {
        final e =
            grammar.genderRule(
                  card(rule.id, const RuleApplyFacet()),
                  rule,
                  ctx(i),
                )!
                as GenderRuleExercise;
        if (e.isTrap) {
          traps++;
          expect(rule.exceptionNounIds, contains(e.noun.id));
        }
      }
      expect(traps / n, inInclusiveRange(0.17, 0.33));
    });

    test('Given an unseen transfer noun, then its suffix is highlighted and '
        'the feedback names the rule', () {
      final e =
          grammar.genderRule(null, noun('noun-zeitung'), ctx())!
              as GenderRuleExercise;
      expect(e.noun.lemma.substring(e.suffixStart!), 'ung');
      expect(e.feedback.ruleText, contains('-ung → die'));
      expect(e.graded, isFalse);
      expect(grade(e, const ChoiceAnswer(1)), isA<Correct>());
      expect(grade(e, const ChoiceAnswer(0)), isA<Wrong>());
    });
  });

  group('E13 conjugation grid', () {
    ConjugationGridExercise grid(String id) =>
        ConjugationGridExercise(itemId: id, card: null, verb: verb(id));
    final lesen = ['lese', 'liest', 'liest', 'lesen', 'lest', 'lesen'];

    test('Given all six forms, then Correct with six correct parts', () {
      final r = grade(grid('verb-lesen'), GridAnswer(lesen));
      expect(r, isA<Correct>());
      expect(r.parts.map((p) => p.verdict), everyElement(PartVerdict.correct));
    });

    test('Given one wrong cell, then the card is rated Again, the cell is '
        'named with its rule and its form card is brought forward', () {
      final cells = [...lesen]..[1] = 'lest';
      final r = grade(grid('verb-lesen'), GridAnswer(cells));
      expect(r, isA<Wrong>());
      expect(r.defaultRating, Rating.again);
      expect(r.parts[1].verdict, PartVerdict.wrong);
      expect(r.reason, contains('e → ie'));
      expect(r.bringForward, contains(const FormFacet(Person.du)));
    });

    test('Given one cell with a typo, then Almost (Hard)', () {
      final cells = [
        'spiele',
        'spielst',
        'spielt',
        'spilen',
        'spielt',
        'spielen',
      ];
      final r = grade(grid('verb-spielen'), GridAnswer(cells));
      expect(r, isA<Almost>());
      expect(r.defaultRating, Rating.hard);
    });
  });

  group('E14 / E15', () {
    test(
      'Given "du liest" with the pronoun, then Correct; "lest" is wrong',
      () {
        final e = QuickConjugateExercise(
          itemId: 'verb-lesen',
          card: null,
          verb: verb('verb-lesen'),
          person: Person.du,
        );
        expect(grade(e, const TextAnswer('du liest')), isA<Correct>());
        expect(grade(e, const TextAnswer('lest')), isA<Wrong>());
      },
    );

    test('Given the wrong group, then Wrong even with the right form; the '
        'right group with a wrong form says so', () {
      final e = VerbGroupSortExercise(
        itemId: 'verb-fahren',
        card: null,
        verb: verb('verb-fahren'),
        person: Person.du,
      );
      final regular = VerbGroupSortExercise.groups.indexOf(VerbGroup.regular);
      final aToAe = VerbGroupSortExercise.groups.indexOf(VerbGroup.aToAe);
      expect(
        grade(e, GroupSortAnswer(groupIndex: regular, form: 'fährst')),
        isA<Wrong>(),
      );
      expect(
        grade(e, GroupSortAnswer(groupIndex: aToAe, form: 'fährst')),
        isA<Correct>(),
      );
      final r = grade(e, GroupSortAnswer(groupIndex: aToAe, form: 'fahrst'));
      expect(r, isNot(isA<Correct>()));
    });

    test('Given the special-stem topic, then transfer verbs come as E15 '
        'practice', () {
      final extras = const ExtrasBuilder().topicSpecific(
        'verbs_special_stems',
        c,
        ctx(),
      );
      expect(extras, hasLength(ExtrasBuilder.transferCount));
      for (final x in extras) {
        final e = (x as PracticeEntry).exercise as VerbGroupSortExercise;
        expect(e.verb.isTransferOnly, isTrue);
      }
    });
  });

  group('E16 spot the error', () {
    SpotErrorExercise spot(String sentence) {
      final entry = c.errors.firstWhere((e) => e.sentence == sentence);
      return SpotErrorExercise(
        itemId: 'x',
        card: null,
        entry: entry,
        tokens: sentence.replaceAll(RegExp(r'[.,!?]'), '').split(' ').toList(),
      );
    }

    test('Given the error found and fixed, then Correct; an unfixed or '
        'transliterated fix is Wrong', () {
      final e = spot('Er fahrt nach Berlin.');
      expect(
        grade(e, const SpotErrorAnswer(tokenIndex: 1, correction: 'fährt')),
        isA<Correct>(),
      );
      expect(
        grade(e, const SpotErrorAnswer(tokenIndex: 1, correction: 'fahrt')),
        isA<Wrong>(),
      );
      expect(
        grade(e, const SpotErrorAnswer(tokenIndex: 1, correction: 'faehrt')),
        isA<Wrong>(),
      );
    });

    test('Given the wrong word tapped or "All correct", then Wrong', () {
      final e = spot('Er fahrt nach Berlin.');
      expect(
        grade(e, const SpotErrorAnswer(tokenIndex: 0, correction: 'Er')),
        isA<Wrong>(),
      );
      expect(grade(e, const SpotErrorAnswer()), isA<Wrong>());
    });

    test('Given a correct sentence, then only "All correct" is Correct', () {
      final e = spot('Du reist nach Berlin.');
      expect(grade(e, const SpotErrorAnswer()), isA<Correct>());
      expect(grade(e, const SpotErrorAnswer(tokenIndex: 1)), isA<Wrong>());
    });

    test('Given formal Ihnen typed lowercase as the fix, then Wrong', () {
      final e = spot('Hallo, Herr Weber! Wie geht es dir?');
      final idx = e.wrongIndex!;
      expect(
        grade(e, SpotErrorAnswer(tokenIndex: idx, correction: 'Ihnen')),
        isA<Correct>(),
      );
      expect(
        grade(e, SpotErrorAnswer(tokenIndex: idx, correction: 'ihnen')),
        isA<Wrong>(),
      );
    });
  });

  group('E17 / E18 / E19 pronouns and register', () {
    test('Given "er" for "Der Computer ist neu.", then Almost (sentence '
        'capital); "Er" and the full sentence are Correct', () {
      final swap = c.pronounSwaps.firstWhere((s) => s.id == 'swap-01');
      final e = PronounSwapExercise(itemId: 'pron-er', card: null, swap: swap);
      expect(grade(e, const TextAnswer('Er')), isA<Correct>());
      expect(grade(e, const TextAnswer('er')), isA<Almost>());
      expect(grade(e, const TextAnswer('Er ist neu.')), isA<Correct>());
      expect(grade(e, const TextAnswer('Es')), isA<Wrong>());
    });

    test('Given "spielt", then er, sie (she), es and ihr is exact; a subset '
        'is Almost; nothing right is Wrong', () {
      final e = WhoCouldItBeExercise(
        itemId: 'pron-er',
        card: null,
        verb: verb('verb-spielen'),
        form: 'spielt',
      );
      final all = {
        Subject.er.index,
        Subject.sieShe.index,
        Subject.es.index,
        Subject.ihr.index,
      };
      expect(e.correctSubjects, all);
      expect(grade(e, MultiChoiceAnswer(all)), isA<Correct>());
      expect(grade(e, MultiChoiceAnswer({Subject.er.index})), isA<Almost>());
      expect(grade(e, MultiChoiceAnswer({Subject.wir.index})), isA<Wrong>());
    });

    test('Given a formal transform typed with lowercase sie, then Wrong', () {
      final to = c.itemsOfType<Phrase>().firstWhere(
        (p) => p.german == 'Wie heißen Sie?',
      );
      final from = c.itemOf<Phrase>(to.pairId!)!;
      final e = RegisterExercise(itemId: to.id, card: null, from: from, to: to);
      expect(grade(e, const TextAnswer('Wie heißen Sie?')), isA<Correct>());
      expect(grade(e, const TextAnswer('Wie heißen sie?')), isA<Wrong>());
    });

    test('Given a du/ihr/Sie pronoun card, then a situation can be asked', () {
      final item = c.item('pron-sie-formal')!;
      final e =
          grammar.register(card(item.id, const ProduceFacet()), item, ctx())!
              as RegisterExercise;
      expect(e.situation!.answer, 'Sie');
      expect(grade(e, const ChoiceAnswer(2)), isA<Correct>());
    });
  });

  group('E20 / E21 sequences, time, compass', () {
    test('Given "after Mittwoch", then Donnerstag with or without der; a '
        'wrong article is Wrong', () {
      final e = NextInSequenceExercise(
        itemId: 'noun-donnerstag',
        card: null,
        previous: 'Mittwoch',
        answer: noun('noun-donnerstag'),
      );
      expect(grade(e, const TextAnswer('Donnerstag')), isA<Correct>());
      expect(grade(e, const TextAnswer('der Donnerstag')), isA<Correct>());
      expect(grade(e, const TextAnswer('die Donnerstag')), isA<Wrong>());
      expect(grade(e, const TextAnswer('donnerstag')), isA<Almost>());
    });

    test('Given the afternoon card, then the clock time lies in 14–18', () {
      for (var seed = 0; seed < 40; seed++) {
        final e = grammar.calendar(
          card('noun-nachmittag', const ProductionFacet()),
          noun('noun-nachmittag'),
          ctx(seed),
        );
        if (e is TimeOfDayExercise) {
          expect(e.hour, inInclusiveRange(14, 17));
          expect(grade(e, const TextAnswer('der Nachmittag')), isA<Correct>());
        }
      }
    });

    test('Given a weekday order, then only the exact order is Correct', () {
      final set = c.itemOf<SequenceSet>('seq-weekdays')!;
      final e =
          grammar.sequenceOrder(card(set.id, const OrderFacet()), set, ctx())!
              as SequenceOrderExercise;
      expect(e.type, ExerciseType.sequence);
      expect(e.labels.first, 'der Montag');
      final ok = List<int>.generate(e.labels.length, (i) => i);
      expect(grade(e, OrderAnswer(ok)), isA<Correct>());
      final swapped = [...ok]
        ..[0] = 1
        ..[1] = 0;
      expect(grade(e, OrderAnswer(swapped)), isA<Wrong>());
    });

    test('Given the how-are-you scale, then it is logged as E19', () {
      final set = c.itemOf<SequenceSet>('seq-how-are-you')!;
      final e = grammar.sequenceOrder(null, set, ctx())!;
      expect(e.type, ExerciseType.register);
    });

    test('Given der Südwesten, then the compass has eight points and the '
        'target is the sixth', () {
      final e =
          grammar.compass(
                card('noun-suedwesten', const ProductionFacet()),
                noun('noun-suedwesten'),
                ctx(),
              )!
              as CompassExercise;
      expect(e.points, hasLength(8));
      expect(e.target, 5);
    });
  });

  group('E22 – E27', () {
    test('Given a capitalisation sentence, then a missed noun is Wrong and '
        'named', () {
      final rule = c.item('rule-capitalisation')!;
      final e =
          grammar.capitalisation(
                card(rule.id, const RuleApplyFacet()),
                rule,
                ctx(),
              )!
              as CapitalisationExercise;
      expect(e.capitals, contains(0));
      expect(grade(e, MultiChoiceAnswer(e.capitals)), isA<Correct>());
      final missing = {...e.capitals}..remove(0);
      final r = grade(e, MultiChoiceAnswer(missing));
      expect(r, isA<Wrong>());
      expect(r.reason, contains(e.words.first));
    });

    test('Given "lesen", then "das Lesen"; "die Lesen" is Wrong', () {
      final n = c.itemsOfType<Noun>().firstWhere(
        (n) => n.nominalisedFrom == 'lesen',
      );
      final e = NominaliseExercise(
        itemId: n.id,
        card: null,
        source: 'lesen',
        noun: n,
      );
      expect(grade(e, const TextAnswer('das Lesen')), isA<Correct>());
      expect(grade(e, const TextAnswer('die Lesen')), isA<Wrong>());
    });

    test('Given the mare card, then the verdict follows its own slot; the '
        'other slots are still marked', () {
      final e =
          grammar.animalFamily(
                card('noun-stute', const ProductionFacet()),
                noun('noun-stute'),
                ctx(),
              )!
              as AnimalFamilyExercise;
      final r = grade(
        e,
        const GridAnswer(['die Hengst', 'die Stute', 'der Fohlen']),
      );
      expect(r, isA<Correct>());
      expect(r.parts.map((p) => p.verdict), [
        PartVerdict.wrong,
        PartVerdict.correct,
        PartVerdict.wrong,
      ]);
      final bad = grade(
        e,
        const GridAnswer(['der Hengst', 'das Stute', 'das Fohlen']),
      );
      expect(bad, isA<Wrong>());
    });

    test('Given a listed V2 alternative, then the builder accepts it', () {
      final s = c.sentences.firstWhere((s) => s.id == 'sent-04');
      final e = grammar.sentenceBuilder(s, ctx())! as SentenceBuilderExercise;
      expect(e.tiles.map((t) => t.toLowerCase()).toSet(), {
        'wir',
        'spielen',
        'im',
        'park',
      });
      int at(String w) =>
          e.tiles.indexWhere((t) => t.toLowerCase() == w.toLowerCase());
      expect(
        grade(e, OrderAnswer([at('im'), at('Park'), at('spielen'), at('wir')])),
        isA<Correct>(),
      );
      expect(
        grade(e, OrderAnswer([at('wir'), at('im'), at('Park'), at('spielen')])),
        isA<Wrong>(),
      );
    });

    test('Given the regular-verb topic, then every builder is followed by '
        'the translation of the same sentence', () {
      final extras = const ExtrasBuilder().topicSpecific(
        'verbs_regular',
        c,
        ctx(),
      );
      final exercises = [for (final x in extras) (x as PracticeEntry).exercise];
      for (final (i, e) in exercises.indexed) {
        if (e is SentenceBuilderExercise) {
          final later = exercises
              .skip(i + 1)
              .whereType<TranslateSentenceExercise>();
          expect(
            later.any((t) => t.sentence.id == e.sentence.id),
            isTrue,
            reason: e.sentence.id,
          );
        }
      }
      expect(exercises.whereType<SentenceBuilderExercise>(), isNotEmpty);
    });

    test('Given "lest" for "liest" in a sentence, then Wrong (not a typo) '
        'and the stem change is named', () {
      final s = c.sentences.firstWhere(
        (s) => s.verbId == 'verb-lesen' && !s.clozeOnly,
      );
      final e = TranslateSentenceExercise(
        itemId: 'verb-lesen',
        card: null,
        sentence: s,
        verb: verb('verb-lesen'),
      );
      expect(grade(e, TextAnswer(s.de)), isA<Correct>());
      final broken = s.de.replaceFirst('liest', 'lest');
      if (broken != s.de) {
        final r = grade(e, TextAnswer(broken));
        expect(r, isA<Wrong>());
        expect(r.reason, GradingText.verbStem('liest'));
      }
    });
  });

  group('article sprint', () {
    test('Given 12 sprint cards among others, then they run in chains of '
        'at most 10 back to back', () {
      const sprintPlan = ExercisePlan(ExerciseType.article, sprint: true);
      const other = ExercisePlan(ExerciseType.typedProduction);
      final nouns = c.itemsOfType<Noun>().where((n) => !n.isTransferOnly);
      final sprint = [
        for (final n in nouns.take(12))
          CardEntry(
            card(n.id, const GenderFacet(), reps: 9, stability: 40),
            plan: sprintPlan,
            topicId: 'a',
          ),
      ];
      final rest = [
        for (final n in nouns.skip(20).take(8))
          CardEntry(
            card(n.id, const ProductionFacet(), reps: 3, stability: 5),
            plan: other,
            topicId: 'b',
          ),
      ];
      final q = const SessionBuilder().build(
        due: [...sprint, ...rest],
        newItemIds: const [],
        maxReviews: 100,
        rng: Rng(1),
      );
      final flags = [for (final e in q) (e as CardEntry).plan?.sprint ?? false];
      final runs = <int>[];
      var run = 0;
      for (final f in flags) {
        if (f) {
          run++;
        } else if (run > 0) {
          runs.add(run);
          run = 0;
        }
      }
      if (run > 0) {
        runs.add(run);
      }
      expect(runs, [10, 2]);
    });
  });
}
