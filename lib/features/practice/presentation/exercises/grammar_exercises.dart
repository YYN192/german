// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';

import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/theme/stufe_type.dart';
import 'package:stufe/core/widgets/markup_text.dart';
import 'package:stufe/core/widgets/umlaut_key_row.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/content/presentation/widgets/verb_form_text.dart';
import 'package:stufe/features/practice/domain/entities/answer.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/presentation/exercises/common.dart';
import 'package:stufe/features/practice/presentation/exercises/vocabulary_exercises.dart';
import 'package:stufe/features/speech/presentation/widgets/speaker_button.dart';

/// Several labelled text fields that share one German key row (E13, E24).
/// Enter moves to the next field; Enter on the last one checks.
class MultiFieldAnswer extends StatefulWidget {
  const MultiFieldAnswer({
    required this.labels,
    required this.onCheck,
    required this.revealed,
    this.labelWidth = 104,
    this.germanLabels = true,
    super.key,
  });

  final List<String> labels;
  final void Function(List<String> cells) onCheck;
  final bool revealed;
  final double labelWidth;
  final bool germanLabels;

  @override
  State<MultiFieldAnswer> createState() => _MultiFieldAnswerState();
}

class _MultiFieldAnswerState extends State<MultiFieldAnswer> {
  late final _controllers = [
    for (final _ in widget.labels) TextEditingController(),
  ];
  late final _focus = [for (final _ in widget.labels) FocusNode()];
  int _active = 0;

  @override
  void initState() {
    super.initState();
    for (final (i, f) in _focus.indexed) {
      f.addListener(() {
        if (f.hasFocus && _active != i) {
          setState(() => _active = i);
        }
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focus) {
      f.dispose();
    }
    super.dispose();
  }

  void _check() {
    if (_controllers.every((c) => c.text.trim().isEmpty)) {
      _focus.first.requestFocus();
      return;
    }
    widget.onCheck([for (final c in _controllers) c.text]);
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final last = widget.labels.length - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, label) in widget.labels.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: StufeTokens.sm),
            child: Row(
              children: [
                if (widget.labelWidth > 0)
                  // The field below carries this label for TalkBack.
                  ExcludeSemantics(
                    child: SizedBox(
                      width: widget.labelWidth,
                      child: widget.germanLabels
                          ? GermanText(label, role: GermanRole.lemma)
                          : Text(label, style: tt.titleMedium),
                    ),
                  ),
                Expanded(
                  child: Semantics(
                    attributedLabel: widget.labelWidth == 0
                        ? null
                        : mixedLabel([widget.germanLabels ? De(label) : label]),
                    child: TextField(
                      controller: _controllers[i],
                      focusNode: _focus[i],
                      autofocus: i == 0,
                      readOnly: widget.revealed,
                      autocorrect: false,
                      enableSuggestions: false,
                      textInputAction: i == last
                          ? TextInputAction.done
                          : TextInputAction.next,
                      onSubmitted: (_) =>
                          i == last ? _check() : _focus[i + 1].requestFocus(),
                      style: context.stufeText.body,
                      decoration: InputDecoration(
                        isDense: true,
                        labelText: widget.labelWidth > 0 ? null : label,
                        hintText: widget.labelWidth > 0 ? '…' : null,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (!widget.revealed) ...[
          const SizedBox(height: StufeTokens.xs),
          UmlautKeyRow(
            controller: _controllers[_active],
            focusNode: _focus[_active],
          ),
          const SizedBox(height: StufeTokens.sm),
          FilledButton(onPressed: _check, child: const Text(S.check)),
        ],
      ],
    );
  }
}

/// A subtitle line in the muted ink colour.
class _Muted extends StatelessWidget {
  const _Muted(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: StufeTokens.xs),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: context.tokens.inkMuted),
    ),
  );
}

/// E06: the noun with its suffix highlighted → der · die · das.
class GenderRuleView extends ExerciseWidget {
  const GenderRuleView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final GenderRuleExercise exercise;

