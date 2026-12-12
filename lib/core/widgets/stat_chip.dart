// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';

import 'package:stufe/core/theme/motion.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';

/// A number with an icon and a label: the streak, XP, words learned.
/// Read by TalkBack as one phrase ("12 days streak").
class StatChip extends StatelessWidget {
  const StatChip({
    required this.icon,
    required this.value,
    required this.label,
    this.accent = false,
    super.key,
  });

  final IconData icon;
  final String value;
  final String label;

  /// Saffron fill for the streak and XP; plain shade otherwise.
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: '$value $label',
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: accent ? t.accentContainer : t.paperShade,
            borderRadius: BorderRadius.circular(StufeTokens.radiusXl),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: StufeTokens.md,
              vertical: StufeTokens.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 20, color: accent ? t.accent : t.inkMuted),
                const SizedBox(width: StufeTokens.xs + 2),
                SettleOnChange(
                  value: value,
                  child: Text(value, style: tt.labelMedium),
                ),
                const SizedBox(width: StufeTokens.xs),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: tt.labelMedium?.copyWith(
                      fontWeight: FontWeight.w400,
                      color: t.inkMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
