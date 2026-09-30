import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/widgets/gender_badge.dart';
import 'package:stufe/core/widgets/markup_text.dart';
import 'package:stufe/features/practice/domain/entities/answer.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/presentation/exercises/common.dart';
import 'package:stufe/features/practice/presentation/exercises/grammar_exercises.dart';

Widget _muted(BuildContext context, String text) => Padding(
  padding: const EdgeInsets.only(top: StufeTokens.xs),
  child: Text(
    text,
    textAlign: TextAlign.center,
    style: Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: context.tokens.inkMuted),
  ),
);

/// A typed-answer exercise with a simple prompt column.
class _TypedPrompt extends StatelessWidget {
  const _TypedPrompt({
    required this.instruction,
    required this.children,
    required this.revealed,
    required this.onSubmit,
    this.label = S.typeHere,
  });

  final String instruction;
  final List<Widget> children;
  final bool revealed;
  final SubmitAnswerCallback onSubmit;
  final String label;

  @override
  Widget build(BuildContext context) => ExerciseLayout(
    prompt: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [Instruction(instruction), ...children],
    ),
    bottom: revealed
        ? null
        : TypedAnswerBar(
            label: label,
            onCheck: (text, hints) =>
                onSubmit(TextAnswer(text, hintsUsed: hints)),
          ),
  );
}

/// E20a / E19c: put the tiles in order (drag, or the ↑ ↓ buttons).
class SequenceOrderView extends ExerciseWidget {
  const SequenceOrderView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final SequenceOrderExercise exercise;

  @override
  State<SequenceOrderView> createState() => _SequenceOrderViewState();
}

class _SequenceOrderViewState extends State<SequenceOrderView> {
  late final List<int> _order = [...widget.exercise.shuffled];

  void _move(int from, int to) {
    if (to < 0 || to >= _order.length) {
      return;
    }
    setState(() => _order.insert(to, _order.removeAt(from)));
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final tt = Theme.of(context).textTheme;
    final t = context.tokens;
    final scale = e.set.topicIds.contains('du_sie');
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Instruction(scale ? 'Order from best to worst' : 'Put them in order'),
          Text(
            e.set.english,
            textAlign: TextAlign.center,
            style: tt.titleLarge,
          ),
          const SizedBox(height: StufeTokens.md),
          ReorderableListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: !widget.revealed,
            onReorderItem: _move,
            children: [
              for (final (pos, i) in _order.indexed)
                Card(
                  key: ValueKey(i),
                  margin: const EdgeInsets.only(bottom: StufeTokens.xs),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(StufeTokens.radiusMd),
                    side: BorderSide(
                      color: !widget.revealed
                          ? t.rule
                          : i == pos
                          ? t.correct
                          : t.wrong,
                      width: widget.revealed ? 2 : 1,
                    ),
                  ),
                  child: ListTile(
                    title: GermanText(e.labels[i], style: tt.titleMedium),
                    trailing: widget.revealed
                        ? null
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Move up',
                                icon: const Icon(Icons.arrow_upward),
                                onPressed: pos == 0
                                    ? null
                                    : () => _move(pos, pos - 1),
                              ),
                              IconButton(
                                tooltip: 'Move down',
                                icon: const Icon(Icons.arrow_downward),
                                onPressed: pos == _order.length - 1
                                    ? null
                                    : () => _move(pos, pos + 1),
                              ),
                            ],
                          ),
                  ),
                ),
            ],
          ),
        ],
      ),
      bottom: widget.revealed
          ? null
          : FilledButton(
              onPressed: () => widget.onSubmit(OrderAnswer([..._order])),
              child: const Text(S.check),
            ),
    );
  }
}

/// E20b: what comes after X?
class NextInSequenceView extends ExerciseWidget {
  const NextInSequenceView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final NextInSequenceExercise exercise;

  @override
  State<NextInSequenceView> createState() => _NextInSequenceViewState();
}

class _NextInSequenceViewState extends State<NextInSequenceView> {
  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    return _TypedPrompt(
      instruction: 'What comes next? (article optional)',
      revealed: widget.revealed,
      onSubmit: widget.onSubmit,
      children: [PromptWord('${e.previous} → ?')],
    );
  }
}

/// E20c: a clock time → the part of the day with its article.
class TimeOfDayView extends ExerciseWidget {
  const TimeOfDayView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final TimeOfDayExercise exercise;

  @override
  State<TimeOfDayView> createState() => _TimeOfDayViewState();
}

class _TimeOfDayViewState extends State<TimeOfDayView> {
  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    return _TypedPrompt(
      instruction: 'Which part of the day? Type it with its article.',
      revealed: widget.revealed,
      onSubmit: widget.onSubmit,
      label: 'der/die/das + noun',
      children: [
        Semantics(
          label: 'Time ${e.clock}',
          excludeSemantics: true,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.schedule, size: 36),
              const SizedBox(width: StufeTokens.sm),
              Text(e.clock, style: Theme.of(context).textTheme.displaySmall),
            ],
          ),
        ),
      ],
    );
  }
}

