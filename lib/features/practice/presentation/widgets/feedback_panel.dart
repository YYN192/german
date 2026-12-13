// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';

import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/text/text_helpers.dart';
import 'package:stufe/core/theme/motion.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/theme/stufe_type.dart';
import 'package:stufe/core/widgets/diff_text.dart';
import 'package:stufe/core/widgets/markup_text.dart';
import 'package:stufe/features/practice/domain/entities/evaluation.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/usecases/session_usecases.dart';
import 'package:stufe/features/practice/presentation/exercises/common.dart';
import 'package:stufe/features/speech/presentation/widgets/speaker_button.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';

/// Slides up after Check (§3.3): verdict, correct answer with a diff, the
/// why, audio, example, a Rule link, "I knew it" and Continue. The whole
/// sheet takes the verdict's colour, so the result reads at a glance.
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
    final (String label, Color fg, Color bg, IconData icon) = pending.overridden
        ? (S.markedCorrect, t.correct, t.correctContainer, Icons.check_circle)
        : switch (pending.evaluation) {
            Correct() => (
              S.correct,
              t.correct,
              t.correctContainer,
              Icons.check_circle,
            ),
            Almost() => (S.almost, t.almost, t.almostContainer, Icons.adjust),
            Wrong() => (S.notQuite, t.wrong, t.wrongContainer, Icons.cancel),
          };
    return Semantics(
      liveRegion: true,
      container: true,
      child: Material(
        color: bg,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(StufeTokens.radiusXl),
          ),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.62,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Verdict(
                label: label,
                icon: icon,
                color: fg,
                xp: xpFor(pending.verdict, firstAttempt: pending.firstAttempt),
                speak: pending.exercise.feedback.speak,
              ),
              Flexible(
                child: _Details(pending: pending, extra: extra),
              ),
              _Actions(
                color: fg,
                onRule: onRule,
                onOverride: canOverride && !pending.overridden
                    ? onOverride
                    : null,
                onContinue: onContinue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Correct!" with its icon, the XP it earned and the audio buttons.
class _Verdict extends StatelessWidget {
  const _Verdict({
    required this.label,
    required this.icon,
    required this.color,
    required this.xp,
    required this.speak,
  });

  final String label;
  final IconData icon;
  final Color color;
  final int xp;
  final String? speak;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    // From about 1.5x text the label, XP and two speakers no longer fit on
    // one line (the label broke letter by letter): the trailing items drop
    // to their own row.
    final wide = MediaQuery.textScalerOf(context).scale(24) <= 24 * 1.5;
    final lead = Row(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(width: StufeTokens.sm),
        Expanded(
          child: Text(label, style: tt.headlineSmall?.copyWith(color: color)),
        ),
      ],
    );
    final trail = <Widget>[
      if (xp > 0)
        Padding(
          padding: const EdgeInsets.only(right: StufeTokens.xs),
          child: Text(
            nb('+$xp ${S.xpLabel}'),
            key: const Key('feedback-xp'),
            style: tt.labelMedium?.copyWith(color: color),
          ),
        ),
      if (speak != null) SpeakerButton(speak!),
      if (speak != null) SpeakerButton(speak!, slow: true),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        StufeTokens.lg,
        StufeTokens.lg,
        StufeTokens.sm,
        StufeTokens.xs,
      ),
      child: wide
          ? Row(
              children: [
                Expanded(child: lead),
                ...trail,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                lead,
                Row(mainAxisAlignment: MainAxisAlignment.end, children: trail),
              ],
            ),
    );
  }
}

/// The correct answer, why, the rule, related forms, the example, the
/// memory hook and any extra step, scrolling if they don't fit.
class _Details extends StatelessWidget {
  const _Details({required this.pending, required this.extra});

