// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/text/diff.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/widgets/markup_text.dart';

/// The correct answer with what the learner missed highlighted, and the
/// learner's answer with what was extra struck through (§3.3).
class DiffText extends StatelessWidget {
  const DiffText({required this.diff, this.style, super.key});

  final List<DiffSegment> diff;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final plain = style ?? DefaultTextStyle.of(context).style;
    // Both lines are the learner's German: always the serif.
    final base = plain.merge(GermanText.resolve(context, style: plain));
    final expected = expectedView(diff);
    final actual = actualView(diff);
    final showActual = actual.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showActual)
          Semantics(
            attributedLabel: mixedLabel([
              S.yourAnswerLabel,
              De(actual.map((s) => s.text).join()),
            ]),
            excludeSemantics: true,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'You: ',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: t.inkMuted),
                  ),
                  for (final s in actual)
                    TextSpan(
                      text: s.text,
                      style: s.op == DiffOp.extra
                          ? base.copyWith(
                              color: t.wrong,
                              backgroundColor: t.wrongContainer,
                              decoration: TextDecoration.lineThrough,
                              decorationColor: t.wrong,
                            )
                          : base.copyWith(color: t.inkMuted),
                    ),
                ],
              ),
              locale: const Locale('de'),
            ),
          ),
        Semantics(
          attributedLabel: mixedLabel([
            S.correctAnswerLabel,
            De(expected.map((s) => s.text).join()),
          ]),
          excludeSemantics: true,
          child: Text.rich(
            TextSpan(
              children: [
                for (final s in expected)
                  TextSpan(
                    text: s.text,
                    style: s.op == DiffOp.missing
                        ? base.copyWith(
                            color: t.correct,
                            backgroundColor: t.correctContainer,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                            decorationColor: t.correct,
                          )
                        : base,
                  ),
              ],
            ),
            locale: const Locale('de'),
          ),
        ),
      ],
    );
  }
}
