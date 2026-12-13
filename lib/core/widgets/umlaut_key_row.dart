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
    return Semantics(
      container: true,
      label: 'German letters',
      child: Row(
        children: [
          for (final k in keys)
            Expanded(
              child: Padding(
                // 1 dp a side keeps seven keys ≥ 48 dp wide on a 390 dp
                // screen (2 dp left them at 47.1, #10).
                padding: const EdgeInsets.symmetric(horizontal: 1),
                child: Material(
                  color: t.paperRaised,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(StufeTokens.radiusSm),
                    side: BorderSide(color: t.rule),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(StufeTokens.radiusSm),
                    onTap: () {
                      insertAtCursor(controller, k);
                      focusNode?.requestFocus();
                    },
                    child: SizedBox(
                      height: StufeTokens.tapTarget,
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
  }
}
