import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/text/damerau_levenshtein.dart';
import 'package:stufe/core/text/normalize.dart';
import 'package:stufe/core/text/tokens.dart';
import 'package:stufe/features/content/domain/entities/banks.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/content/domain/entities/guide.dart';
import 'package:stufe/features/content/domain/services/conjugation.dart';
import 'package:stufe/features/content/domain/services/noun_morphology.dart';

import '../helpers/content_fixture.dart';

/// §8.4: the content integrity test. It catches source typos.
void main() {
  late Curriculum c;

  setUpAll(() async {
    c = await loadRealCurriculum();
  });

  void expectExists(String id, String where) {
    expect(c.contains(id), isTrue, reason: '$where references unknown "$id"');
  }

  group("Today's header (todaySurface) and topic nouns", () {
    test('Given todaySurface, then 7 weekdays and 12 months, each a noun', () {
      final surface = c.course.todaySurface!;
      expect(surface.weekdayItemIds, hasLength(7));
      expect(surface.monthItemIds, hasLength(12));
      for (final id in [...surface.weekdayItemIds, ...surface.monthItemIds]) {
        expect(c.item(id), isA<Noun>(), reason: 'todaySurface: $id');
      }
      expect(
        [for (final id in surface.weekdayItemIds) (c.item(id)! as Noun).lemma],
        [
          'Montag',
          'Dienstag',
          'Mittwoch',
          'Donnerstag',
          'Freitag',
          'Samstag',
          'Sonntag',
        ],
      );
    });

    test('Given the greetings, then every required item exists and the '
        'times are in order', () {
      for (final g in c.course.todaySurface!.greetings) {
        expect(g.fromMinute, lessThan(g.toMinute), reason: g.german);
        for (final id in g.requires) {
          expectExists(id, 'todaySurface greeting "${g.german}"');
        }
      }
    });

    test('Given every topic, then it names its new items (newNoun)', () {
      for (final t in c.topics) {
        expect(t.newNounOne, isNotNull, reason: t.id);
        expect(t.newNounOther, isNotNull, reason: t.id);
      }
    });
  });

  group('1. ids and references', () {
    test('Given the content, then every topic has at least one item', () {
      for (final topic in c.topics) {
        expect(
          c.itemsInTopic(topic.id),
          isNotEmpty,
          reason: 'topic ${topic.id} is empty',
        );
      }
    });

    test('Given every item, then its topic ids exist in course.json', () {
      final topics = c.topics.map((t) => t.id).toSet();
      for (final item in c.items) {
        if (item.isTransferOnly && item.topicIds.isEmpty) {
          continue;
        }
        for (final t in item.topicIds) {
          expect(topics, contains(t), reason: '${item.id} → topic $t');
        }
      }
    });

    test('Given every item, then all referenced ids exist', () {
      for (final item in c.items) {
        switch (item) {
          case Noun(:final ruleIds):
            for (final r in ruleIds) {
              expect(
                c.item(r),
                isA<GenderRule>(),
                reason: '${item.id} → rule $r',
              );
            }
          case GenderRule(:final exampleNounIds, :final exceptionNounIds):
            for (final n in [...exampleNounIds, ...exceptionNounIds]) {
              expect(c.item(n), isA<Noun>(), reason: '${item.id} → $n');
            }
          case SoundRule(:final confusableIds):
            for (final id in confusableIds) {
              expect(c.item(id), isA<SoundRule>(), reason: '${item.id} → $id');
            }
          case Letter(:final confusableIds):
            for (final id in confusableIds) {
              expect(c.item(id), isA<Letter>(), reason: '${item.id} → $id');
            }
          case MinimalPair(:final soundRuleId):
            expect(c.item(soundRuleId), isA<SoundRule>(), reason: item.id);
          case Phrase(:final pairId?):
            final pair = c.item(pairId);
            expect(pair, isA<Phrase>(), reason: '${item.id} → $pairId');
            expect((pair! as Phrase).pairId, item.id, reason: 'pair symmetry');
          case SequenceSet(:final orderedItemIds):
            for (final id in orderedItemIds) {
              expectExists(id, item.id);
            }
          default:
            break;
        }
      }
    });

    test('Given the banks, then all their references exist', () {
      for (final s in c.sentences) {
        if (s.verbId != null) {
          expect(c.item(s.verbId!), isA<Verb>(), reason: s.id);
          expect(s.person, isNotNull, reason: '${s.id} needs a person');
        }
        for (final n in s.nounIds) {
          expect(c.item(n), isA<Noun>(), reason: '${s.id} → $n');
        }
      }
      for (final e in c.errors) {
        for (final id in [?e.verbId, ?e.nounId, ?e.phraseId]) {
          expectExists(id, e.id);
        }
      }
      for (final s in c.pronounSwaps) {
        expect(c.item(s.pronounId), isA<PronounItem>(), reason: s.id);
        if (s.nounId != null) {
          expect(c.item(s.nounId!), isA<Noun>(), reason: s.id);
        }
      }
      for (final f in c.animalFamilies) {
        for (final id in [f.umbrellaId, ...f.memberIds]) {
          expect(c.item(id), isA<Noun>(), reason: '${f.id} → $id');
        }
      }
      for (final b in c.timeBands) {
        expect(c.item(b.itemId), isA<Noun>(), reason: 'time band ${b.itemId}');
      }
    });

    test('Given the guides, then each topic has one and its ids exist', () {
      for (final topic in c.topics) {
        expect(c.guideFor(topic.id), isNotNull, reason: topic.id);
      }
      for (final guide in c.guides) {
        for (final card in guide.cards) {
          switch (card) {
            case VerbTableCard(:final verbIds):
              for (final id in verbIds) {
                expect(c.item(id), isA<Verb>(), reason: '${guide.topicId}/$id');
              }
            case ReferenceCard(:final ids):
              for (final id in ids) {
                expectExists(id, 'guide ${guide.topicId}');
              }
            default:
              break;
          }
        }
      }
    });
  });

  group('2. nouns', () {
    test('Given every noun, then it has a gender unless plural-only', () {
      for (final n in c.itemsOfType<Noun>()) {
        if (n.number == NounNumber.pluralOnly) {
          expect(n.gender, isNull, reason: n.id);
        } else {
          expect(n.gender, isNotNull, reason: n.id);
        }
      }
    });

    test('Given every noun, then the lemma is capitalised', () {
      for (final n in c.itemsOfType<Noun>()) {
        expect(n.lemma[0], n.lemma[0].toUpperCase(), reason: n.id);
      }
    });

    test('Given a course noun, then plural is present iff number == both '
        'and the plural is practised', () {
      for (final n in c.itemsOfType<Noun>().where((n) => !n.isTransferOnly)) {
        final expectPlural = n.number == NounNumber.both && n.practisePlural;
        expect(n.plural != null, expectPlural, reason: n.id);
      }
    });

    test('Given a noun with a plural, then its pattern matches', () {
      for (final n in c.itemsOfType<Noun>()) {
        final plural = n.plural;
        if (plural == null) {
          expect(n.pluralPattern, PluralPattern.notApplicable, reason: n.id);
          continue;
        }
        expect(
          derivePluralPattern(n.lemma, plural),
          n.pluralPattern,
          reason: '${n.lemma} → $plural',
        );
      }
    });

    test(
      'Given two nouns, then no lemma is duplicated with the same gender',
      () {
        final seen = <String>{};
        for (final n in c.itemsOfType<Noun>()) {
          final key = '${n.gender}|${n.lemma}';
          expect(
            seen.add(key),
            isTrue,
            reason: 'duplicate ${n.article} ${n.lemma}',
          );
        }
      },
    );
  });

  group('3. verbs', () {
    test(
      'Given every verb, then its present table matches the rule engine',
      () {
        for (final v in c.itemsOfType<Verb>()) {
          if (v.group == VerbGroup.irregular) {
            continue;
          }
          final predicted = predictPresent(
            v.infinitive,
            v.group,
            overrides: v.overrides,
          );
          for (final p in Person.values) {
            expect(
              v.form(p),
              predicted[p],
              reason: '${v.infinitive} ${p.label}',
            );
          }
        }
      },
    );
  });

  group('4. cloze targets', () {
    test('Given an example sentence, then each cloze gap occurs in it', () {
      for (final item in c.items) {
        final examples = switch (item) {
          Noun(:final examples) => examples,
          Verb(:final examples) => examples,
          Word(:final examples) => examples,
          _ => const <ExampleSentence>[],
        };
        for (final e in examples) {
          for (final gap in e.clozeGaps) {
            expect(e.de, contains(gap), reason: '${item.id}: "$gap"');
          }
        }
      }
    });

    test('Given a noun cloze gap, then it names the noun itself', () {
      for (final n in c.itemsOfType<Noun>()) {
        for (final e in n.examples) {
          for (final gap in e.clozeGaps) {
            expect(gap, endsWith(n.lemma), reason: '${n.id}: "$gap"');
          }
        }
      }
    });

    test(
      'Given a sentence with a verb, then the sentence contains its form',
      () {
        for (final s in c.sentences.where((s) => s.verbId != null)) {
          final verb = c.itemOf<Verb>(s.verbId!)!;
          final tokens = tokenSpans(s.de).map((t) => t.text.toLowerCase());
          final forms = verb.accepted(s.person!).map((f) => f.toLowerCase());
          expect(
            tokens.any(forms.contains),
            isTrue,
            reason: '${s.id} "${s.de}" lacks ${verb.infinitive}/${s.person}',
          );
        }
      },
    );
  });

  group('5. minimal pairs', () {
    test(
      'Given every pair, then a != b and they are at most 2 edits apart',
      () {
        for (final p in c.itemsOfType<MinimalPair>()) {
          expect(p.a, isNot(p.b), reason: p.id);
          final d = damerauLevenshtein(p.a.toLowerCase(), p.b.toLowerCase());
          if (p.wideEdit) {
            expect(d, greaterThan(2), reason: '${p.id} needs no wideEdit');
          } else {
            expect(d, lessThanOrEqualTo(2), reason: '${p.id}: $d edits');
          }
        }
      },
    );
  });

  group('6. language', () {
    test('Given the content files, then no Cyrillic appears anywhere', () {
      final cyrillic = RegExp('[Ѐ-ӿ]');
      final files = Directory('assets/content')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'));
      for (final f in files) {
        expect(
          cyrillic.hasMatch(f.readAsStringSync()),
          isFalse,
          reason: f.path,
        );
      }
    });
  });

  group('7. gender rules', () {
    test('Given a noun with ruleIds, then its gender matches each rule '
        'unless it is a listed exception', () {
      for (final n in c.itemsOfType<Noun>()) {
        for (final r in n.ruleIds) {
          final rule = c.itemOf<GenderRule>(r)!;
          if (rule.gender == null) {
            continue;
          }
          if (rule.exceptionNounIds.contains(n.id)) {
            expect(n.gender, isNot(rule.gender), reason: '${n.id} in $r');
          } else {
            expect(n.gender, rule.gender, reason: '${n.id} vs $r');
            expect(rule.exampleNounIds, contains(n.id), reason: r);
          }
        }
      }
    });

    test('Given a rule, then its example and exception nouns point back', () {
      for (final rule in c.itemsOfType<GenderRule>()) {
        for (final id in [...rule.exampleNounIds, ...rule.exceptionNounIds]) {
          expect(c.itemOf<Noun>(id)!.ruleIds, contains(rule.id), reason: id);
        }
      }
    });
  });

  group('extra checks', () {
    test('Given the error bank, then each wrong token is a word of its '
        'sentence and the fix differs', () {
      for (final e in c.errors) {
        if (e.correct) {
          expect(e.wrongToken, isNull, reason: e.id);
          continue;
        }
        expect(findToken(e.sentence, e.wrongToken!), isNotNull, reason: e.id);
        expect(e.fix, isNot(e.wrongToken), reason: e.id);
      }
    });

    test('Given a pronoun swap, then the sentence starts with its subject', () {
      for (final s in c.pronounSwaps) {
        expect(s.sentence.startsWith(s.subject), isTrue, reason: s.id);
      }
    });

    test(
      'Given the builder sentences, then they are #4, #19, #45, #46, #47',
      () {
        expect(c.sentences.where((s) => s.builder).map((s) => s.id), [
          'sent-04',
          'sent-19',
          'sent-45',
          'sent-46',
          'sent-47',
        ]);
      },
    );

    test('Given two production items with the same English, then they '
        'share the German answer', () {
      final byEnglish = <String, Set<String>>{};
      for (final item in c.schedulableItems) {
        final german = switch (item) {
          Noun(:final withArticle, :final genderOnly) =>
            genderOnly ? null : withArticle,
          Verb(:final infinitive) => infinitive,
          Word(:final german) => german,
          Phrase(:final german) => german,
          Chunk(:final german) => german,
          PronounItem(:final pronoun) => pronoun,
          _ => null,
        };
        if (german == null) {
          continue;
        }
        (byEnglish[normalizeBasic(item.english).toLowerCase()] ??= {}).add(
          german,
        );
      }
      final clashes = {
        for (final e in byEnglish.entries)
          if (e.value.length > 1) e.key: e.value,
      };
      expect(clashes, isEmpty);
    });

    test('Given every guide, then it has 3–8 cards, a try-first card first '
        'and a practise card last, each ≤ 90 words', () {
      for (final g in c.guides) {
        expect(g.cards.length, inInclusiveRange(3, 8), reason: g.topicId);
        expect(g.cards.first, isA<TryFirstCard>(), reason: g.topicId);
        expect(g.cards.last, isA<PractiseCard>(), reason: g.topicId);
        for (final card in g.cards) {
          final text = switch (card) {
            TryFirstCard(:final prompt, :final explanation) =>
              '$prompt $explanation',
            TextCard(:final body) => body,
            ReferenceCard(:final body) => body ?? '',
            VerbTableCard(:final body, :final note) =>
              '${body ?? ''} ${note ?? ''}',
            TableCard(:final note) => note ?? '',
            PractiseCard() => '',
          };
          final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
          expect(
            words.length,
            lessThanOrEqualTo(90),
            reason: '${g.topicId}: $text',
          );
        }
      }
    });

    test('Given a try-first card, then its answer index is valid', () {
      for (final g in c.guides) {
        for (final card in g.cards.whereType<TryFirstCard>()) {
          expect(card.answer, inInclusiveRange(0, card.options.length - 1));
        }
      }
    });

    test('Given a sound rule example, then it has a highlight', () {
      for (final r in c.itemsOfType<SoundRule>()) {
        expect(r.examples, isNotEmpty, reason: r.id);
        for (final e in r.examples) {
          expect(e.highlight, isNotEmpty, reason: '${r.id}: ${e.text}');
        }
      }
    });

    test('Given the time bands, then every hour maps to exactly one band', () {
      for (var h = 0; h < 24; h++) {
        expect(
          c.timeBands.where((b) => b.contains(h)).length,
          1,
          reason: 'hour $h',
        );
      }
    });
  });

  group('8. accusative', () {
    test('Given every accusative sentence, then its gap is the object form '
        'of its noun, right before the noun, or its pronoun\'s object form, '
        'once; and its verb form is right', () {
      expect(c.caseSentences, hasLength(greaterThanOrEqualTo(30)));
      for (final s in c.caseSentences) {
        final words = [for (final t in tokenSpans(s.de)) t.text];
        if (s.verbId != null) {
          final verb = c.itemOf<Verb>(s.verbId!);
          expect(verb, isNotNull, reason: '${s.id} → ${s.verbId}');
          final lower = {for (final w in words) w.toLowerCase()};
          expect(
            verb!.accepted(s.person!).any(lower.contains),
            isTrue,
            reason: '${s.id}: no ${s.person!.name} form of ${verb.infinitive}',
          );
        }
        if (s.pronounId != null) {
          expect(s.nounId, isNull, reason: s.id);
          final p = c.itemOf<PronounItem>(s.pronounId!);
          expect(p, isNotNull, reason: '${s.id} → ${s.pronounId}');
          expect(s.gap, p!.accusative, reason: s.id);
          expect(words.where((w) => w == s.gap), hasLength(1), reason: s.id);
          continue;
        }
        final noun = c.itemOf<Noun>(s.nounId!);
        expect(noun, isNotNull, reason: '${s.id} → ${s.nounId}');
        expect(noun!.isTransferOnly || noun.genderOnly, isFalse, reason: s.id);
        final kind = s.kind;
        expect(kind, isNotNull, reason: '${s.id}: "${s.gap}" is no article');
        expect(s.gap, kind!.accusative(noun.gender), reason: s.id);
        expect(s.de, contains('${s.gap} ${noun.lemma}'), reason: s.id);
      }
    });

    test('Given the pronouns, then each has its object form and two '
        'sentences', () {
      for (final p in c.itemsOfType<PronounItem>()) {
        expect(p.accusative, isNotNull, reason: p.id);
        expect(c.caseSentencesFor(p.id), hasLength(2), reason: p.id);
      }
    });

    test('Given the accusative nouns and pronouns, then they are exactly the '
        'topic\'s items, and no weak noun (den Jungen, den Studenten) is among '
        'them', () {
      final inTopic = {for (final i in c.itemsInTopic(accusativeTopicId)) i.id};
      expect(inTopic, c.accusativeItemIds);
      final weakEnding = RegExp(r'(e|ant|ent|ist|at|oge)$');
      for (final id in c.accusativeItemIds) {
        final n = c.itemOf<Noun>(id);
        if (n != null && n.gender == Gender.masculine) {
          // Weak nouns end like this and add -(e)n in the plural too:
          // der Junge → die Jungen. Der Tee (Tees), der Käse are fine.
          final weak =
              weakEnding.hasMatch(n.lemma) &&
              {'${n.lemma}n', '${n.lemma}en'}.contains(n.plural);
          expect(weak, isFalse, reason: id);
          expect([
            'Herr',
            'Nachbar',
            'Mensch',
            'Bär',
          ], isNot(contains(n.lemma)));
        }
      }
    });

    test('Given the noun sentences, then most objects are masculine and at '
        'least a quarter are traps that do not change', () {
      final nouns = c.caseSentences.where((s) => s.nounId != null).toList();
      final masculine = nouns
          .where((s) => c.itemOf<Noun>(s.nounId!)!.gender == Gender.masculine)
          .length;
      final traps = nouns.length - masculine;
      expect(masculine, greaterThan(nouns.length ~/ 2));
      expect(traps * 4, greaterThanOrEqualTo(nouns.length));
    });

    test('Given an accusative error entry, then it belongs to an accusative '
        'noun and its fix is an article', () {
      final entries = c.errors
          .where((e) => e.grammar == ErrorGrammar.accusative)
          .toList();
      expect(entries, hasLength(greaterThanOrEqualTo(8)));
      for (final e in entries) {
        expect(c.accusativeItemIds, contains(e.nounId), reason: e.id);
        if (!e.correct) {
          expect(ArticleKind.ofForm(e.fix!), isNotNull, reason: e.id);
        }
      }
    });
  });

  group('9. Perfekt', () {
    test(
      'Given the Perfekt topic, then it holds exactly the verbs with '
      'principal parts, each with haben or sein and a one-word Partizip II',
      () {
        final withParts = {
          for (final v in c.itemsOfType<Verb>())
            if (v.principalParts != null && !v.isTransferOnly && !v.meaningOnly)
              v.id,
        };
        final inTopic = {for (final i in c.itemsInTopic(perfektTopicId)) i.id};
        expect(inTopic, withParts);
        for (final id in withParts) {
          final p = c.itemOf<Verb>(id)!.principalParts!;
          expect(['haben', 'sein'], contains(p.auxiliary), reason: id);
          expect(
            p.partizip2,
            matches(RegExp(r'^[a-zäöüß]+(t|en)$')),
            reason: id,
          );
        }
      },
    );

    test('Given a Perfekt error entry, then the corrected sentence has its '
        'verb\'s auxiliary for its person and its Partizip II', () {
      final haben = c.itemOf<Verb>('verb-haben')!;
      final sein = c.itemOf<Verb>('verb-sein')!;
      final entries = c.errors
          .where((e) => e.grammar == ErrorGrammar.perfekt)
          .toList();
      expect(entries, hasLength(greaterThanOrEqualTo(8)));
      for (final e in entries) {
        final verb = c.itemOf<Verb>(e.verbId!)!;
        final parts = verb.principalParts!;
        final aux = (parts.auxiliary == 'sein' ? sein : haben).form(e.person!);
        final words = {
          for (final t in tokenSpans(e.corrected)) t.text.toLowerCase(),
        };
        expect(words, contains(aux), reason: e.id);
        expect(words, contains(parts.partizip2), reason: e.id);
      }
    });
  });
}
