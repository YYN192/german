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
import 'package:stufe/features/practice/domain/evaluators/typed_answer_evaluator.dart';
import 'package:stufe/features/practice/domain/generators/gen_context.dart';
import 'package:stufe/features/practice/domain/generators/grammar_generators.dart'
    as grammar;
import 'package:stufe/features/practice/domain/services/exercise_picker.dart';
import 'package:stufe/features/practice/domain/services/extras_builder.dart';
import 'package:stufe/features/practice/domain/services/session_builder.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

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

/// The grammar exercise types, one behaviour each. Every-item sweeps are in
/// test/content/exercise_coverage_test.dart.
void main() {
  late Curriculum c;
  const evaluator = AnswerEvaluator();
  const settings = Settings();

  setUpAll(() async {
    c = await loadRealCurriculum();
  });

  GenContext ctx([int seed = 1]) => GenContext(curriculum: c, rng: Rng(seed));
  Evaluation grade(Exercise e, Answer a) => evaluator.evaluate(e, a, settings);
  Verb verb(String id) => c.itemOf<Verb>(id)!;
  Noun noun(String id) => c.itemOf<Noun>(id)!;

  group('E06 gender-rule detective', () {
    List<GenderRuleExercise> sample() {
      final rule = c.itemOf<GenderRule>('rule-die-e-ending')!;
      return [
        for (var i = 0; i < 400; i++)
          grammar.genderRule(
                card(rule.id, const RuleApplyFacet()),
                rule,
                ctx(i),
              )!
              as GenderRuleExercise,
      ];
    }

    test('Given a rule card with exceptions, then about 25% of items are '
        'traps', () {
      final s = sample();
      expect(
        s.where((e) => e.isTrap).length / s.length,
        inInclusiveRange(0.17, 0.33),
      );
    });

    test('Given a trap, then its noun is one of the rule\'s exceptions', () {
      final rule = c.itemOf<GenderRule>('rule-die-e-ending')!;
      final traps = sample().where((e) => e.isTrap);
      expect(
        traps.every((e) => rule.exceptionNounIds.contains(e.noun.id)),
        isTrue,
      );
    });

    group('an unseen transfer noun', () {
      GenderRuleExercise zeitung() =>
          grammar.genderRule(null, noun('noun-zeitung'), ctx())!
              as GenderRuleExercise;

      test('Given die Zeitung, then the suffix -ung is highlighted', () {
        final e = zeitung();
        expect(e.noun.lemma.substring(e.suffixStart!), 'ung');
      });

      test('Given die Zeitung, then the feedback names the rule', () {
        expect(zeitung().feedback.ruleText, contains('-ung → die'));
      });

      test('Given a transfer noun, then the exercise is not graded', () {
        expect(zeitung().graded, isFalse);
      });

      test('Given die chosen, then Correct', () {
        expect(grade(zeitung(), const ChoiceAnswer(1)), isA<Correct>());
      });

      test('Given der chosen, then Wrong', () {
        expect(grade(zeitung(), const ChoiceAnswer(0)), isA<Wrong>());
      });
    });
  });

  group('E13 conjugation grid', () {
    ConjugationGridExercise grid(String id) =>
        ConjugationGridExercise(itemId: id, card: null, verb: verb(id));
    final lesen = ['lese', 'liest', 'liest', 'lesen', 'lest', 'lesen'];
    Evaluation oneWrong() =>
        grade(grid('verb-lesen'), GridAnswer([...lesen]..[1] = 'lest'));

    test('Given all six forms, then Correct', () {
      expect(grade(grid('verb-lesen'), GridAnswer(lesen)), isA<Correct>());
    });

    test('Given all six forms, then every part is correct', () {
      final r = grade(grid('verb-lesen'), GridAnswer(lesen));
      expect(r.parts.map((p) => p.verdict), everyElement(PartVerdict.correct));
    });

    test('Given one wrong cell, then Wrong, rated Again', () {
      expect(
        oneWrong(),
        isA<Wrong>().having((r) => r.defaultRating, 'rating', Rating.again),
      );
    });

    test('Given one wrong cell, then that cell is marked wrong', () {
      expect(oneWrong().parts[1].verdict, PartVerdict.wrong);
    });

    test('Given a wrong du cell, then the reason names the e → ie rule', () {
      expect(oneWrong().reason, contains('e → ie'));
    });

    test('Given a wrong du cell, then the du form card is brought '
        'forward', () {
      expect(oneWrong().bringForward, contains(const FormFacet(Person.du)));
    });

    test('Given one cell with a typo, then Almost, rated Hard', () {
      final cells = [
        'spiele',
        'spielst',
        'spielt',
        'spilen',
        'spielt',
        'spielen',
      ];
      final r = grade(grid('verb-spielen'), GridAnswer(cells));
      expect(
        r,
        isA<Almost>().having((r) => r.defaultRating, 'rating', Rating.hard),
      );
    });
  });

  group('E14 quick conjugate', () {
    QuickConjugateExercise duLesen() => QuickConjugateExercise(
      itemId: 'verb-lesen',
      card: null,
      verb: verb('verb-lesen'),
      person: Person.du,
    );

    test('Given "du liest" with the pronoun, then Correct', () {
      expect(grade(duLesen(), const TextAnswer('du liest')), isA<Correct>());
    });

    test('Given "lest" for du, then Wrong', () {
      expect(grade(duLesen(), const TextAnswer('lest')), isA<Wrong>());
    });
  });

  group('E15 verb group sort', () {
    VerbGroupSortExercise fahren() => VerbGroupSortExercise(
      itemId: 'verb-fahren',
      card: null,
      verb: verb('verb-fahren'),
      person: Person.du,
    );
    final regular = VerbGroupSortExercise.groups.indexOf(VerbGroup.regular);
    final aToAe = VerbGroupSortExercise.groups.indexOf(VerbGroup.aToAe);

    test('Given the wrong group with the right form, then Wrong', () {
      expect(
        grade(fahren(), GroupSortAnswer(groupIndex: regular, form: 'fährst')),
        isA<Wrong>(),
      );
    });

    test('Given the right group and form, then Correct', () {
      expect(
        grade(fahren(), GroupSortAnswer(groupIndex: aToAe, form: 'fährst')),
        isA<Correct>(),
      );
    });

    test('Given the right group with a wrong form, then not Correct', () {
      expect(
        grade(fahren(), GroupSortAnswer(groupIndex: aToAe, form: 'fahrst')),
        isNot(isA<Correct>()),
      );
    });

    group('special-stem topic', () {
      List<VerbGroupSortExercise> extras() => [
        for (final x in const ExtrasBuilder().topicSpecific(
          'verbs_special_stems',
          c,
          ctx(),
        ))
          (x as PracticeEntry).exercise as VerbGroupSortExercise,
      ];

      test('Given the special-stem topic, then it adds the transfer '
          'practice count', () {
        expect(extras(), hasLength(ExtrasBuilder.transferCount));
      });

      test('Given the special-stem topic, then the practice verbs are '
          'transfer verbs', () {
        expect(extras().every((e) => e.verb.isTransferOnly), isTrue);
      });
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

    const fahrt = 'Er fahrt nach Berlin.';
    Evaluation fix(int? index, [String correction = '']) => grade(
      spot(fahrt),
      SpotErrorAnswer(tokenIndex: index, correction: correction),
    );

    test('Given the error found and fixed, then Correct', () {
      expect(fix(1, 'fährt'), isA<Correct>());
    });

    test('Given the error found but left unchanged, then Wrong', () {
      expect(fix(1, 'fahrt'), isA<Wrong>());
    });

    test('Given the fix transliterated (ae for ä), then Wrong', () {
      expect(fix(1, 'faehrt'), isA<Wrong>());
    });

    test('Given the wrong word tapped, then Wrong', () {
      expect(fix(0, 'Er'), isA<Wrong>());
    });

    test('Given "All correct" for a sentence with an error, then Wrong', () {
      expect(fix(null), isA<Wrong>());
    });

    test('Given a correct sentence, then "All correct" is Correct', () {
      expect(
        grade(spot('Du reist nach Berlin.'), const SpotErrorAnswer()),
        isA<Correct>(),
      );
    });

    test('Given a correct sentence, then tapping a word is Wrong', () {
      expect(
        grade(
          spot('Du reist nach Berlin.'),
          const SpotErrorAnswer(tokenIndex: 1),
        ),
        isA<Wrong>(),
      );
    });

    group('formal Ihnen', () {
      const sentence = 'Hallo, Herr Weber! Wie geht es dir?';

      test('Given Ihnen as the fix, then Correct', () {
        final e = spot(sentence);
        expect(
          grade(
            e,
            SpotErrorAnswer(tokenIndex: e.wrongIndex, correction: 'Ihnen'),
          ),
          isA<Correct>(),
        );
      });

      test('Given ihnen in lowercase as the fix, then Wrong', () {
        final e = spot(sentence);
        expect(
          grade(
            e,
            SpotErrorAnswer(tokenIndex: e.wrongIndex, correction: 'ihnen'),
          ),
          isA<Wrong>(),
        );
      });
    });
  });

  group('E17 pronoun swap', () {
    PronounSwapExercise swap() => PronounSwapExercise(
      itemId: 'pron-er',
      card: null,
      swap: c.pronounSwaps.firstWhere((s) => s.id == 'swap-01'),
    );

    for (final (answer, verdict) in <(String, Matcher)>[
      ('Er', isA<Correct>()),
      ('er', isA<Almost>()),
      ('Er ist neu.', isA<Correct>()),
      ('Es', isA<Wrong>()),
    ]) {
      test('Given "$answer" for "Der Computer ist neu.", then $verdict', () {
        expect(grade(swap(), TextAnswer(answer)), verdict);
      });
    }
  });

  group('E18 who could it be', () {
    WhoCouldItBeExercise spielt() => WhoCouldItBeExercise(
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

    test('Given "spielt", then er, sie (she), es and ihr are the subjects', () {
      expect(spielt().correctSubjects, all);
    });

    test('Given every subject chosen, then Correct', () {
      expect(grade(spielt(), MultiChoiceAnswer(all)), isA<Correct>());
    });

    test('Given a subset chosen, then Almost', () {
      expect(
        grade(spielt(), MultiChoiceAnswer({Subject.er.index})),
        isA<Almost>(),
      );
    });

    test('Given no right subject chosen, then Wrong', () {
      expect(
        grade(spielt(), MultiChoiceAnswer({Subject.wir.index})),
        isA<Wrong>(),
      );
    });
  });

  group('E19 register', () {
    RegisterExercise formal() {
      final to = c.itemsOfType<Phrase>().firstWhere(
        (p) => p.german == 'Wie heißen Sie?',
      );
      final from = c.itemOf<Phrase>(to.pairId!)!;
      return RegisterExercise(itemId: to.id, card: null, from: from, to: to);
    }

    test('Given a formal transform with Sie, then Correct', () {
      expect(
        grade(formal(), const TextAnswer('Wie heißen Sie?')),
        isA<Correct>(),
      );
    });

    test('Given a formal transform with lowercase sie, then Wrong', () {
      expect(
        grade(formal(), const TextAnswer('Wie heißen sie?')),
        isA<Wrong>(),
      );
    });

    test('Given a formal Sie pronoun card, then the situation asks for '
        'Sie', () {
      final item = c.item('pron-sie-formal')!;
      final e =
          grammar.register(card(item.id, const ProduceFacet()), item, ctx())!
              as RegisterExercise;
      expect(e.situation!.answer, 'Sie');
    });

    test('Given a formal Sie situation, then the Sie option is Correct', () {
      final item = c.item('pron-sie-formal')!;
      final e =
          grammar.register(card(item.id, const ProduceFacet()), item, ctx())!
              as RegisterExercise;
      expect(grade(e, const ChoiceAnswer(2)), isA<Correct>());
    });

    test('Given the how-are-you scale, then it is logged as E19', () {
      final set = c.itemOf<SequenceSet>('seq-how-are-you')!;
      expect(
        grammar.sequenceOrder(null, set, ctx())!.type,
        ExerciseType.register,
      );
    });
  });

  group('E20 next in sequence', () {
    NextInSequenceExercise donnerstag() => NextInSequenceExercise(
      itemId: 'noun-donnerstag',
      card: null,
      previous: 'Mittwoch',
      answer: noun('noun-donnerstag'),
    );

    for (final (answer, verdict) in <(String, Matcher)>[
      ('Donnerstag', isA<Correct>()),
      ('der Donnerstag', isA<Correct>()),
      ('die Donnerstag', isA<Wrong>()),
      ('donnerstag', isA<Almost>()),
    ]) {
      test('Given "$answer" after Mittwoch, then $verdict', () {
        expect(grade(donnerstag(), TextAnswer(answer)), verdict);
      });
    }
  });

  group('E20 time of day', () {
    List<TimeOfDayExercise> afternoons() => [
      for (var seed = 0; seed < 40; seed++)
        if (grammar.calendar(
              card('noun-nachmittag', const ProductionFacet()),
              noun('noun-nachmittag'),
              ctx(seed),
            )
            case final TimeOfDayExercise e)
          e,
    ];

    test('Given the afternoon card, then the clock time lies in 14–17', () {
      expect(
        afternoons().map((e) => e.hour),
        everyElement(inInclusiveRange(14, 17)),
      );
    });

    test('Given the afternoon card, then "der Nachmittag" is Correct', () {
      for (final e in afternoons()) {
        expect(grade(e, const TextAnswer('der Nachmittag')), isA<Correct>());
      }
    });
  });

  group('E20 sequence order', () {
    SequenceOrderExercise weekdays() {
      final set = c.itemOf<SequenceSet>('seq-weekdays')!;
      return grammar.sequenceOrder(
            card(set.id, const OrderFacet()),
            set,
            ctx(),
          )!
          as SequenceOrderExercise;
    }

    List<int> inOrder(SequenceOrderExercise e) =>
        List<int>.generate(e.labels.length, (i) => i);

    test('Given the weekdays, then it is a sequence starting der Montag', () {
      final e = weekdays();
      expect((e.type, e.labels.first), (ExerciseType.sequence, 'der Montag'));
    });

    test('Given the exact order, then Correct', () {
      final e = weekdays();
      expect(grade(e, OrderAnswer(inOrder(e))), isA<Correct>());
    });

    test('Given the first two swapped, then Wrong', () {
      final e = weekdays();
      final swapped = inOrder(e)
        ..[0] = 1
        ..[1] = 0;
      expect(grade(e, OrderAnswer(swapped)), isA<Wrong>());
    });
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
    expect((e.points.length, e.target), (8, 5));
  });

  group('E22 capitalisation', () {
    CapitalisationExercise sentence() {
      final rule = c.item('rule-capitalisation')!;
      return grammar.capitalisation(
            card(rule.id, const RuleApplyFacet()),
            rule,
            ctx(),
          )!
          as CapitalisationExercise;
    }

    Evaluation missedFirst() {
      final e = sentence();
      return grade(e, MultiChoiceAnswer({...e.capitals}..remove(0)));
    }

    test('Given a capitalisation sentence, then the first word is a '
        'capital', () {
      expect(sentence().capitals, contains(0));
    });

    test('Given every capital marked, then Correct', () {
      final e = sentence();
      expect(grade(e, MultiChoiceAnswer(e.capitals)), isA<Correct>());
    });

    test('Given a missed capital, then Wrong', () {
      expect(missedFirst(), isA<Wrong>());
    });

    test('Given a missed capital, then the reason names the word', () {
      expect(missedFirst().reason, contains(sentence().words.first));
    });
  });

  group('E24 nominalise', () {
    NominaliseExercise lesen() {
      final n = c.itemsOfType<Noun>().firstWhere(
        (n) => n.nominalisedFrom == 'lesen',
      );
      return NominaliseExercise(
        itemId: n.id,
        card: null,
        source: 'lesen',
        noun: n,
      );
    }

    test('Given "lesen", then "das Lesen" is Correct', () {
      expect(grade(lesen(), const TextAnswer('das Lesen')), isA<Correct>());
    });

    test('Given "lesen", then "die Lesen" is Wrong', () {
      expect(grade(lesen(), const TextAnswer('die Lesen')), isA<Wrong>());
    });
  });

  group('E25 animal family', () {
    AnimalFamilyExercise stute() =>
        grammar.animalFamily(
              card('noun-stute', const ProductionFacet()),
              noun('noun-stute'),
              ctx(),
            )!
            as AnimalFamilyExercise;
    const ownSlotRight = GridAnswer(['die Hengst', 'die Stute', 'der Fohlen']);

    test('Given the mare slot right and the others wrong, then Correct', () {
      expect(grade(stute(), ownSlotRight), isA<Correct>());
    });

    test('Given the mare slot right, then the other slots are still marked '
        'wrong', () {
      expect(grade(stute(), ownSlotRight).parts.map((p) => p.verdict), [
        PartVerdict.wrong,
        PartVerdict.correct,
        PartVerdict.wrong,
      ]);
    });

    test('Given the mare slot wrong, then Wrong', () {
      expect(
        grade(
          stute(),
          const GridAnswer(['der Hengst', 'das Stute', 'das Fohlen']),
        ),
        isA<Wrong>(),
      );
    });
  });

  group('E26 sentence builder', () {
    SentenceBuilderExercise park() =>
        grammar.sentenceBuilder(
              c.sentences.firstWhere((s) => s.id == 'sent-04'),
              ctx(),
            )!
            as SentenceBuilderExercise;

    Evaluation order(List<String> words) {
      final e = park();
      int at(String w) =>
          e.tiles.indexWhere((t) => t.toLowerCase() == w.toLowerCase());
      return grade(e, OrderAnswer([for (final w in words) at(w)]));
    }

    test('Given "Wir spielen im Park.", then the tiles are its words', () {
      expect(park().tiles.map((t) => t.toLowerCase()).toSet(), {
        'wir',
        'spielen',
        'im',
        'park',
      });
    });

    test('Given a listed V2 alternative, then Correct', () {
      expect(order(['im', 'Park', 'spielen', 'wir']), isA<Correct>());
    });

    test('Given the verb last, then Wrong', () {
      expect(order(['wir', 'im', 'Park', 'spielen']), isA<Wrong>());
    });

    group('regular-verb topic', () {
      List<Exercise> extras() => [
        for (final x in const ExtrasBuilder().topicSpecific(
          'verbs_regular',
          c,
          ctx(),
        ))
          (x as PracticeEntry).exercise,
      ];

      test('Given the regular-verb topic, then it has sentence builders', () {
        expect(extras().whereType<SentenceBuilderExercise>(), isNotEmpty);
      });

      test('Given a builder, then the translation of the same sentence '
          'follows it', () {
        final exercises = extras();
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
      });
    });
  });

  group('E27 translate', () {
    SentenceEntry liest() => c.sentences.firstWhere(
      (s) => s.verbId == 'verb-lesen' && !s.clozeOnly && s.de.contains('liest'),
    );
    TranslateSentenceExercise translate() => TranslateSentenceExercise(
      itemId: 'verb-lesen',
      card: null,
      sentence: liest(),
      verb: verb('verb-lesen'),
    );
    Evaluation lest() => grade(
      translate(),
      TextAnswer(liest().de.replaceFirst('liest', 'lest')),
    );

    test('Given the sentence, then Correct', () {
      expect(grade(translate(), TextAnswer(liest().de)), isA<Correct>());
    });

    test('Given "lest" for "liest", then Wrong, not a typo', () {
      expect(lest(), isA<Wrong>());
    });

    test('Given "lest" for "liest", then the stem change is named', () {
      expect(lest().reason, GradingText.verbStem('liest'));
    });
  });

  test('Given 12 sprint cards among others, then they run in chains of at '
      'most 10 back to back', () {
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
}
