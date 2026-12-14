// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/widgets/markup_text.dart';
import 'package:stufe/features/speech/presentation/cubit/speech_availability_cubit.dart';

/// ▶ button that speaks German text (disabled with a tooltip when no
/// German voice is installed, §7.1).
class SpeakerButton extends StatelessWidget {
  const SpeakerButton(
    this.text, {
    this.slow = false,
    this.varied = false,
    this.size = 24,
    this.label,
    super.key,
  });

  final String text;
  final bool slow;

  /// Random voice and rate (minimal pairs).
  final bool varied;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final available = context.select(
      (SpeechAvailabilityCubit c) => c.state.germanTts,
    );
    final tooltip = available ? (slow ? S.playSlow : S.play) : S.noAudio;
    return IconButton(
      tooltip: tooltip,
      iconSize: size,
      onPressed: available
          ? () {
              final cubit = context.read<SpeechAvailabilityCubit>();
              if (varied) {
                cubit.speakVaried(text);
              } else {
                cubit.speak(text, slow: slow);
              }
            }
          : null,
      // "Play: die Ameise", the German in a German voice (#10).
      icon: Semantics(
        attributedLabel: label != null
            ? AttributedString(label!)
            : mixedLabel(['$tooltip: ', De(text)]),
        child: Icon(slow ? Icons.slow_motion_video : Icons.volume_up_rounded),
      ),
    );
  }
}