  @override
  State<GenderRuleView> createState() => _GenderRuleViewState();
}

class _GenderRuleViewState extends State<GenderRuleView> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final t = context.tokens;
    final lemma = e.noun.lemma;
    final start = e.suffixStart;
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Instruction('Which article? Think of the rule.'),
          Semantics(
            attributedLabel: start == null
                ? mixedLabel([De(lemma)])
                : highlightLabel(lemma, lemma.substring(start)),
            excludeSemantics: true,
            child: Text.rich(
              TextSpan(
                style: germanStyle(context, GermanRole.hero),
                children: [
                  TextSpan(
                    text: start == null ? lemma : lemma.substring(0, start),
                  ),
                  if (start != null)
                    TextSpan(
                      text: lemma.substring(start),
                      style: TextStyle(
                        color: t.ending,
                        backgroundColor: t.endingTint,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              locale: const Locale('de'),
              textAlign: TextAlign.center,
              textScaler: MediaQuery.textScalerOf(context)
                  .clamp(maxScaleFactor: 1.3),
            ),
          ),
          _Muted(e.noun.english),
          if (e.noun.isTransferOnly)
            const Padding(
              padding: EdgeInsets.only(top: StufeTokens.sm),
              child: Center(
                child: Chip(
                  avatar: Icon(Icons.explore_outlined, size: 18),
                  label: Text('New word: use the rule'),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ),
        ],
      ),
      bottom: Row(
        children: [
          for (final (i, g) in Gender.values.indexed)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ArticleButton(
                  gender: g,
                  state: choiceStateFor(
                    i,
                    picked: _picked,
                    correct: e.correctIndex,
                    revealed: widget.revealed,
                  ),
                  onTap: widget.revealed
                      ? null
                      : () {
                          setState(() => _picked = i);
                          widget.onSubmit(ChoiceAnswer(i));
                        },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// E13: type all six forms; afterwards the table shows the coloured
/// endings.
class ConjugationGridView extends ExerciseWidget {
  const ConjugationGridView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final ConjugationGridExercise exercise;

  @override
  State<ConjugationGridView> createState() => _ConjugationGridViewState();
}

class _ConjugationGridViewState extends State<ConjugationGridView> {
  @override
  Widget build(BuildContext context) {
    final v = widget.exercise.verb;
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Instruction('Conjugate in the present tense'),
          GermanText(
            v.infinitive,
            textAlign: TextAlign.center,
            role: GermanRole.word,
          ),
          _Muted(v.english),
          const SizedBox(height: StufeTokens.lg),
          MultiFieldAnswer(
            labels: [for (final p in Person.values) p.label],
            revealed: widget.revealed,
            onCheck: (cells) => widget.onSubmit(GridAnswer(cells)),
          ),
          if (widget.revealed) ...[
            const SizedBox(height: StufeTokens.md),
            ConjugationTable(verb: v),
          ],
        ],
      ),
    );
  }
}

/// E14: `du + lesen` → type the form.
class QuickConjugateView extends ExerciseWidget {
  const QuickConjugateView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final QuickConjugateExercise exercise;

  @override
  State<QuickConjugateView> createState() => _QuickConjugateViewState();
}

class _QuickConjugateViewState extends State<QuickConjugateView> {
  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Instruction('Type the verb form'),
          GermanText(
            '${e.person.label} + ${e.verb.infinitive}',
            textAlign: TextAlign.center,
            role: GermanRole.word,
          ),
          _Muted(e.verb.english),
          if (widget.revealed) ...[
            const SizedBox(height: StufeTokens.lg),
            Center(
              child: VerbFormText(
                verb: e.verb,
                person: e.person,
                style: context.stufeText.word,
              ),
            ),
          ],
        ],
      ),
      bottom: widget.revealed
          ? null
          : TypedAnswerBar(
              label: 'Verb form (pronoun optional)',
              onCheck: (text, hints) =>
                  widget.onSubmit(TextAnswer(text, hintsUsed: hints)),
            ),
    );
  }
}

/// E15: pick the pattern first, then type the one form it changes.
class VerbGroupSortView extends ExerciseWidget {
  const VerbGroupSortView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final VerbGroupSortExercise exercise;

  @override
  State<VerbGroupSortView> createState() => _VerbGroupSortViewState();
}

class _VerbGroupSortViewState extends State<VerbGroupSortView> {
  int? _group;

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final tt = Theme.of(context).textTheme;
    final picked = _group;
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Instruction(
            picked == null
                ? 'Which pattern does this verb follow?'
                : 'Now the form this pattern changes',
          ),
          GermanText(
            e.verb.infinitive,
            textAlign: TextAlign.center,
            role: GermanRole.word,
          ),
          _Muted(e.verb.english),
          const SizedBox(height: StufeTokens.lg),
          for (final (i, g) in VerbGroupSortExercise.groups.indexed)
            ChoiceButton(
              state: picked == null
                  ? ChoiceState.idle
                  : choiceStateFor(
                      i,
                      picked: picked,
                      correct: e.correctGroup,
                      revealed: true,
                    ),
              onTap: picked == null ? () => setState(() => _group = i) : null,
              child: Text(g.label, style: tt.bodyLarge),
            ),
          if (picked != null) ...[
            const SizedBox(height: StufeTokens.sm),
            GermanText(
              '${e.person.label} + ${e.verb.infinitive}',
              textAlign: TextAlign.center,
              role: GermanRole.lemma,
            ),
          ],
          if (widget.revealed) ...[
            const SizedBox(height: StufeTokens.md),
            Center(
              child: VerbFormText(
                verb: e.verb,
                person: e.person,
                style: context.stufeText.word,
              ),
            ),
          ],
        ],
      ),
      bottom: picked == null || widget.revealed
          ? null
          : TypedAnswerBar(
              label: 'Verb form',
              onCheck: (text, _) => widget.onSubmit(
                GroupSortAnswer(groupIndex: picked, form: text),
              ),
            ),
    );
  }
}

