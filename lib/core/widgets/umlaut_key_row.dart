import 'dart:math' as math;

// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';

import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/theme/stufe_type.dart';

/// Inserts [text] at the cursor of [controller] (replacing a selection).
void insertAtCursor(TextEditingController controller, String text) {
  final value = controller.value;
  final sel = value.selection;
  final start = sel.isValid ? sel.start : value.text.length;
  final end = sel.isValid ? sel.end : value.text.length;
  final newText = value.text.replaceRange(start, end, text);
  controller.value = value.copyWith(
    text: newText,
    selection: TextSelection.collapsed(offset: start + text.length),
    composing: TextRange.empty,
  );
}

/// The German character row above the keyboard (§3.3).
class UmlautKeyRow extends StatelessWidget {
  const UmlautKeyRow({required this.controller, this.focusNode, super.key});

  static const keys = ['ä', 'ö', 'ü', 'ß', 'Ä', 'Ö', 'Ü'];

  final TextEditingController controller;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final radius = BorderRadius.circular(StufeTokens.radiusSm);
    return Semantics(
      container: true,
      label: 'German letters',
      child: LayoutBuilder(
        builder: (context, box) {
          // The whole slot, gap included, is the tap target: seven keys are
          // ≥ 48 dp from a 336 dp row, and a narrower row scrolls (#10).
          final slot = box.hasBoundedWidth
              ? math.max(box.maxWidth / keys.length, StufeTokens.tapTarget)
              : StufeTokens.tapTarget;
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final k in keys)
                  SizedBox(
                    width: slot,
                    height: StufeTokens.tapTarget,
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        borderRadius: radius,
                        onTap: () {
                          insertAtCursor(controller, k);
                          focusNode?.requestFocus();
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Ink(
                            decoration: ShapeDecoration(
                              color: t.paperRaised,
                              shape: RoundedRectangleBorder(
                                borderRadius: radius,
                                side: BorderSide(color: t.rule),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                k,
                                semanticsLabel: S.insertLetter(k),
                                style: context.stufeText.lemma.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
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
        },
      ),
    );
  }
}
