import 'dart:async';

// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  void _go(int index) {
    if (index != shell.currentIndex) {
      unawaited(HapticFeedback.selectionClick());
    }
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  /// One icon widget per tab: Material hard-cuts between `icon` and
  /// `selectedIcon`, so the swap is animated here and `selectedIcon` is unset.
  Widget _icon(int i, bool selected) {
    final (outlined, filled, _) = _items[i];
    return _TabIcon(selected: selected, outlined: outlined, filled: filled);
  }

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
                for (final (i, item) in _items.indexed)
                  NavigationRailDestination(
                    icon: _icon(i, i == shell.currentIndex),
                    label: Text(item.$3),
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
        // Material's default is 500 ms, which feels slow next to the icon pop.
        animationDuration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : StufeTokens.slow,
        destinations: [
          for (final (i, item) in _items.indexed)
            NavigationDestination(
              icon: _icon(i, i == shell.currentIndex),
              label: item.$3,
            ),
        ],
      ),
    );
  }
}

/// The tab icon: outlined when idle, filled when selected, with a short pop
/// (scale with a small overshoot plus a fade) instead of a cut.
class _TabIcon extends StatelessWidget {
  const _TabIcon({
    required this.selected,
    required this.outlined,
    required this.filled,
  });

  final bool selected;
  final IconData outlined;
  final IconData filled;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: reduced ? Duration.zero : StufeTokens.normal,
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: StufeTokens.easeOut,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(scale: animation, child: child),
      ),
      child: Icon(selected ? filled : outlined, key: ValueKey(selected)),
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
