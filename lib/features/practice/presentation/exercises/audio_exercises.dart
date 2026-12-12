import 'dart:async';

// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/theme/stufe_type.dart';
import 'package:stufe/core/widgets/markup_text.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/practice/domain/entities/answer.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/presentation/exercises/common.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/speech/domain/services/speech_recognizer.dart';
import 'package:stufe/features/speech/presentation/cubit/speech_availability_cubit.dart';
import 'package:stufe/features/speech/presentation/widgets/speaker_button.dart';

/// Big play + slow buttons for listening prompts.
class _ListenButtons extends StatelessWidget {
  const _ListenButtons({required this.onPlay, this.onSlow, this.label});

  final VoidCallback onPlay;
  final VoidCallback? onSlow;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final available = context.select(
      (SpeechAvailabilityCubit c) => c.state.germanTts,
    );
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton.filledTonal(
              iconSize: 48,
              tooltip: available ? (label ?? S.play) : S.noAudio,
              onPressed: available ? onPlay : null,
              icon: const Icon(Icons.volume_up_rounded),
            ),
            if (onSlow != null) ...[
              const SizedBox(width: StufeTokens.lg),
              IconButton.outlined(
                iconSize: 32,
                tooltip: available ? S.playSlow : S.noAudio,
                onPressed: available ? onSlow : null,
                icon: const Icon(Icons.slow_motion_video),
              ),
            ],
          ],
        ),
        if (!available)
          Padding(
            padding: const EdgeInsets.only(top: StufeTokens.sm),
            child: Text(
              'No German voice: listening exercises need one (see Today).',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

/// E08: listen → type. Replay and 🐢 slow count as hints (two cap at Hard).
class DictationView extends ExerciseWidget {
  const DictationView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final DictationExercise exercise;

  @override
  State<DictationView> createState() => _DictationViewState();
}

class _DictationViewState extends State<DictationView> {
  int _slow = 0;

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final speech = context.read<SpeechAvailabilityCubit>();
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Instruction(
            e.sentence ? 'Listen and type the sentence' : 'Listen and type',
          ),
          _ListenButtons(
            onPlay: () => speech.speak(e.text),
            onSlow: () {
              _slow++;
              speech.speak(e.text, slow: true);
            },
          ),
          if (widget.revealed)
            Padding(
              padding: const EdgeInsets.only(top: StufeTokens.lg),
              child: GermanText(
                e.text,
                textAlign: TextAlign.center,
                role: GermanRole.lemma,
              ),
            ),
        ],
      ),
      bottom: widget.revealed
          ? null
          : TypedAnswerBar(
              onCheck: (text, _) =>
                  widget.onSubmit(TextAnswer(text, hintsUsed: _slow)),
            ),
    );
  }
}

/// E08 Buchstabieren: letter names with ~600 ms gaps.
class SpellingDictationView extends ExerciseWidget {
  const SpellingDictationView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final SpellingDictationExercise exercise;

  @override
  State<SpellingDictationView> createState() => _SpellingDictationViewState();
}

class _SpellingDictationViewState extends State<SpellingDictationView> {
  int _plays = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _play());
  }

  void _play() {
    if (!mounted) {
      return;
    }
    _plays++;
    unawaited(
      context.read<SpeechAvailabilityCubit>().speakSequence(
        widget.exercise.letterNames,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Instruction('Listen to the spelling and type the word'),
          _ListenButtons(onPlay: _play, label: 'Spell again'),
          if (widget.revealed)
            Padding(
              padding: const EdgeInsets.only(top: StufeTokens.lg),
              child: GermanText(
                '${e.word}  ·  ${e.letterNames.join(' – ')}',
                textAlign: TextAlign.center,
                role: GermanRole.lemma,
              ),
            ),
        ],
      ),
      bottom: widget.revealed
          ? null
          : TypedAnswerBar(
              onCheck: (text, _) => widget.onSubmit(
                TextAnswer(text, hintsUsed: _plays > 2 ? 2 : 0),
              ),
            ),
    );
  }
}

/// E09: hear the name → type the letter, or see the letter → pick the
/// audio button that says its name.
class LetterNameView extends ExerciseWidget {
  const LetterNameView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final LetterNameExercise exercise;

  @override
  State<LetterNameView> createState() => _LetterNameViewState();
}

