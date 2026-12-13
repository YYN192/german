import 'dart:math' as math;

// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/theme/motion.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/theme/stufe_type.dart';
import 'package:stufe/core/widgets/gender_badge.dart';
import 'package:stufe/core/widgets/markup_text.dart';
import 'package:stufe/core/widgets/umlaut_key_row.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/practice/domain/entities/answer.dart';
import 'package:stufe/features/speech/presentation/widgets/speaker_button.dart';

/// Called by an exercise widget when the learner commits an answer.
typedef SubmitAnswerCallback = void Function(Answer answer);

/// Props shared by every exercise widget.
abstract class ExerciseWidget extends StatefulWidget {
  const ExerciseWidget({
    required this.onSubmit,
    required this.revealed,
    super.key,
  });

  final SubmitAnswerCallback onSubmit;

  /// True once the answer was checked (feedback phase): inputs lock and
  /// the right option is shown.
  final bool revealed;
}

/// A small caption above the prompt ("What does it mean?").
class Instruction extends StatelessWidget {
  const Instruction(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: StufeTokens.md),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// A German style for rich text and input fields, which cannot use
/// `GermanText`: the role's serif, with optional colour and weight.
TextStyle germanStyle(
  BuildContext context,
  GermanRole role, {
  Color? color,
  FontWeight? weight,
}) => GermanText.resolve(
  context,
  role: role,
  style: TextStyle(color: color, fontWeight: weight),
);

/// The big German prompt word, with its article badge and ▶.
class PromptWord extends StatelessWidget {
  const PromptWord(
    this.text, {
    this.gender,
    this.pluralOnly = false,
    this.showBadge = false,
    this.speak,
    this.subtitle,
    super.key,
  });

  final String text;
  final Gender? gender;
  final bool pluralOnly;
  final bool showBadge;
  final String? speak;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: StufeTokens.md,
          runSpacing: StufeTokens.sm,
          children: [
            if (showBadge)
              GenderBadge(
                gender: gender,
                plural: pluralOnly,
                size: GenderBadgeSize.large,
              ),
            GermanText(
              text,
              role: GermanRole.hero,
              textAlign: TextAlign.center,
            ),
            if (speak != null) SpeakerButton(speak!),
          ],
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.only(top: StufeTokens.sm),
            child: Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: context.tokens.inkMuted,
              ),
            ),
          ),
      ],
    );
  }
}

/// Layout: a scrollable prompt area and an optional answer bar that stays
/// above the keyboard (§10).
class ExerciseLayout extends StatelessWidget {
  const ExerciseLayout({
    required this.prompt,
    this.choices,
    this.bottom,
    super.key,
  });

  final Widget prompt;

  /// Answer options. They sit at the bottom of the scroll area when it has
  /// room, so they stay in the same place whatever the prompt's height,
  /// and scroll with the prompt when it does not (Tapworthy TW-03, TW-05).
  final Widget? choices;
  final Widget? bottom;

  static const _padding = EdgeInsets.fromLTRB(
    StufeTokens.lg,
    StufeTokens.xl,
    StufeTokens.lg,
    StufeTokens.lg,
  );