/// E21: a flat compass rose with eight tap targets (§5 E21: one painter,
/// no animation beyond the highlight).
class CompassView extends ExerciseWidget {
  const CompassView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final CompassExercise exercise;

  /// English names, for TalkBack only (the rose shows no letters but N).
  static const directions = [
    'north',
    'north-east',
    'east',
    'south-east',
    'south',
    'south-west',
    'west',
    'north-west',
  ];

  @override
  State<CompassView> createState() => _CompassViewState();
}

class _CompassViewState extends State<CompassView> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final tt = Theme.of(context).textTheme;
    final t = context.tokens;
    const size = 264.0;
    const r = size / 2 - 28;
    Color colourOf(int i) {
      if (widget.revealed && i == e.target) {
        return t.correct;
      }
      if (widget.revealed && i == _picked) {
        return t.wrong;
      }
      if (!e.tap && i == e.target) {
        return t.ending;
      }
      return t.rule;
    }

    final rose = SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _RosePainter(t.rule, t.ink)),
          ),
          for (var i = 0; i < 8; i++)
            Positioned(
              left: size / 2 + r * math.sin(i * math.pi / 4) - 24,
              top: size / 2 - r * math.cos(i * math.pi / 4) - 24,
              child: Semantics(
                button: e.tap,
                label: CompassView.directions[i],
                selected: !e.tap && i == e.target,
                child: InkResponse(
                  radius: 28,
                  onTap: !e.tap || widget.revealed
                      ? null
                      : () {
                          setState(() => _picked = i);
                          widget.onSubmit(ChoiceAnswer(i));
                        },
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Center(
                      child: AnimatedContainer(
                        duration: StufeTokens.fast,
                        width: i.isEven ? 22 : 16,
                        height: i.isEven ? 22 : 16,
                        decoration: BoxDecoration(
                          color: colourOf(i),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Instruction(
            e.tap
                ? 'Tap the direction'
                : 'Name the highlighted direction (with its article)',
          ),
          if (e.tap)
            GermanText(
              e.answer.withArticle,
              textAlign: TextAlign.center,
              style: tt.headlineMedium,
            ),
          const SizedBox(height: StufeTokens.md),
          Center(child: rose),
        ],
      ),
      bottom: e.tap || widget.revealed
          ? null
          : TypedAnswerBar(
              label: 'der/die/das + noun',
              onCheck: (text, hints) =>
                  widget.onSubmit(TextAnswer(text, hintsUsed: hints)),
            ),
    );
  }
}

class _RosePainter extends CustomPainter {
  _RosePainter(this.line, this.ink);
  final Color line;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 28;
    final p = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(c, r, p);
    for (var i = 0; i < 4; i++) {
      final a = i * math.pi / 4;
      final d = Offset(math.sin(a), -math.cos(a)) * r;
      canvas.drawLine(c - d, c + d, p);
    }
    final tp = TextPainter(
      text: TextSpan(
        text: 'N',
        style: TextStyle(color: ink, fontWeight: FontWeight.w700),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(c.dx - tp.width / 2, c.dy - r + 14));
  }

  @override
  bool shouldRepaint(_RosePainter old) => old.line != line || old.ink != ink;
}

/// E22: tap every word that needs a capital letter.
class CapitalisationView extends ExerciseWidget {
  const CapitalisationView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final CapitalisationExercise exercise;

  @override
  State<CapitalisationView> createState() => _CapitalisationViewState();
}

class _CapitalisationViewState extends State<CapitalisationView> {
  final _selected = <int>{};

  String _shown(int i, String w) {
    final lower = w.toLowerCase();
    return _selected.contains(i)
        ? '${lower[0].toUpperCase()}${lower.substring(1)}'
        : lower;
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final tt = Theme.of(context).textTheme;
    final t = context.tokens;
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Instruction('Tap every word that needs a capital letter'),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: StufeTokens.sm,
            runSpacing: StufeTokens.sm,
            children: [
              for (final (i, w) in e.words.indexed)
                FilterChip(
                  label: GermanText(
                    widget.revealed ? w : _shown(i, w),
                    style: tt.titleLarge,
                  ),
                  showCheckmark: false,
                  selected: _selected.contains(i),
                  side: !widget.revealed
                      ? null
                      : e.capitals.contains(i) == _selected.contains(i)
                      ? (e.capitals.contains(i)
                            ? BorderSide(color: t.correct, width: 2)
                            : null)
                      : BorderSide(color: t.wrong, width: 2),
                  onSelected: widget.revealed
                      ? null
                      : (on) => setState(
                          () => on ? _selected.add(i) : _selected.remove(i),
                        ),
                ),
            ],
          ),
          const SizedBox(height: StufeTokens.md),
          _muted(context, e.english),
        ],
      ),
      bottom: widget.revealed
          ? null
          : FilledButton(
              onPressed: () =>
                  widget.onSubmit(MultiChoiceAnswer({..._selected})),
              child: const Text(S.check),
            ),
    );
  }
}

