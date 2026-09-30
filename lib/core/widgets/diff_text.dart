import 'package:flutter/material.dart';

import 'package:stufe/core/text/diff.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';

/// The correct answer with what the learner missed highlighted, and the
/// learner's answer with what was extra struck through (§3.3).
class DiffText extends StatelessWidget {
  const DiffText({required this.diff, this.style, super.key});

  final List<DiffSegment> diff;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final base = style ?? DefaultTextStyle.of(context).style;
    final expected = expectedView(diff);
    final actual = actualView(diff);
    final showActual = actual.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showActual)
          Semantics(
            label: 'Your answer: ${actual.map((s) => s.text).join()}',
            excludeSemantics: true,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'You: ',
                    style: base.copyWith(
                      color: t.inkMuted,
                      fontSize: (base.fontSize ?? 16) * 0.8,
                    ),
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
        Text.rich(
          TextSpan(
            children: [
              for (final s in expected)
                TextSpan(
                  text: s.text,
                  style: s.op == DiffOp.missing
                      ? base.copyWith(
                          color: t.correct,
                          backgroundColor: t.correctContainer,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                          decorationColor: t.correct,
                        )
                      : base,
                ),
            ],
          ),
          locale: const Locale('de'),
        ),
      ],
    );
  }
}
