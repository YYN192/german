import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:stufe/core/events/progress_changes.dart';

/// Tells the screen's [C] cubit whether the screen is shown, so a hidden
/// one reloads when it comes back instead of on every change.
///
/// Uses [TickerMode]: the tab shell turns it off for inactive tabs, and
/// the navigator for pages covered by another route (a running session).
class ReloadWhenShown<C extends ReloadsOnProgressChange<Object?>>
    extends StatefulWidget {
  const ReloadWhenShown({required this.child, super.key});

  final Widget child;

  @override
  State<ReloadWhenShown<C>> createState() => _ReloadWhenShownState<C>();
}

class _ReloadWhenShownState<C extends ReloadsOnProgressChange<Object?>>
    extends State<ReloadWhenShown<C>> {
  ValueListenable<TickerModeData>? _tickerMode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final mode = TickerMode.getValuesNotifier(context);
    if (mode != _tickerMode) {
      _tickerMode?.removeListener(_report);
      _tickerMode = mode..addListener(_report);
      _report();
    }
  }

  void _report() {
    // Visibility changes during a build; a reload it triggers must not
    // emit before that build is done.
    scheduleMicrotask(() {
      if (mounted) {
        context.read<C>().setShown(shown: _tickerMode!.value.enabled);
      }
    });
  }

  @override
  void dispose() {
    _tickerMode?.removeListener(_report);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