class _LetterNameViewState extends State<LetterNameView> {
  int? _picked;
  int? _playing;

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final tt = Theme.of(context).textTheme;
    final speech = context.read<SpeechAvailabilityCubit>();
    if (e.mode == LetterNameMode.hearAndType) {
      return ExerciseLayout(
        prompt: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Instruction('Which letter is this?'),
            _ListenButtons(onPlay: () => speech.speak(e.letter.spokenName)),
            if (widget.revealed)
              GermanText(
                '${e.letter.glyph} = ${e.letter.spokenName}',
                role: GermanRole.word,
                textAlign: TextAlign.center,
              ),
          ],
        ),
        bottom: widget.revealed
            ? null
            : TypedAnswerBar(
                label: 'Type the letter',
                onCheck: (text, h) =>
                    widget.onSubmit(TextAnswer(text, hintsUsed: h)),
              ),
      );
    }
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Instruction('Which button says its German name?'),
          GermanText(
            e.letter.glyph,
            role: GermanRole.hero,
            textAlign: TextAlign.center,
          ),
        ],
      ),
      choices: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < e.options.length; i++)
            ChoiceButton(
              state: choiceStateFor(
                i,
                picked: _picked,
                correct: e.correctIndex,
                revealed: widget.revealed,
              ),
              semanticLabel: 'Option ${i + 1}',
              onTap: widget.revealed
                  ? null
                  : () {
                      setState(() => _picked = i);
                      widget.onSubmit(ChoiceAnswer(i));
                    },
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Play option ${i + 1}',
                    icon: Icon(
                      _playing == i
                          ? Icons.graphic_eq
                          : Icons.volume_up_outlined,
                    ),
                    onPressed: () async {
                      setState(() => _playing = i);
                      await speech.speak(e.options[i].spokenName);
                      if (mounted) {
                        setState(() => _playing = null);
                      }
                    },
                  ),
                  Expanded(
                    child: Text('Option ${i + 1}', style: tt.titleMedium),
                  ),
                  if (widget.revealed) ...[
                    GermanText(e.options[i].spokenName, role: GermanRole.lemma),
                  ],
                ],
              ),
            ),
          Text(
            'Play each option, then tap the right one.',
            textAlign: TextAlign.center,
            style: tt.bodySmall?.copyWith(color: context.tokens.inkMuted),
          ),
        ],
      ),
    );
  }
}

/// A word with the demonstrated letters highlighted.
class MarkedWordText extends StatelessWidget {
  const MarkedWordText(this.word, {this.style, super.key});
  final MarkedWord word;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final base = style ?? germanStyle(context, GermanRole.hero);
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          TextSpan(text: word.before),
          TextSpan(
            text: word.highlight,
            style: TextStyle(
              color: t.ending,
              backgroundColor: t.endingTint,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: t.ending,
            ),
          ),
          TextSpan(text: word.after),
        ],
      ),
      locale: const Locale('de'),
      textAlign: TextAlign.center,
      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
      semanticsLabel: '${word.text}, highlighted ${word.highlight}',
    );
  }
}

/// E10: pick the sound of the highlighted spelling.
class SoundRuleView extends ExerciseWidget {
  const SoundRuleView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final SoundRuleExercise exercise;

  @override
  State<SoundRuleView> createState() => _SoundRuleViewState();
}

