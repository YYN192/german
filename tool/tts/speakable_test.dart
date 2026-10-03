// Throwaway research script (not part of the app): lists every German
// string Stufe can hand to the speech seam, tagged by kind.
//
// Run from the repo root:
//   flutter test build/tts_research/enumerate/speakable_test.dart
// Writes build/tts_research/enumerate/speakable.json and prints counts.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/content/domain/entities/guide.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/entities/session_entry.dart';
import 'package:stufe/features/practice/domain/generators/exercise_factory.dart';
import 'package:stufe/features/practice/domain/generators/gen_context.dart';
import 'package:stufe/features/practice/domain/services/exercise_picker.dart';
import 'package:stufe/features/practice/domain/services/extras_builder.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/services/facet_unlocker.dart';

import '../../../test/helpers/content_fixture.dart';

/// key = NFC-ish normalised text (trimmed, single spaces).
final _out = <String, Map<String, Object>>{};
final english = <String>[];

String _norm(String s) => s.trim().replaceAll(RegExp(r'\s+'), ' ');

/// [voices]: true when the call site rotates voices (speakVaried).
/// [slow]: true when the call site offers a slow variant.
void add(
  String? text,
  String kind, {
  bool varied = false,
  bool slow = false,
  bool spelled = false,
}) {
  if (text == null) return;
  final t = _norm(text);
  if (t.isEmpty) return;
  final e = _out.putIfAbsent(
    t,
    () => {
      'text': t,
      'kinds': <String>{},
      'varied': false,
      'slow': false,
      'spelled': false,
    },
  );
  (e['kinds']! as Set<String>).add(kind);
  if (varied) e['varied'] = true;
  if (slow) e['slow'] = true;
  if (spelled) e['spelled'] = true;
}

void collectExercise(Exercise e) {
  // Prompt audio (auto-play) and the feedback panel (speak + slow variant).
  add(e.promptAudio, 'prompt-audio');
  add(e.feedback.speak, 'feedback', slow: true);
  add(e.feedback.example?.de, 'example-sentence');
  switch (e) {
    case DictationExercise(:final text, :final sentence):
      add(text, sentence ? 'dictation-sentence' : 'dictation-word', slow: true);
    case SpellingDictationExercise(:final letterNames):
      for (final n in letterNames) {
        add(n, 'letter-name', spelled: true);
      }
    case LetterNameExercise(:final letter, :final options):
      add(letter.spokenName, 'letter-name');
      for (final o in options) {
        add(o.spokenName, 'letter-name');
      }
    case SoundRuleExercise(:final word, :final options):
      add(word.text, 'sound-rule-word');
      for (final o in options) {
        add(o.exampleWord, 'sound-rule-word');
      }
    case VowelLengthExercise(:final word):
      add(word.text, 'sound-rule-word');
    case MinimalPairExercise(:final pair):
      add(pair.a, 'minimal-pair-word', varied: true);
      add(pair.b, 'minimal-pair-word', varied: true);
    case SayItExercise(:final accepted):
      add(accepted.first, 'say-it-model');
    case TypedProductionExercise(:final accepted):
      add(e.feedback.speak ?? accepted.first, 'say-it-model');
    case WhoCouldItBeExercise(:final context):
      add(context?.sentence, 'subject-context-sentence');
    case RegisterExercise(:final from):
      add(from?.german, 'phrase');
    default:
      break;
  }
}