/// E23: lesen → das Lesen.
class NominaliseView extends ExerciseWidget {
  const NominaliseView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final NominaliseExercise exercise;

  @override
  State<NominaliseView> createState() => _NominaliseViewState();
}

class _NominaliseViewState extends State<NominaliseView> {
  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    return _TypedPrompt(
      instruction: 'Make it a noun (with its article)',
      revealed: widget.revealed,
      onSubmit: widget.onSubmit,
      label: 'der/die/das + noun',
      children: [PromptWord('${e.source} → ?')],
    );
  }
}

/// E24: the male, female and young of an animal.
class AnimalFamilyView extends ExerciseWidget {
  const AnimalFamilyView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final AnimalFamilyExercise exercise;

  @override
  State<AnimalFamilyView> createState() => _AnimalFamilyViewState();
}

class _AnimalFamilyViewState extends State<AnimalFamilyView> {
  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Instruction('Male, female and young, each with its article'),
          PromptWord(
            e.umbrella.withArticle,
            gender: e.umbrella.gender,
            showBadge: true,
            subtitle: e.umbrella.english,
          ),
          const SizedBox(height: StufeTokens.lg),
          MultiFieldAnswer(
            labels: AnimalFamilyExercise.slots,
            germanLabels: false,
            labelWidth: 0,
            revealed: widget.revealed,
            onCheck: (cells) => widget.onSubmit(GridAnswer(cells)),
          ),
          if (widget.revealed) ...[
            const SizedBox(height: StufeTokens.md),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: StufeTokens.md,
              runSpacing: StufeTokens.sm,
              children: [
                for (final m in e.members)
                  NounLabel(
                    lemma: m.lemma,
                    gender: m.gender,
                    plural: m.isPluralOnly,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// E25: "I'm from Switzerland." → the whole chunk.
class CountryChunkView extends ExerciseWidget {
  const CountryChunkView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final CountryChunkExercise exercise;

  @override
  State<CountryChunkView> createState() => _CountryChunkViewState();
}

class _CountryChunkViewState extends State<CountryChunkView> {
  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    return _TypedPrompt(
      instruction: 'Say it in German',
      revealed: widget.revealed,
      onSubmit: widget.onSubmit,
      label: 'Type the German sentence',
      children: [
        Text(
          e.chunk.english,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ],
    );
  }
}

/// E26: tap the tiles into order (a scaffold; E27 follows).
class SentenceBuilderView extends ExerciseWidget {
  const SentenceBuilderView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final SentenceBuilderExercise exercise;

  @override
  State<SentenceBuilderView> createState() => _SentenceBuilderViewState();
}

class _SentenceBuilderViewState extends State<SentenceBuilderView> {
  final _placed = <int>[];

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final tt = Theme.of(context).textTheme;
    final t = context.tokens;
    final done = _placed.length == e.tiles.length;
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Instruction('Build the German sentence'),
          Text(
            e.sentence.en,
            textAlign: TextAlign.center,
            style: tt.headlineSmall,
          ),
          const SizedBox(height: StufeTokens.lg),
          Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.all(StufeTokens.sm),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: t.rule, width: 2)),
            ),
            child: Wrap(
              spacing: StufeTokens.sm,
              runSpacing: StufeTokens.sm,
              children: [
                for (final (pos, i) in _placed.indexed)
                  InputChip(
                    key: ValueKey('placed-$i'),
                    label: GermanText(e.tiles[i], style: tt.titleMedium),
                    onPressed: widget.revealed
                        ? null
                        : () => setState(() => _placed.removeAt(pos)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: StufeTokens.lg),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: StufeTokens.sm,
            runSpacing: StufeTokens.sm,
            children: [
              for (final (i, w) in e.tiles.indexed)
                if (!_placed.contains(i))
                  ActionChip(
                    key: ValueKey('tile-$i'),
                    label: GermanText(w, style: tt.titleMedium),
                    onPressed: widget.revealed
                        ? null
                        : () => setState(() => _placed.add(i)),
                  ),
            ],
          ),
        ],
      ),
      bottom: widget.revealed
          ? null
          : FilledButton(
              onPressed: done
                  ? () => widget.onSubmit(OrderAnswer([..._placed]))
                  : null,
              child: const Text(S.check),
            ),
    );
  }
}

/// E27: English → type the German sentence.
class TranslateSentenceView extends ExerciseWidget {
  const TranslateSentenceView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final TranslateSentenceExercise exercise;

  @override
  State<TranslateSentenceView> createState() => _TranslateSentenceViewState();
}

class _TranslateSentenceViewState extends State<TranslateSentenceView> {
  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    return _TypedPrompt(
      instruction: 'Translate into German',
      revealed: widget.revealed,
      onSubmit: widget.onSubmit,
      label: 'Type the German sentence',
      children: [
        Text(
          e.sentence.en,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ],
    );
  }
}
