import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';

/// Today · Learn · Library · Progress: a bottom bar on phones, a rail on
/// wide screens (tablets, unfolded foldables).
class ShellPage extends StatelessWidget {
  const ShellPage({required this.shell, super.key});

  final StatefulNavigationShell shell;

  static const _items = [
    (Icons.wb_sunny_outlined, Icons.wb_sunny, S.today),
    (Icons.stairs_outlined, Icons.stairs, S.learn),
    (Icons.menu_book_outlined, Icons.menu_book, S.library),
    (Icons.insights_outlined, Icons.insights, S.progress),
  ];

  void _go(int index) =>
      shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    final wide =
        MediaQuery.sizeOf(context).width >= StufeTokens.twoPaneBreakpoint;
    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: _go,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final (icon, selected, label) in _items)
                  NavigationRailDestination(
                    icon: Icon(icon),
                    selectedIcon: Icon(selected),
                    label: Text(label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: shell),
          ],
        ),
      );
    }
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: _go,
        destinations: [
          for (final (icon, selected, label) in _items)
            NavigationDestination(
              icon: Icon(icon),
              selectedIcon: Icon(selected),
              label: label,
            ),
        ],
      ),
    );
  }
}

/// The tab bodies, kept alive like an `IndexedStack`, but switching with a
/// short cross-fade instead of a cut (Material's fade-through for bottom
/// navigation; go_router's documented custom shell pattern).
///
/// Hidden tabs keep their state, get no taps, no focus and no TalkBack
/// (opacity 0 drops semantics), and have [TickerMode] off, which
/// `ReloadWhenShown` uses to know a tab is hidden.
class FadingBranches extends StatelessWidget {
  const FadingBranches({
    required this.currentIndex,
    required this.children,
    super.key,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : StufeTokens.normal;
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final (i, child) in children.indexed)
          AnimatedOpacity(
            opacity: i == currentIndex ? 1 : 0,
            duration: duration,
            curve: StufeTokens.easeOut,
            child: IgnorePointer(
              ignoring: i != currentIndex,
              child: ExcludeFocus(
                excluding: i != currentIndex,
                child: TickerMode(enabled: i == currentIndex, child: child),
              ),
            ),
          ),
      ],
    );
  }
}