/// E16: tap the wrong word (or "All correct"), then type the fix.
class SpotErrorView extends ExerciseWidget {
  const SpotErrorView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final SpotErrorExercise exercise;

  @override
  State<SpotErrorView> createState() => _SpotErrorViewState();
}

class _SpotErrorViewState extends State<SpotErrorView> {
  int? _token;
  bool _allCorrect = false;

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final t = context.tokens;
    final wrong = e.wrongIndex;
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Instruction(
            _token == null
                ? 'Tap the wrong word, or “All correct”'
                : 'Type the correct word',
          ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: StufeTokens.sm,
            runSpacing: StufeTokens.sm,
            children: [
              for (final (i, w) in e.tokens.indexed)
                ChoiceChip(
                  label: GermanText(w, role: GermanRole.lemma),
                  selected: _token == i,
                  showCheckmark: false,
                  side: widget.revealed && i == wrong
                      ? BorderSide(color: t.wrong, width: 2)
                      : null,
                  onSelected: widget.revealed || _allCorrect
                      ? null
                      : (_) => setState(() => _token = _token == i ? null : i),
                ),
            ],
          ),
          if (widget.revealed && wrong != null) ...[
            const SizedBox(height: StufeTokens.md),
            GermanText(
              e.entry.corrected,
              textAlign: TextAlign.center,
              role: GermanRole.lemma,
              style: TextStyle(color: t.correct),
            ),
          ],
          const SizedBox(height: StufeTokens.lg),
          if (_token == null)
            OutlinedButton.icon(
              icon: const Icon(Icons.done_all),
              label: const Text('All correct'),
              onPressed: widget.revealed
                  ? null
                  : () {
                      setState(() => _allCorrect = true);
                      widget.onSubmit(const SpotErrorAnswer());
                    },
            ),
        ],
      ),
      bottom: _token == null || widget.revealed
          ? null
          : TypedAnswerBar(
              key: ValueKey(_token),
              label: 'Fix “${e.tokens[_token!]}”',
              onCheck: (text, _) => widget.onSubmit(
                SpotErrorAnswer(tokenIndex: _token, correction: text),
              ),
            ),
    );
  }
}

/// E17: the subject is highlighted → type the pronoun that replaces it.
class PronounSwapView extends ExerciseWidget {
  const PronounSwapView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final PronounSwapExercise exercise;

  @override
  State<PronounSwapView> createState() => _PronounSwapViewState();
}

class _PronounSwapViewState extends State<PronounSwapView> {
  @override
  Widget build(BuildContext context) {
    final s = widget.exercise.swap;
    final t = context.tokens;
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Instruction('Replace the highlighted subject with a pronoun'),
          Semantics(
            attributedLabel: highlightLabel(
              '${s.subject} ${s.rest}',
              s.subject,
            ),
            excludeSemantics: true,
            child: Text.rich(
              TextSpan(
                style: germanStyle(context, GermanRole.lemma),
                children: [
                  TextSpan(
                    text: s.subject,
                    style: TextStyle(
                      color: t.ending,
                      backgroundColor: t.endingTint,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextSpan(text: ' ${s.rest}'),
                ],
              ),
              locale: const Locale('de'),
            ),
          ),
          const SizedBox(height: StufeTokens.md),
          Semantics(
            attributedLabel: widget.revealed
                ? mixedLabel([De('${s.answer} ${s.rest}')])
                : gapLabel('', s.rest),
            excludeSemantics: true,
            child: GermanText(
              widget.revealed ? '${s.answer} ${s.rest}' : '_____ ${s.rest}',
              role: GermanRole.lemma,
              style: TextStyle(color: widget.revealed ? t.correct : t.inkMuted),
            ),
          ),
        ],
      ),
      bottom: widget.revealed
          ? null
          : TypedAnswerBar(
              label: 'Pronoun',
              onCheck: (text, hints) =>
                  widget.onSubmit(TextAnswer(text, hintsUsed: hints)),
            ),
    );
  }
}

