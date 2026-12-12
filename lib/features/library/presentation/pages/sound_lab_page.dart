// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:stufe/core/text/text_helpers.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/widgets/markup_text.dart';
import 'package:stufe/core/widgets/system_insets.dart';
import 'package:stufe/features/library/presentation/cubit/sound_lab_cubit.dart';
import 'package:stufe/features/practice/domain/entities/answer.dart';
import 'package:stufe/features/practice/domain/entities/evaluation.dart';
import 'package:stufe/features/practice/domain/generators/audio_generators.dart';
import 'package:stufe/features/practice/presentation/exercises/audio_exercises.dart';
import 'package:stufe/features/speech/presentation/cubit/speech_availability_cubit.dart';

/// Sound lab (§3.4): free minimal-pair training and the alphabet speller.
/// Nothing here is scheduled.
class SoundLabPage extends StatelessWidget {
  const SoundLabPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sound lab')),
      body: BlocBuilder<SoundLabCubit, SoundLabState>(
        builder: (context, state) => switch (state) {
          SoundLabIdle() => const _Home(),
          final SoundLabTrial s => _Trial(s),
          final SoundLabResults r => _Results(r),
        },
      ),
    );
  }
}

class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final t = context.tokens;
    return ListView(
      padding: const EdgeInsets.all(StufeTokens.lg).withBottomInset(context),
      children: [
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(StufeTokens.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Minimal pairs', style: tt.titleMedium),
                const SizedBox(height: StufeTokens.xs),
                Text(
                  '${SoundLabCubit.trials} trials from all pairs (ü/u, ö/o, '
                  'long/short, ich/ach …). Each one uses a different voice and '
                  'speed where possible. Nothing is scheduled.',
                  style: tt.bodyMedium?.copyWith(color: t.inkMuted),
                ),
                const SizedBox(height: StufeTokens.md),
                FilledButton.icon(
                  icon: const Icon(Icons.hearing),
                  label: const Text('Start'),
                  onPressed: context.read<SoundLabCubit>().start,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: StufeTokens.lg),
        const _Speller(),
      ],
    );
  }
}

class _Trial extends StatefulWidget {
  const _Trial(this.s);
  final SoundLabTrial s;

  @override
  State<_Trial> createState() => _TrialState();
}

class _TrialState extends State<_Trial> {
  final _watch = Stopwatch()..start();

  @override
  void didUpdateWidget(_Trial old) {
    super.didUpdateWidget(old);
    if (old.s.index != widget.s.index) {
      _watch
        ..reset()
        ..start();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final e = s.evaluation;
    final cubit = context.read<SoundLabCubit>();
    final t = context.tokens;
    return Column(
      children: [
        LinearProgressIndicator(
          value: (s.index + (e == null ? 0 : 1)) / s.total,
        ),
        Expanded(
          child: MinimalPairView(
            key: ValueKey(s.index),
            exercise: s.exercise,
            revealed: e != null,
            onSubmit: (a) => cubit.answer(
              (a as ChoiceAnswer).index,
              responseMs: _watch.elapsedMilliseconds,
            ),
          ),
        ),
        if (e != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              StufeTokens.lg,
              0,
              StufeTokens.lg,
              StufeTokens.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  e is Correct ? 'Right.' : 'It was ${s.exercise.target}.',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(color: e is Correct ? t.correct : t.wrong),
                ),
                if (s.exercise.feedback.ruleText case final why?) Text(why),
                const SizedBox(height: StufeTokens.sm),
                FilledButton(
                  onPressed: cubit.next,
                  child: Text(s.index + 1 == s.total ? 'See results' : 'Next'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Results extends StatelessWidget {
  const _Results(this.r);
  final SoundLabResults r;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(StufeTokens.lg).withBottomInset(context),
      children: [
        Text(nb('${r.right} of ${r.total} right'), style: tt.headlineMedium),
        const SizedBox(height: StufeTokens.xs),
        const Text('By contrast, weakest first:'),
        const SizedBox(height: StufeTokens.md),
        for (final s in r.scores)
          Padding(
            padding: const EdgeInsets.only(bottom: StufeTokens.sm),
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: GermanText(s.contrast, role: GermanRole.lemma),
                ),
                Expanded(
                  flex: 4,
                  child: LinearProgressIndicator(
                    value: s.right / s.total,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                SizedBox(
                  width: 48,
                  child: Text(
                    '${s.right}/${s.total}',
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: StufeTokens.lg),
        FilledButton(
          onPressed: context.read<SoundLabCubit>().start,
          child: const Text('Another 20'),
        ),
        TextButton(
          onPressed: context.read<SoundLabCubit>().reset,
          child: const Text('Done'),
        ),
      ],
    );
  }
}

/// Types a word, hears it spelled with German letter names ("Ha – A – U –
/// Es"), as on the phone.
class _Speller extends StatefulWidget {
  const _Speller();

  @override
  State<_Speller> createState() => _SpellerState();
}

class _SpellerState extends State<_Speller> {
  final _controller = TextEditingController();
  List<String>? _names;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _spell() {
    final letters = context.read<SoundLabCubit>().letters;
    final word = _controller.text.replaceAll(RegExp(r'[\s\-]'), '');
    final names = word.isEmpty ? null : spellOut(word, letters);
    setState(() {
      _names = names;
      _error = word.isEmpty
          ? null
          : names == null
          ? 'Only the letters A–Z, Ä, Ö, Ü and ß can be spelled.'
          : null;
    });
    if (names != null) {
      context.read<SpeechAvailabilityCubit>().speakSequence(names);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(StufeTokens.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Alphabet speller', style: tt.titleMedium),
            const SizedBox(height: StufeTokens.xs),
            const Text('Hear a word or your name spelled the German way.'),
            const SizedBox(height: StufeTokens.md),
            TextField(
              controller: _controller,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _spell(),
              decoration: InputDecoration(
                labelText: 'Word or name',
                errorText: _error,
                suffixIcon: IconButton(
                  tooltip: 'Spell it',
                  icon: const Icon(Icons.record_voice_over_outlined),
                  onPressed: _spell,
                ),
              ),
            ),
            if (_names case final names?) ...[
              const SizedBox(height: StufeTokens.md),
              GermanText(names.join(' – '), role: GermanRole.lemma),
            ],
          ],
        ),
      ),
    );
  }
}
