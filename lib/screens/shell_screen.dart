import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';

/// The five tabs. Each tab keeps its own screen stack and scroll position.
class ShellScreen extends StatelessWidget {
  const ShellScreen({super.key, required this.shell});

  final StatefulNavigationShell shell;

  void _onTap(int index) {
    HapticFeedback.selectionClick();
    // Tapping the open tab again jumps back to its first screen.
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    // watch: the Cart badge updates the moment any screen changes the cart.
    final cartCount = context.watch<CartProvider>().count;

    const tabs = [
      _Tab(Icons.home_outlined, Icons.home_rounded, 'Home'),
      _Tab(Icons.explore_outlined, Icons.explore_rounded, 'Explore'),
      _Tab(Icons.favorite_border_rounded, Icons.favorite_rounded, 'Saved'),
      _Tab(
        Icons.shopping_basket_outlined,
        Icons.shopping_basket_rounded,
        'Cart',
      ),
      _Tab(Icons.person_outline_rounded, Icons.person_rounded, 'Account'),
    ];

    return Scaffold(
      body: shell,
      // Like the iOS tab bar, labels grow only a little with big system text.
      bottomNavigationBar: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.15,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.surface,
            border: Border(top: BorderSide(color: palette.line)),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 66,
              child: Row(
                children: [
                  for (var i = 0; i < tabs.length; i++)
                    Expanded(
                      child: _TabButton(
                        key: Key('${tabs[i].label.toLowerCase()}Tab'),
                        tab: tabs[i],
                        badge: tabs[i].label == 'Cart' ? cartCount : 0,
                        selected: i == shell.currentIndex,
                        onTap: () => _onTap(i),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab {
  const _Tab(this.icon, this.activeIcon, this.label);

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    super.key,
    required this.tab,
    required this.badge,
    required this.selected,
    required this.onTap,
  });

  final _Tab tab;
  final int badge;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = selected ? palette.brand : palette.muted;

    return Semantics(
      button: true,
      selected: selected,
      label: badge > 0 ? '${tab.label}, $badge items' : tab.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ExcludeSemantics(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedScale(
                    scale: selected ? 1.08 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      selected ? tab.activeIcon : tab.icon,
                      size: 27,
                      color: color,
                    ),
                  ),
                  if (badge > 0)
                    Positioned(
                      right: -10,
                      top: -5,
                      child: _CountBadge(count: badge),
                    ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                tab.label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Peach badge that pops a little every time the number changes.
class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(count),
      tween: Tween(begin: 1.4, end: 1),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Container(
        constraints: const BoxConstraints(minWidth: 19),
        height: 19,
        padding: const EdgeInsets.symmetric(horizontal: 5),
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          color: AppColors.peach,
          shape: StadiumBorder(
            side: BorderSide(color: context.palette.surface, width: 2),
          ),
        ),
        child: Text(
          count > 99 ? '99+' : '$count',
          style: const TextStyle(
            color: AppColors.onPeach,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
