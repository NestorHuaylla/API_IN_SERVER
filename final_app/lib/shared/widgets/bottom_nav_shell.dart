import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/router/app_router.dart';

class BottomNavShell extends StatelessWidget {
  final Widget child;

  const BottomNavShell({super.key, required this.child});

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    if (location.startsWith(AppRouter.products)) return 1;
    if (location.startsWith(AppRouter.news)) return 2;
    if (location.startsWith(AppRouter.places)) return 3;
    if (location.startsWith(AppRouter.games)) return 4;
    return 0;
  }

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go(AppRouter.home);
        break;
      case 1:
        context.go(AppRouter.products);
        break;
      case 2:
        context.go(AppRouter.news);
        break;
      case 3:
        context.go(AppRouter.places);
        break;
      case 4:
        context.go(AppRouter.games);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _currentIndex(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        color: AppColors.darkBackground,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 78,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavIcon(
                  icon: Icons.home_filled,
                  selected: currentIndex == 0,
                  onTap: () => _onTap(context, 0),
                ),
                _NavIcon(
                  icon: Icons.search_rounded,
                  selected: currentIndex == 1,
                  onTap: () => _onTap(context, 1),
                ),
                _NavIcon(
                  icon: Icons.chat_bubble_outline_rounded,
                  selected: currentIndex == 2,
                  onTap: () => _onTap(context, 2),
                ),
                _NavIcon(
                  icon: Icons.location_on_outlined,
                  selected: currentIndex == 3,
                  onTap: () => _onTap(context, 3),
                ),
                _NavIcon(
                  icon: Icons.change_history_rounded,
                  selected: currentIndex == 4,
                  onTap: () => _onTap(context, 4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _NavIcon({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 56,
        height: 56,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: selected ? 48 : 40,
            height: selected ? 40 : 36,
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.primary.withValues(alpha: 0.18)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
              border: selected
                  ? Border.all(color: AppColors.primary.withValues(alpha: 0.45))
                  : null,
            ),
            child: Icon(
              icon,
              color: selected ? AppColors.primary : AppColors.textSecondary,
              size: selected ? 29 : 25,
            ),
          ),
        ),
      ),
    );
  }
}
