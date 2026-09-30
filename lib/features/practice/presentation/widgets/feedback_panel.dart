import 'package:flutter/material.dart';

import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/widgets/diff_text.dart';
import 'package:stufe/core/widgets/markup_text.dart';
import 'package:stufe/features/practice/domain/entities/evaluation.dart';
import 'package:stufe/features/practice/domain/usecases/session_usecases.dart';
import 'package:stufe/features/practice/presentation/exercises/common.dart';
import 'package:stufe/features/speech/presentation/widgets/speaker_button.dart';

/// Slides up after Check (§3.3): verdict, correct answer with a diff, the
/// why, audio, example, a Rule link, "I knew it" and Continue.
class FeedbackPanel extends StatelessWidget {
  const FeedbackPanel({
    required this.pending,
    required this.canOverride,
    required this.onContinue,
    required this.onOverride,
    this.onRule,
    this.extra,
    super.key,
  });

  final PendingAttempt pending;
  final bool canOverride;
  final VoidCallback onContinue;
  final VoidCallback onOverride;
  final VoidCallback? onRule;

  /// Optional extra step (the "Say it" button).
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    final e = pending.evaluation;
    final fb = pending.exercise.feedback;
    final (String label, Color fg, Color bg, IconData icon) = pending.overridden
        ? (S.markedCorrect, t.correct, t.correctContainer, Icons.check_circle)
        : switch (e) {
            Correct() => (
              S.correct,
              t.correct,
              t.correctContainer,
              Icons.check_circle,
            ),
            Almost() => (S.almost, t.almost, t.almostContainer, Icons.adjust),
            Wrong() => (S.notQuite, t.wrong, t.wrongContainer, Icons.cancel),
          };
    final maxHeight = MediaQuery.sizeOf(context).height * 0.62;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Material(
        color: t.paperRaised,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(StufeTokens.radiusLg),
          ),
          side: BorderSide(color: fg.withValues(alpha: 0.5), width: 1.5),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(StufeTokens.radiusLg),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: StufeTokens.lg,
                  vertical: StufeTokens.md,
                ),
                child: Row(
                  children: [
                    Icon(icon, color: fg),
                    const SizedBox(width: StufeTokens.sm),
                    Expanded(
                      child: Text(
                        label,
                        style: tt.titleLarge?.copyWith(color: fg),
                      ),
                    ),
                    if (fb.speak != null) SpeakerButton(fb.speak!),
                    if (fb.speak != null) SpeakerButton(fb.speak!, slow: true),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    StufeTokens.lg,
                    StufeTokens.md,
                    StufeTokens.lg,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (e.expected.isNotEmpty)
                        e is Correct || e.diff.isEmpty || pending.overridden
                            ? GermanText(e.expected, style: tt.headlineSmall)
                            : DiffText(diff: e.diff, style: tt.headlineSmall),
                      if (e.reason != null && !pending.overridden) ...[
                        const SizedBox(height: StufeTokens.sm),
                        MarkupText(e.reason!, style: tt.bodyLarge),
                      ],
                      if (fb.ruleText != null && fb.ruleText != e.reason) ...[
                        const SizedBox(height: StufeTokens.sm),
                        Text(
                          fb.ruleText!,
                          style: tt.bodyMedium?.copyWith(color: t.inkMuted),
                        ),
                      ],
                      if (fb.note != null) ...[
                        const SizedBox(height: StufeTokens.sm),
                        Text(fb.note!, style: tt.bodyMedium),
                      ],
                      for (final r in fb.related)
                        GermanText(
                          r,
                          style: tt.bodyMedium?.copyWith(color: t.inkMuted),
                        ),
                      if (e.parts.isNotEmpty) ...[
                        const SizedBox(height: StufeTokens.sm),
                        for (final p in e.parts) _PartLine(part: p),
                      ],
                      if (fb.example != null) ...[
                        const SizedBox(height: StufeTokens.md),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GermanText(
                                    fb.example!.de,
                                    style: tt.bodyLarge?.copyWith(
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                  Text(
                                    fb.example!.en,
                                    style: tt.bodySmall?.copyWith(
                                      color: t.inkMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SpeakerButton(fb.example!.de, size: 20),
                          ],
                        ),
                      ],
                      if (fb.mnemonic != null) ...[
                        const SizedBox(height: StufeTokens.sm),
                        MnemonicLine(fb.mnemonic!),
                      ],
                      if (extra != null) ...[
                        const SizedBox(height: StufeTokens.sm),
                        extra!,
                      ],
                      const SizedBox(height: StufeTokens.md),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  StufeTokens.lg,
                  0,
                  StufeTokens.lg,
                  StufeTokens.md,
                ),
                child: Row(
                  children: [
                    // Secondary actions wrap; Continue keeps its place.
                    Expanded(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (onRule != null)
                            TextButton.icon(
                              onPressed: onRule,
                              icon: const Icon(
                                Icons.menu_book_outlined,
                                size: 18,
                              ),
                              label: const Text(S.rule),
                            ),
                          if (canOverride && !pending.overridden)
                            TextButton(
                              onPressed: onOverride,
                              child: const Text(S.iKnewIt),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: StufeTokens.sm),
                    FilledButton(
                      autofocus: true,
                      onPressed: onContinue,
                      child: const Text(S.continueLabel),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PartLine extends StatelessWidget {
  const _PartLine({required this.part});
  final PartResult part;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    final (IconData icon, Color color) = switch (part.verdict) {
      PartVerdict.correct => (Icons.check, t.correct),
      PartVerdict.almost => (Icons.adjust, t.almost),
      PartVerdict.wrong => (Icons.close, t.wrong),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          if (part.label.isNotEmpty)
            SizedBox(
              width: 88,
              child: Text(
                part.label,
                style: tt.bodyMedium?.copyWith(color: t.inkMuted),
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GermanText(
                  part.expected,
                  style: tt.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                if (part.verdict != PartVerdict.correct &&
                    part.given.isNotEmpty)
                  GermanText(
                    'you: ${part.given}',
                    style: tt.bodySmall?.copyWith(color: color),
                  ),
                if (part.reason != null)
                  Text(part.reason!, style: tt.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