  @override
  Widget build(BuildContext context) {
    final choices = this.choices;
    return Column(
      children: [
        Expanded(
          child: choices == null
              ? SingleChildScrollView(padding: _padding, child: prompt)
              : LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    padding: _padding,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: math.max(
                          0,
                          box.maxHeight - _padding.vertical,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          prompt,
                          Padding(
                            padding: const EdgeInsets.only(top: StufeTokens.xl),
                            child: choices,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
        if (bottom != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              StufeTokens.lg,
              0,
              StufeTokens.lg,
              StufeTokens.md,
            ),
            child: bottom,
          ),
      ],
    );
  }
}

/// Text field + German key row + Check (+ optional Hint).
class TypedAnswerBar extends StatefulWidget {
  static const checkKey = Key('typed-answer-check');
  static const dontKnowKey = Key('typed-answer-dont-know');

  const TypedAnswerBar({
    required this.onCheck,
    this.hintMask,
    this.onHint,
    this.label = S.typeHere,
    this.autofocus = true,
    super.key,
  });

  /// Called with the typed text and how many hints were used.
  final void Function(String text, int hintsUsed) onCheck;

  /// Revealed by the Hint button (e.g. `d__ K___`).
  final String? hintMask;
  final VoidCallback? onHint;
  final String label;
  final bool autofocus;

  @override
  State<TypedAnswerBar> createState() => _TypedAnswerBarState();
}

class _TypedAnswerBarState extends State<TypedAnswerBar> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  int _hints = 0;
  bool _showMask = false;

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _check() {
    if (_controller.text.trim().isEmpty) {
      _focus.requestFocus();
      return;
    }
    widget.onCheck(_controller.text, _hints);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_showMask && widget.hintMask != null)
          Padding(
            padding: const EdgeInsets.only(bottom: StufeTokens.sm),
            child: Semantics(
              label: 'Hint: ${widget.hintMask}',
              child: GermanText(
                widget.hintMask!,
                role: GermanRole.lemma,
                textAlign: TextAlign.center,
                style: TextStyle(
                  letterSpacing: 3,
                  color: context.tokens.inkMuted,
                ),
              ),
            ),
          ),
        // Grades as wrong and shows the answer (DECISIONS 2026-12-01). Kept
        // away from Check, as a slip here costs a wrong grade (TW-04, TW-12).
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            key: TypedAnswerBar.dontKnowKey,
            onPressed: () => widget.onCheck('', _hints),
            child: const Text(S.dontKnow),
          ),
        ),
        TextField(
          controller: _controller,
          focusNode: _focus,
          autofocus: widget.autofocus,
          autocorrect: false,
          enableSuggestions: false,
          textCapitalization: TextCapitalization.none,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _check(),
          style: context.stufeText.body,
          decoration: InputDecoration(
            labelText: widget.label,
            // Says what to do where the user looks (Designing Interfaces,
            // Input Prompt); Check stays off until there is an answer.
            hintText: S.typeAnswerPrompt,
            suffixIcon: widget.hintMask == null
                ? null
                : IconButton(
                    tooltip: S.hint,
                    icon: const Icon(Icons.lightbulb_outline),
                    onPressed: _showMask
                        ? null
                        : () {
                            setState(() {
                              _hints++;
                              _showMask = true;
                            });
                            widget.onHint?.call();
                          },
                  ),
          ),
        ),
        const SizedBox(height: StufeTokens.sm),
        UmlautKeyRow(controller: _controller, focusNode: _focus),
        const SizedBox(height: StufeTokens.sm),
        ValueListenableBuilder(
          valueListenable: _controller,
          builder: (context, value, _) => FilledButton(
            key: TypedAnswerBar.checkKey,
            onPressed: value.text.trim().isEmpty ? null : _check,
            child: const Text(S.check),
          ),
        ),
      ],
    );
  }
}

enum ChoiceState { idle, pickedCorrect, pickedWrong, revealCorrect, dimmed }

/// One multiple-choice option (≥ 48 dp, state shown by colour + icon). It
/// sits on a thicker bottom edge like a key, sinks a little when pressed,
/// and fades between states in [StufeTokens.normal] (brief §2: at most
/// 250 ms).
class ChoiceButton extends StatefulWidget {
  const ChoiceButton({
    required this.child,
    required this.onTap,
    this.state = ChoiceState.idle,
    super.key,
  });

  /// Also TalkBack's label: German text in it keeps its German locale.
  final Widget child;
  final VoidCallback? onTap;
  final ChoiceState state;

  @override
  State<ChoiceButton> createState() => _ChoiceButtonState();
}

