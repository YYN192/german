import 'dart:async';

import 'package:bloc/bloc.dart';

/// Signals that stored progress changed outside the screen that shows it
/// (a finished session, an imported backup, a reset), so Today, Learn,
/// Library and Progress reload instead of showing stale numbers.
final class ProgressChanges {
  final _controller = StreamController<void>.broadcast();

  Stream<void> get stream => _controller.stream;

  void notify() => _controller.add(null);

  Future<void> dispose() => _controller.close();
}

/// For cubits that show stored progress: reload on [ProgressChanges].
///
/// A screen that is not shown (another tab, or under a pushed page) is
/// only marked stale and reloads once when it is shown again, so a
/// finished session reloads the visible screen, not all four tabs at once
/// (W3). Screens report visibility through `ReloadWhenShown`; one that
/// never reports counts as shown and reloads at once.
mixin ReloadsOnProgressChange<S> on BlocBase<S> {
  StreamSubscription<void>? _changes;
  bool _shown = true;
  bool _stale = false;

  /// Call once from the constructor.
  void reloadOn(Stream<void>? changes) {
    _changes = changes?.listen((_) {
      if (isClosed) {
        return;
      }
      if (_shown) {
        unawaited(reload());
      } else {
        _stale = true;
      }
    });
  }

  void setShown({required bool shown}) {
    _shown = shown;
    if (shown && _stale && !isClosed) {
      _stale = false;
      unawaited(reload());
    }
  }

  Future<void> reload();

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }
}
