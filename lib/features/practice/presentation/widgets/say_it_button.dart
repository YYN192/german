import 'dart:async';

// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/widgets/markup_text.dart';
import 'package:stufe/features/practice/domain/entities/evaluation.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/usecases/session_usecases.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/speech/domain/services/speech_recognizer.dart';
import 'package:stufe/features/speech/presentation/cubit/speech_availability_cubit.dart';

/// E12 "Say it": an optional speaking step after a correct production
/// answer. Retrieval first, then the model audio; never graded (§5 E12).
class SayItButton extends StatefulWidget {
  const SayItButton({
    required this.itemId,
    required this.accepted,
    this.model,
    this.onResult,
    super.key,
  });

  final String itemId;
  final List<String> accepted;

  /// Played after the attempt, never before.
  final String? model;
  final void Function(String transcript, bool matched)? onResult;

  /// The step for a graded answer, or null when it does not apply.
  static Widget? forPending(BuildContext context, PendingAttempt pending) {
    final settings = context.read<SettingsCubit>().state;
    final speech = context.read<SpeechAvailabilityCubit>().state;
    if (!settings.speakingEnabled ||
        !speech.speakingPossible ||
        pending.evaluation is Wrong) {
      return null;
    }
    final e = pending.exercise;
    final accepted = switch (e) {
      TypedProductionExercise(:final accepted) => accepted,
      _ => null,
    };
    if (accepted == null) {
      return null;
    }
    final bloc = context.read<SessionBloc>();
    return SayItButton(
      key: ValueKey('say-${e.itemId}'),
      itemId: e.itemId,
      accepted: accepted,
      model: e.feedback.speak ?? accepted.first,
      onResult: (t, m) => bloc.add(
        SpeechAttemptLogged(itemId: e.itemId, transcript: t, matched: m),
      ),
    );
  }

  @override
  State<SayItButton> createState() => _SayItButtonState();
}

class _SayItButtonState extends State<SayItButton> {
  bool _listening = false;
  String _partial = '';
  String? _transcript;
  bool? _matched;
  String? _problem;

  Future<void> _run() async {
    final speech = context.read<SpeechAvailabilityCubit>();
    setState(() {
      _listening = true;
      _partial = '';
      _transcript = null;
      _problem = null;
    });
    final state = await speech.ensureRecognizer();
    if (state.status != RecognizerStatus.ready) {
      setState(() {
        _listening = false;
        _problem = switch (state.status) {
          RecognizerStatus.denied =>
            'Microphone permission denied. Speaking steps are hidden; you '
                'can turn them off in Settings.',
          RecognizerStatus.noGerman =>
            'Install German offline speech recognition: Google app → '
                'Settings → Voice → Offline speech recognition → German.',
          _ => 'Speech recognition is not available on this device.',
        };
      });
      return;
    }
    final transcript = await speech.listen(
      onPartial: (p) {
        if (mounted) {
          setState(() => _partial = p);
        }
      },
    );
    if (!mounted) {
      return;
    }
    final matched = transcriptMatches(transcript, widget.accepted);
    setState(() {
      _listening = false;
      _transcript = transcript;
      _matched = matched;
    });
    widget.onResult?.call(transcript, matched);
    if (widget.model != null) {
      unawaited(speech.speak(widget.model!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: _listening ? null : _run,
              icon: Icon(_listening ? Icons.hearing : Icons.mic_none),
              label: Text(_listening ? S.listening : S.sayIt),
            ),
            if (_listening && _partial.isNotEmpty) ...[
              const SizedBox(width: StufeTokens.sm),
              Flexible(
                child: GermanText(
                  _partial,
                  role: GermanRole.small,
                  style: TextStyle(color: t.inkMuted),
                ),
              ),
            ],
          ],
        ),
        if (_transcript != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Icon(
                  _matched! ? Icons.check_circle : Icons.cancel,
                  size: 18,
                  color: _matched! ? t.correct : t.wrong,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _transcript!.isEmpty
                      ? const Text('Nothing heard.')
                      : Text.rich(
                          TextSpan(
                            children: [
                              // The label is English, the transcript German.
                              TextSpan(
                                text: _matched!
                                    ? S.understoodAs('')
                                    : S.heard(''),
                              ),
                              TextSpan(
                                text: _transcript,
                                locale: const Locale('de'),
                                style: GermanText.resolve(
                                  context,
                                  role: GermanRole.small,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
        if (_problem != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(_problem!, style: tt.bodySmall),
          ),
        if (_transcript != null || _listening)
          Text(S.sayItNote, style: tt.bodySmall?.copyWith(color: t.inkMuted)),
      ],
    );
  }
}