class _ChoiceButtonState extends State<ChoiceButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (
      Color border,
      Color fill,
      IconData? icon,
      Color? iconColor,
    ) = switch (widget.state) {
      ChoiceState.idle ||
      ChoiceState.dimmed => (t.rule, t.paperRaised, null, null),
      ChoiceState.pickedCorrect || ChoiceState.revealCorrect => (
        t.correct,
        t.correctContainer,
        Icons.check_circle,
        t.correct,
      ),
      ChoiceState.pickedWrong => (
        t.wrong,
        t.wrongContainer,
        Icons.cancel,
        t.wrong,
      ),
    };
    final radius = BorderRadius.circular(StufeTokens.radiusMd);
    final edge = _pressed ? 1.5 : 4.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: StufeTokens.sm + 2),
      child: Semantics(
        button: true,
        // Locked after Check: TalkBack says "disabled", not "double-tap".
        enabled: widget.onTap != null,
        value: choiceStateSemantics(widget.state),
        child: ShakeWhen(
          active: widget.state == ChoiceState.pickedWrong,
          child: SettleWhen(
            active: widget.state == ChoiceState.pickedCorrect,
            child: AnimatedContainer(
              duration: StufeTokens.normal,
              curve: StufeTokens.easeOut,
              transform: Matrix4.translationValues(0, 4 - edge, 0),
              decoration: BoxDecoration(
                color: fill,
                borderRadius: radius,
                border: Border(
                  top: BorderSide(color: border, width: 1.5),
                  left: BorderSide(color: border, width: 1.5),
                  right: BorderSide(color: border, width: 1.5),
                  bottom: BorderSide(color: border, width: edge),
                ),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  borderRadius: radius,
                  onTap: widget.onTap,
                  onHighlightChanged: (v) => setState(() => _pressed = v),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: StufeTokens.tapTarget + 8,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: StufeTokens.lg,
                        vertical: StufeTokens.md,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: AnimatedOpacity(
                              duration: StufeTokens.normal,
                              opacity: widget.state == ChoiceState.dimmed
                                  ? 0.55
                                  : 1,
                              child: widget.child,
                            ),
                          ),
                          if (icon != null) Icon(icon, color: iconColor),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A sentence with a gap, for TalkBack: "Er hat blank Computer." (#10).
AttributedString gapLabel(String before, String after) => mixedLabel([
  if (before.trim().isNotEmpty) ...[De(before.trim()), ' '],
  S.blank,
  if (after.trim().isNotEmpty) ...[' ', De(after.trim())],
]);

/// "Der Vogel singt., highlighted Der Vogel": what an underline shows.
AttributedString highlightLabel(String text, String part) =>
    mixedLabel([De(text), ', ${S.highlightedLabel} ', De(part)]);

/// What a choice's colour and icon say, for TalkBack (#10).
String? choiceStateSemantics(ChoiceState state) => switch (state) {
  ChoiceState.pickedCorrect || ChoiceState.revealCorrect => S.choiceCorrect,
  ChoiceState.pickedWrong => S.choiceWrong,
  ChoiceState.idle || ChoiceState.dimmed => null,
};

/// Maps a picked/revealed state for option [i].
ChoiceState choiceStateFor(
  int i, {
  int? picked,
  required int correct,
  required bool revealed,
}) {
  if (!revealed) {
    return ChoiceState.idle;
  }
  if (i == picked) {
    return i == correct ? ChoiceState.pickedCorrect : ChoiceState.pickedWrong;
  }
  if (i == correct) {
    return ChoiceState.revealCorrect;
  }
  return ChoiceState.dimmed;
}

/// The learner's memory hook, shown wherever the item appears (§4.7).
class MnemonicLine extends StatelessWidget {
  const MnemonicLine(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      label: 'Your memory hook: $text',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lightbulb_outline, size: 18, color: t.almost),
          const SizedBox(width: 6),
          Flexible(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
