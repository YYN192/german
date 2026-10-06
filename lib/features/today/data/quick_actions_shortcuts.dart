import 'package:quick_actions/quick_actions.dart';

import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/features/today/domain/services/app_shortcuts.dart';

/// The launcher shortcut through `quick_actions` (flutter.dev): Android
/// App Shortcuts, no permission, offline.
final class QuickActionsShortcuts implements AppShortcuts {
  QuickActionsShortcuts([QuickActions? plugin])
    : _plugin = plugin ?? const QuickActions();

  final QuickActions _plugin;

  @override
  Future<void> install(void Function(String type) onAction) async {
    await _plugin.initialize(onAction);
    await _plugin.setShortcutItems(const [
      ShortcutItem(
        type: fiveMinutesShortcut,
        localizedTitle: S.btnFive,
        icon: 'ic_shortcut_five',
      ),
    ]);
  }
}