  final PendingAttempt pending;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    final e = pending.evaluation;
    final fb = pending.exercise.feedback;
    final muted = tt.bodyMedium?.copyWith(color: t.inkMuted);
    const gap = SizedBox(height: StufeTokens.sm);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        StufeTokens.lg,
        StufeTokens.sm,
        StufeTokens.lg,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (e.expected.isNotEmpty)
            e is Correct || e.diff.isEmpty || pending.overridden
                ? _expectedIsGerman(pending.exercise)
                      ? GermanText(e.expected, role: GermanRole.word)
                      // Same look, but TalkBack keeps the English voice.
                      : Text(
                          e.expected,
                          style: GermanText.resolve(
                            context,
                            role: GermanRole.word,
                          ),
                        )
                // The learner's mistake shakes once, after the panel has
                // slid in, to point at it (DECISIONS: motion).
                : ShakeWhen(
                    active: e is Wrong,
                    delay: StufeTokens.normal,
                    child: DiffText(
                      diff: e.diff,
                      style: context.stufeText.word,
                    ),
                  ),
          if (e.reason != null && !pending.overridden) ...[
            gap,
            MarkupText(e.reason!, style: tt.bodyLarge),
          ],
          if (fb.ruleText != null && fb.ruleText != e.reason) ...[
            gap,
            Text(fb.ruleText!, style: muted),
          ],
          if (fb.note != null) ...[gap, Text(fb.note!, style: tt.bodyMedium)],
          for (final r in fb.related)
            GermanText(
              r,
              role: GermanRole.small,
              style: TextStyle(color: t.inkMuted),
            ),
          if (e.parts.isNotEmpty) ...[
            gap,
            for (final p in e.parts) _PartLine(part: p),
          ],
          if (fb.example case final ex?) ...[
            const SizedBox(height: StufeTokens.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GermanText(
                        ex.de,
                        role: GermanRole.body,
                        style: const TextStyle(fontStyle: FontStyle.italic),
                      ),
                      Text(
                        ex.en,
                        style: tt.bodyMedium?.copyWith(color: t.inkMuted),
                      ),
                    ],
                  ),
                ),
                SpeakerButton(ex.de, size: 20),
              ],
            ),
          ],
          if (fb.mnemonic != null) ...[gap, MnemonicLine(fb.mnemonic!)],
          if (extra != null) ...[gap, extra!],
          const SizedBox(height: StufeTokens.md),
        ],
      ),
    );
  }
}

/// False where the answer shown is English (a meaning, "Singular only",
/// "long"), so TalkBack does not read it with a German voice (#10).
bool _expectedIsGerman(Exercise e) => switch (e) {
  FlashcardExercise(:final frontGerman) => !frontGerman,
  NumberCheckExercise() ||
  SoundRuleExercise() ||
  VowelLengthExercise() ||
  VerbGroupSortExercise() => false,
  MeaningChoiceExercise(:final options, :final correctIndex) =>
    options[correctIndex].german,
  _ => true,
};

/// Rule and "I knew it" on the left, which may wrap; Continue, in the
/// verdict's colour, keeps its place on the right.
class _Actions extends StatelessWidget {
  const _Actions({
    required this.color,
    required this.onRule,
    required this.onOverride,
    required this.onContinue,
  });

  final Color color;
  final VoidCallback? onRule;
  final VoidCallback? onOverride;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        StufeTokens.lg,
        0,
        StufeTokens.lg,
        StufeTokens.lg,
      ),
      // Continue is the most frequent tap in a session: full width, so
      // either thumb reaches it, under the occasional links (TW-04, TW-06).
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (onRule != null || onOverride != null)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (onRule != null)
                  TextButton.icon(
                    onPressed: onRule,
                    icon: const Icon(Icons.menu_book_outlined, size: 18),
                    label: const Text(S.rule),
                  ),
                if (onOverride != null)
                  TextButton(
                    onPressed: onOverride,
                    child: const Text(S.iKnewIt),
                  ),
              ],
            ),
          FilledButton(
            autofocus: true,
            style: FilledButton.styleFrom(
              backgroundColor: color,
              foregroundColor: t.paper,
            ),
            onPressed: onContinue,
            child: const Text(S.continueLabel),
          ),
        ],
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
    final (IconData icon, Color color, String verdict) = switch (part.verdict) {
      PartVerdict.correct => (Icons.check, t.correct, S.partCorrect),
      PartVerdict.almost => (Icons.adjust, t.almost, S.partAlmost),
      PartVerdict.wrong => (Icons.close, t.wrong, S.partWrong),
    };
    // One TalkBack stop per part, starting with the verdict the icon shows
    // ("wrong, Male, der Hengst, you: x"), #10.
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: color, semanticLabel: verdict),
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
                    role: GermanRole.body,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (part.verdict != PartVerdict.correct &&
                      part.given.isNotEmpty)
                    Text.rich(
                      TextSpan(
                        children: [
                          const TextSpan(text: 'you: '),
                          TextSpan(text: part.given, locale: GermanText.german),
                        ],
                      ),
                      style: GermanText.resolve(
                        context,
                        role: GermanRole.small,
                        style: TextStyle(color: color),
                      ),
                    ),
                  if (part.reason != null)
                    Text(part.reason!, style: tt.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