/// E18: select every subject that fits the form; or, in context, which
/// *sie* is meant.
class WhoCouldItBeView extends ExerciseWidget {
  const WhoCouldItBeView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final WhoCouldItBeExercise exercise;

  @override
  State<WhoCouldItBeView> createState() => _WhoCouldItBeViewState();
}

class _WhoCouldItBeViewState extends State<WhoCouldItBeView> {
  final _selected = <int>{};
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    return e.isContext ? _context(context, e) : _subjects(context, e);
  }

  Widget _context(BuildContext context, WhoCouldItBeExercise e) {
    final tt = Theme.of(context).textTheme;
    final c = e.context!;
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Instruction('Who is “sie / Sie” here?'),
          Center(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: StufeTokens.sm,
              children: [
                GermanText(
                  c.sentence,
                  textAlign: TextAlign.center,
                  role: GermanRole.lemma,
                ),
                SpeakerButton(c.sentence),
              ],
            ),
          ),
          _Muted(c.context),
        ],
      ),
      choices: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, m) in WhoCouldItBeExercise.meanings.indexed)
            ChoiceButton(
              state: choiceStateFor(
                i,
                picked: _picked,
                correct: e.correctMeaning,
                revealed: widget.revealed,
              ),
              onTap: widget.revealed
                  ? null
                  : () {
                      setState(() => _picked = i);
                      widget.onSubmit(ChoiceAnswer(i));
                    },
              child: Text(m, style: tt.bodyLarge),
            ),
        ],
      ),
    );
  }

  Widget _subjects(BuildContext context, WhoCouldItBeExercise e) {
    final t = context.tokens;
    final correct = e.correctSubjects;
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Instruction('Who could it be? Select every subject that fits.'),
          GermanText(
            e.form!,
            textAlign: TextAlign.center,
            role: GermanRole.hero,
          ),
          _Muted(e.verb!.infinitive),
          const SizedBox(height: StufeTokens.lg),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: StufeTokens.sm,
            runSpacing: StufeTokens.sm,
            children: [
              for (final s in Subject.values)
                FilterChip(
                  label: GermanText(s.label, role: GermanRole.lemma),
                  selected: _selected.contains(s.index),
                  side: widget.revealed && correct.contains(s.index)
                      ? BorderSide(color: t.correct, width: 2)
                      : widget.revealed && _selected.contains(s.index)
                      ? BorderSide(color: t.wrong, width: 2)
                      : null,
                  onSelected: widget.revealed
                      ? null
                      : (on) => setState(
                          () => on
                              ? _selected.add(s.index)
                              : _selected.remove(s.index),
                        ),
                ),
            ],
          ),
        ],
      ),
      bottom: widget.revealed
          ? null
          : FilledButton(
              onPressed: _selected.isEmpty
                  ? null
                  : () => widget.onSubmit(MultiChoiceAnswer({..._selected})),
              child: const Text(S.check),
            ),
    );
  }
}

/// E19: a situation → du / ihr / Sie; or rewrite a phrase in the other
/// register.
class RegisterView extends ExerciseWidget {
  const RegisterView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final RegisterExercise exercise;

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final tt = Theme.of(context).textTheme;
    if (e.isSituation) {
      return ExerciseLayout(
        prompt: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Instruction('How do you address them?'),
            Text(e.situation!.situation, style: tt.headlineSmall),
          ],
        ),
        bottom: Row(
          children: [
            for (final (i, o) in RegisterExercise.addressOptions.indexed)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceButton(
                    state: choiceStateFor(
                      i,
                      picked: _picked,
                      correct: e.correctIndex,
                      revealed: widget.revealed,
                    ),
                    onTap: widget.revealed
                        ? null
                        : () {
                            setState(() => _picked = i);
                            widget.onSubmit(ChoiceAnswer(i));
                          },
                    child: GermanText(o, role: GermanRole.lemma),
                  ),
                ),
              ),
          ],
        ),
      );
    }
    final formal = e.to!.register == Register.formal;
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Instruction(formal ? 'Say it formally (Sie)' : 'Say it informally'),
          Center(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: StufeTokens.sm,
              children: [
                GermanText(
                  e.from!.german,
                  textAlign: TextAlign.center,
                  role: GermanRole.lemma,
                ),
                SpeakerButton(e.from!.german),
              ],
            ),
          ),
          _Muted(e.from!.english),
        ],
      ),
      bottom: widget.revealed
          ? null
          : TypedAnswerBar(
              onCheck: (text, hints) =>
                  widget.onSubmit(TextAnswer(text, hintsUsed: hints)),
            ),
    );
  }
}

