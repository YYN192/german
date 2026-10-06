/// Launcher shortcuts (long-press the app icon). Android only; a no-op
/// elsewhere and in tests.
abstract interface class AppShortcuts {
  /// Registers the shortcuts and calls [onAction] with a shortcut's type
  /// when the app is opened through it (also on a cold start).
  Future<void> install(void Function(String type) onAction);
}

final class NoShortcuts implements AppShortcuts {
  const NoShortcuts();

  @override
  Future<void> install(void Function(String type) onAction) async {}
}

/// "Just 5 minutes": about five minutes of due reviews.
const fiveMinutesShortcut = 'five_minutes';
