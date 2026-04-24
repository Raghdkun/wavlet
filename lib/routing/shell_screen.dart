import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_dimens.dart';
import '../core/theme/app_typography.dart';

class ShellScreen extends StatelessWidget {
  final Widget child;

  const ShellScreen({super.key, required this.child});

  static int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/income')) return 1;
    if (location.startsWith('/expenses')) return 2;
    if (location.startsWith('/analytics')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final index = _currentIndex(context);
    return Container(
      color: AppColors.deepNavy,
      child: Column(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: KeyedSubtree(key: ValueKey(index), child: child),
            ),
          ),
          _BottomNav(currentIndex: index),
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int currentIndex;

  const _BottomNav({required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom + AppDimens.p8,
        top: AppDimens.p12,
      ),
      decoration: const BoxDecoration(
        color: AppColors.cardDark,
        border: Border(top: BorderSide(color: AppColors.divider, width: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            icon: Iconsax.home_2,
            label: 'Home',
            isActive: currentIndex == 0,
            onTap: () => GoRouter.of(context).go('/dashboard'),
          ),
          _NavItem(
            icon: Iconsax.wallet_add,
            label: 'Income',
            isActive: currentIndex == 1,
            onTap: () => GoRouter.of(context).go('/income'),
          ),
          _NavItem(
            icon: Iconsax.wallet_minus,
            label: 'Expenses',
            isActive: currentIndex == 2,
            onTap: () => GoRouter.of(context).go('/expenses'),
          ),
          _NavItem(
            icon: Iconsax.chart_2,
            label: 'Analytics',
            isActive: currentIndex == 3,
            onTap: () => GoRouter.of(context).go('/analytics'),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.aquaCyan.withValues(alpha: 0.15)
                    : const Color(0x00000000),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: AppDimens.iconMedium,
                color: isActive ? AppColors.aquaCyan : AppColors.textTertiary,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 250),
              style: AppTypography.labelSmall.copyWith(
                color: isActive ? AppColors.aquaCyan : AppColors.textTertiary,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}
