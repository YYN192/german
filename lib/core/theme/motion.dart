import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:stufe/core/theme/stufe_tokens.dart';

/// The app's small set of feedback motions, built on `flutter_animate`.
/// Each one confirms something the learner did and is over within
/// [StufeTokens.slow]; none plays when the system asks for reduced motion
/// (DECISIONS → "Motion, vibration and sound").

bool _still(BuildContext context) => MediaQuery.disableAnimationsOf(context);

/// One small horizontal shake when [active] turns true: it points at the
/// wrong answer. Only the answer moves, never the screen, so the correct
/// form stays still while it is read.
class ShakeWhen extends StatelessWidget {
  const ShakeWhen({
    required this.active,
    required this.child,
    this.delay = Duration.zero,
    super.key,
  });

  final bool active;
  final Widget child;

  /// Lets something arrive first (the feedback panel slides in).
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    if (_still(context)) {
      return child;
    }
    return child
        .animate(target: active ? 1 : 0)
        .shakeX(delay: delay, duration: StufeTokens.slow, amount: 6);
  }
}

/// A short swell and settle (to 106% and back, no overshoot) when [active]
/// turns true: a right answer.
class SettleWhen extends StatelessWidget {
  const SettleWhen({required this.active, required this.child, super.key});

  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (_still(context)) {
      return child;
    }
    return child
        .animate(target: active ? 1 : 0)
        .scaleXY(
          end: 1.06,
          duration: StufeTokens.fast ~/ 2,
          curve: StufeTokens.easeOut,
        )
        .then()
        .scaleXY(
          end: 1 / 1.06,
          duration: StufeTokens.fast,
          curve: StufeTokens.easeOut,
        );
  }
}

/// Swells and settles each time [value] changes after the first build:
/// a number that just grew (XP, the streak).
class SettleOnChange extends StatefulWidget {
  const SettleOnChange({required this.value, required this.child, super.key});

  final Object value;
  final Widget child;

  @override
  State<SettleOnChange> createState() => _SettleOnChangeState();
}

class _SettleOnChangeState extends State<SettleOnChange> {
  late final Object _first = widget.value;

  @override
  Widget build(BuildContext context) {
    if (_still(context)) {
      return widget.child;
    }
    return widget.child
        .animate(key: ValueKey(widget.value), autoPlay: widget.value != _first)
        .scaleXY(
          end: 1.12,
          duration: StufeTokens.fast ~/ 2,
          curve: StufeTokens.easeOut,
        )
        .then()
        .scaleXY(
          end: 1 / 1.12,
          duration: StufeTokens.fast,
          curve: StufeTokens.easeOut,
        );
  }
}

/// The [index]th item of a list that appears once (the session summary):
/// fades in and rises 8 dp, 40 ms after the one before.
extension Entrance on Widget {
  Widget entrance(BuildContext context, int index) {
    if (_still(context)) {
      return this;
    }
    // Effect delays, not `animate(delay:)`: that one starts a timer.
    final delay = Duration(milliseconds: 40 * index);
    return animate()
        .fadeIn(
          delay: delay,
          duration: StufeTokens.normal,
          curve: StufeTokens.easeOut,
        )
        .moveY(
          delay: delay,
          begin: 8,
          end: 0,
          duration: StufeTokens.normal,
          curve: StufeTokens.easeOut,
        );
  }
}