class _SoundRuleViewState extends State<SoundRuleView> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final tt = Theme.of(context).textTheme;
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Instruction('How is the highlighted part pronounced?'),
          MarkedWordText(e.word),
          if (widget.revealed) Center(child: SpeakerButton(e.word.text)),
        ],
      ),
      choices: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < e.options.length; i++)
            ChoiceButton(
              state: choiceStateFor(
                i,
                picked: _picked,
                correct: e.correctIndex,
                revealed: widget.revealed,
              ),
              semanticLabel: '[${e.options[i].ipa}] ${e.options[i].hint}',
              onTap: widget.revealed
                  ? null
                  : () {
                      setState(() => _picked = i);
                      widget.onSubmit(ChoiceAnswer(i));
                    },
              child: Row(
                children: [
                  SizedBox(
                    width: 72,
                    child: Text(
                      '[${e.options[i].ipa}]',
                      style: context.stufeText.ipa,
                    ),
                  ),
                  Expanded(
                    child: Text(e.options[i].hint, style: tt.bodyMedium),
                  ),
                  SpeakerButton(
                    e.options[i].exampleWord,
                    size: 20,
                    label: 'Hear an example: ${e.options[i].exampleWord}',
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// E10b: long or short?
class VowelLengthView extends ExerciseWidget {
  const VowelLengthView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final VowelLengthExercise exercise;

  @override
  State<VowelLengthView> createState() => _VowelLengthViewState();
}

class _VowelLengthViewState extends State<VowelLengthView> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final tt = Theme.of(context).textTheme;
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Instruction('Is the highlighted vowel long or short?'),
          MarkedWordText(e.word),
          if (widget.revealed) Center(child: SpeakerButton(e.word.text)),
        ],
      ),
      bottom: Row(
        children: [
          for (var i = 0; i < 2; i++)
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
                  child: Text(
                    VowelLengthExercise.options[i],
                    textAlign: TextAlign.center,
                    style: tt.titleLarge,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// E11: a random German voice and rate say one word of the pair.
class MinimalPairView extends ExerciseWidget {
  const MinimalPairView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final MinimalPairExercise exercise;

  @override
  State<MinimalPairView> createState() => _MinimalPairViewState();
}

class _MinimalPairViewState extends State<MinimalPairView> {
  int? _picked;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _play());
  }

  void _play() {
    if (!mounted) {
      return;
    }
    final speech = context.read<SpeechAvailabilityCubit>();
    final settings = context.read<SettingsCubit>();
    // Say once that more voices would make the training better (§5 E11).
    if (speech.state.germanTts &&
        speech.state.voiceCount <= 1 &&
        !settings.state.onlyOneVoiceNoticeShown) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(
          content: Text(
            'Only one German voice is installed: install more voices for '
            'better training. For now the speed varies.',
          ),
        ),
      );
      unawaited(
        settings.update((s) => s.copyWith(onlyOneVoiceNoticeShown: true)),
      );
    }
    unawaited(speech.speakVaried(widget.exercise.target));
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
          const Instruction('Which word did you hear?'),
          _ListenButtons(onPlay: _play, label: 'Play again'),
          const SizedBox(height: StufeTokens.md),
          Text(
            e.pair.contrast,
            textAlign: TextAlign.center,
            style: tt.bodyMedium?.copyWith(color: t.inkMuted),
          ),
        ],
      ),
      bottom: Row(
        children: [
          for (var i = 0; i < 2; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceButton(
                  state: choiceStateFor(
                    i,
                    picked: _picked,
                    correct: e.targetIndex,
                    revealed: widget.revealed,
                  ),
                  semanticLabel: e.options[i],
                  onTap: widget.revealed
                      ? null
                      : () {
                          setState(() => _picked = i);
                          widget.onSubmit(ChoiceAnswer(i));
                        },
                  child: Column(
                    children: [
                      GermanText(
                        e.options[i],
                        textAlign: TextAlign.center,
                        role: GermanRole.lemma,
                      ),
                      if (widget.revealed)
                        Text(
                          i == 0 ? e.pair.aEnglish : e.pair.bEnglish,
                          style: tt.bodySmall?.copyWith(color: t.inkMuted),
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// E12: speak first, then hear the model (R4). Intelligibility only.
class SayItView extends ExerciseWidget {
  const SayItView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final SayItExercise exercise;

  @override
  State<SayItView> createState() => _SayItViewState();
}

class _SayItViewState extends State<SayItView> {
  bool _listening = false;
  String _partial = '';
  String? _problem;

  Future<void> _listen() async {
    final speech = context.read<SpeechAvailabilityCubit>();
    setState(() {
      _listening = true;
      _problem = null;
    });
    final state = await speech.ensureRecognizer();
    if (state.status != RecognizerStatus.ready) {
      setState(() {
        _listening = false;
        _problem = state.status == RecognizerStatus.denied
            ? 'Microphone permission denied.'
            : 'No German speech recognition on this device.';
      });
      return;
    }
    final transcript = await speech.listen(
      onPartial: (p) => mounted ? setState(() => _partial = p) : null,
    );
    if (!mounted) {
      return;
    }
    setState(() => _listening = false);
    widget.onSubmit(SpeechAnswer(transcript));
    unawaited(speech.speak(widget.exercise.accepted.first));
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
          Instruction(
            e.mode == SayItMode.production
                ? 'Say it in German'
                : 'Read it aloud',
          ),
          e.mode == SayItMode.production
              ? Text(
                  e.prompt,
                  textAlign: TextAlign.center,
                  style: tt.headlineMedium,
                )
              : GermanText(
                  e.prompt,
                  textAlign: TextAlign.center,
                  role: GermanRole.hero,
                ),
          const SizedBox(height: StufeTokens.xl),
          if (_listening && _partial.isNotEmpty)
            GermanText(
              _partial,
              role: GermanRole.body,
              textAlign: TextAlign.center,
            ),
          if (_problem != null) Text(_problem!, textAlign: TextAlign.center),
          const SizedBox(height: StufeTokens.md),
          const MarkupText(S.sayItNote),
        ],
      ),
      bottom: widget.revealed
          ? null
          : FilledButton.icon(
              onPressed: _listening ? null : _listen,
              icon: Icon(_listening ? Icons.hearing : Icons.mic),
              label: Text(_listening ? S.listening : 'Tap and speak'),
              style: FilledButton.styleFrom(
                backgroundColor: _listening ? t.inkMuted : null,
              ),
            ),
    );
  }
}
