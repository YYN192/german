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
mixin ReloadsOnProgressChange<S> on BlocBase<S> {
  StreamSubscription<void>? _changes;

  /// Call once from the constructor.
  void reloadOn(Stream<void>? changes) {
    _changes = changes?.listen((_) {
      if (!isClosed) {
        unawaited(reload());
      }
    });
  }

  Future<void> reload();

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }
}