void main() {
  test('enumerate speakable strings', () async {
    final cur = await loadRealCurriculum();
    final factory = ExerciseFactory(ExercisePicker(cur));

    // ---- Static walk: intro cards, word pages, guides, tables. ----
    for (final item in cur.items) {
      // GenderRule / SequenceSet "spoken" is their English title: the app
      // speaks it today (word page, SequenceSet intro), which is a bug, not
      // German audio to pre-render. Listed separately.
      if (item is GenderRule || item is SequenceSet) {
        english.add(item.spoken);
        continue;
      }
      add(item.spoken, 'intro/word-page', slow: true);
      switch (item) {
        case Noun(:final examples):
          for (final x in examples) {
            add(x.de, 'example-sentence');
          }
        case final Verb v:
          add(v.infinitive, 'verb-infinitive');
          for (final x in v.examples) {
            add(x.de, 'example-sentence');
          }
          if (!v.meaningOnly) {
            for (final p in Person.values) {
              add('${p.shortPronoun} ${v.form(p)}', 'conjugation-cell');
              // E17 "who could it be": the bare form is spoken.
              if (!v.isTransferOnly) add(v.form(p), 'verb-form-bare');
            }
          }
        case Word(:final examples):
          for (final x in examples) {
            add(x.de, 'example-sentence');
          }
        case Letter(:final spokenName):
          add(spokenName, 'letter-name');
        case SoundRule(:final examples):
          for (final w in examples) {
            add(w.text, 'sound-rule-word');
          }
        case MinimalPair(:final a, :final b):
          add(a, 'minimal-pair-word', varied: true);
          add(b, 'minimal-pair-word', varied: true);
        case Phrase(:final german):
          add(german, 'phrase');
        case Chunk(:final german):
          add(german, 'chunk');
        case PronounItem(:final pronoun):
          add(pronoun, 'pronoun');
        default:
          break;
      }
    }
    for (final g in cur.guides) {
      for (final c in g.cards) {
        switch (c) {
          case TryFirstCard(:final audio, :final revealAudio):
            add(audio, 'guide-audio');
            add(revealAudio, 'guide-audio');
          case TextCard(:final examples):
            for (final x in examples) {
              add(x.de, 'example-sentence');
            }
          case TableCard(:final rows, :final audioColumns):
            for (final r in rows) {
              for (final (i, cell) in r.indexed) {
                if (audioColumns.contains(i)) add(cell, 'guide-table-cell');
              }
            }
          default:
            break;
        }
      }
    }
    for (final s in cur.sentences) {
      add(s.de, 'sentence-bank', slow: true);
    }
    for (final c in cur.subjectContexts) {
      add(c.sentence, 'subject-context-sentence');
    }
    add('Guten Tag!', 'settings-preview');

    // ---- Dynamic walk: every generator, every facet, many seeds. ----
    final now = DateTime(2026, 10);
    final picker = ExercisePicker(cur);
    const unlocker = FacetUnlocker();
    var built = 0;
    for (final item in cur.items) {
      final facets = unlocker.allFacets(item);
      for (final facet in facets) {
        for (final state in CardState.values) {
          for (final (stab, reps) in [
            (0.5, 0),
            (3.0, 3),
            (40.0, 10),
            (400.0, 30),
          ]) {
            final card = StudyCard(
              itemId: item.id,
              facet: facet,
              state: state,
              due: now,
              createdAt: now,
              stability: stab,
              reps: reps,
              lastReview: now.subtract(const Duration(days: 3)),
            );
            for (final plan in picker.candidates(card, item)) {
              for (var seed = 0; seed < 64; seed++) {
                final ctx = GenContext(
                  curriculum: cur,
                  rng: Rng(seed),
                  hour: (seed * 5) % 24,
                  seenItemIds: {for (final i in cur.items) i.id},
                );
                try {
                  final e = factory.build(plan, card, item, ctx);
                  if (e != null) {
                    built++;
                    collectExercise(e);
                  }
                } on Object {
                  // Unsupported combination for this item; skip.
                }
              }
            }
          }
        }
      }
    }
    // Topic extras (sentence builders, transfer items).
    const extras = ExtrasBuilder();
    for (final topic in cur.topics) {
      for (var seed = 0; seed < 30; seed++) {
        final ctx = GenContext(curriculum: cur, rng: Rng(seed));
        for (final entry in extras.topicSpecific(topic.id, cur, ctx)) {
          if (entry is PracticeEntry) collectExercise(entry.exercise);
        }
      }
    }

    final list =
        _out.values
            .map(
              (e) => {
                ...e,
                'kinds': (e['kinds']! as Set<String>).toList()..sort(),
              },
            )
            .toList()
          ..sort(
            (a, b) => (a['text']! as String).compareTo(b['text']! as String),
          );
    File('build/tts_research/enumerate/speakable.json')
        .writeAsStringSync(const JsonEncoder.withIndent(' ').convert(list));
    File('build/tts_research/enumerate/english_spoken_by_german_tts.txt')
        .writeAsStringSync(english.join('\n'));
    final chars = list.fold<int>(
      0,
      (s, e) => s + (e['text']! as String).length,
    );
    // ignore: avoid_print
    print(
      'exercises built: $built; distinct strings: ${list.length}; chars: $chars',
    );
  }, timeout: const Timeout(Duration(minutes: 30)));
}
