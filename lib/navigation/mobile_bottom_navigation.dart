import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_text_styles.dart';
import 'app_routes.dart';

enum MainNavItem { home, sales, purchases, accounts, reports, more }

class MobileBottomNavigation extends StatelessWidget {
  const MobileBottomNavigation({
    super.key,
    required this.current,
  });

  final MainNavItem current;

  String _routeFor(MainNavItem item) => switch (item) {
        MainNavItem.home => AppRoutes.home,
        MainNavItem.sales => AppRoutes.salesTab,
        MainNavItem.purchases => AppRoutes.purchasesTab,
        MainNavItem.accounts => AppRoutes.accountsTab,
        MainNavItem.reports => AppRoutes.reports,
        MainNavItem.more => AppRoutes.more,
      };

  @override
  Widget build(BuildContext context) {
    const items = [
      (MainNavItem.home, LucideIcons.home, 'Home'),
      (MainNavItem.sales, LucideIcons.shoppingBag, 'Sales'),
      (MainNavItem.purchases, LucideIcons.shoppingCart, 'Buy'),
      (MainNavItem.accounts, LucideIcons.landmark, 'Accounts'),
      (MainNavItem.reports, LucideIcons.barChart3, 'Reports'),
      (MainNavItem.more, LucideIcons.layoutGrid, 'More'),
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 16),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.navBar),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14102D50),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (final entry in items)
            _NavItem(
              icon: entry.$2,
              label: entry.$3,
              selected: current == entry.$1,
              compact: true,
              onTap: () => context.go(_routeFor(entry.$1)),
            ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.compact = false,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: selected ? (compact ? 8 : 16) : (compact ? 6 : 12),
          vertical: compact ? 8 : 10,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.darkNavy : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: compact ? 18 : 20,
              color: selected ? AppColors.white : AppColors.secondaryText,
            ),
            if (selected && compact) ...[
              const SizedBox(height: 2),
              Text(
                label,
                style: AppTextStyles.navLabel(color: AppColors.white).copyWith(fontSize: 9),
              ),
            ] else if (selected) ...[
              const SizedBox(width: 6),
              Text(label, style: AppTextStyles.navLabel(color: AppColors.white)),
            ],
          ],
        ),
      ),
    );
  }
}