/// E28: the article of a direct object, picked or typed into the gap.
class AccusativeView extends ExerciseWidget {
  const AccusativeView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  /// Either E28 exercise: a noun's article or a pronoun.
  final AccusativeGap exercise;

  @override
  State<AccusativeView> createState() => _AccusativeViewState();
}

class _AccusativeViewState extends State<AccusativeView> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final tt = Theme.of(context).textTheme;
    final t = context.tokens;
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Instruction(e.choice ? S.pickObjectArticle : S.typeObjectArticle),
          Semantics(
            attributedLabel: gapLabel(e.before, e.after),
            excludeSemantics: true,
            child: Text.rich(
              TextSpan(
                style: germanStyle(context, GermanRole.lemma),
                children: [
                  TextSpan(text: e.before),
                  TextSpan(
                    text: widget.revealed ? e.answer : '_____',
                    style: TextStyle(
                      color: widget.revealed ? t.correct : t.ending,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextSpan(text: e.after),
                ],
              ),
              locale: const Locale('de'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: StufeTokens.sm),
            child: GermanText(
              '(${e.hint})',
              role: GermanRole.body,
              style: TextStyle(color: t.inkMuted),
            ),
          ),
          const SizedBox(height: StufeTokens.md),
          Text(
            e.sentence.en,
            style: tt.bodyMedium?.copyWith(color: t.inkMuted),
          ),
        ],
      ),
      bottom: e.choice
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, o) in e.options.indexed)
                  ChoiceButton(
                    state: choiceStateFor(
                      i,
                      picked: _picked,
                      correct: e.correctIndex,
                      revealed: widget.revealed,
                    ),
                    onTap: widget.revealed
                        ? null
                        : () {
                            setState(() => _picked = i);
                            widget.onSubmit(ChoiceAnswer(i));
                          },
                    child: GermanText(o, role: GermanRole.lemma),
                  ),
              ],
            )
          : widget.revealed
          ? null
          : TypedAnswerBar(
              onCheck: (text, hints) =>
                  widget.onSubmit(TextAnswer(text, hintsUsed: hints)),
            ),
    );
  }
}

/// E29: `ich + lernen` → habe … gelernt. First sight picks the auxiliary.
class PerfektView extends ExerciseWidget {
  const PerfektView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final PerfektExercise exercise;

  @override
  State<PerfektView> createState() => _PerfektViewState();
}

class _PerfektViewState extends State<PerfektView> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final t = context.tokens;
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Instruction(e.choice ? S.pickAuxiliary : S.typePerfekt),
          GermanText(
            '${e.person.shortPronoun} · ${e.verb.infinitive}',
            textAlign: TextAlign.center,
            role: GermanRole.word,
          ),
          _Muted(e.verb.english),
          if (e.choice) ...[
            const SizedBox(height: StufeTokens.md),
            Semantics(
              attributedLabel: gapLabel(e.person.shortPronoun, e.participle),
              excludeSemantics: true,
              child: GermanText(
                '${e.person.shortPronoun} '
                '${widget.revealed ? e.auxiliary : '_____'} ${e.participle}',
                textAlign: TextAlign.center,
                role: GermanRole.lemma,
                style: TextStyle(color: widget.revealed ? t.correct : null),
              ),
            ),
          ] else ...[
            const SizedBox(height: StufeTokens.lg),
            MultiFieldAnswer(
              labels: const ['haben / sein', 'Partizip II'],
              labelWidth: 120,
              revealed: widget.revealed,
              onCheck: (cells) => widget.onSubmit(GridAnswer(cells)),
            ),
          ],
        ],
      ),
      bottom: e.choice
          ? Row(
              children: [
                for (final (i, o) in e.options.indexed)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceButton(
                        state: choiceStateFor(
                          i,
                          picked: _picked,
                          correct: e.correctIndex,
                          revealed: widget.revealed,
                        ),
                        onTap: widget.revealed
                            ? null
                            : () {
                                setState(() => _picked = i);
                                widget.onSubmit(ChoiceAnswer(i));
                              },
                        child: GermanText(o, role: GermanRole.lemma),
                      ),
                    ),
                  ),
              ],
            )
          : null,
    );
  }
}
