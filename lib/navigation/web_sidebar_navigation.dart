import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import 'app_routes.dart';
import 'mobile_bottom_navigation.dart';

class WebSidebarNavigation extends StatelessWidget {
  const WebSidebarNavigation({
    super.key,
    required this.current,
  });

  final MainNavItem current;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 248,
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text('HISVO', style: AppTextStyles.dashboardHeading()),
          ),
          _SidebarItem(
            icon: LucideIcons.home,
            label: 'Dashboard',
            selected: current == MainNavItem.home,
            onTap: () => context.go(AppRoutes.home),
          ),
          _SidebarItem(
            icon: LucideIcons.shoppingBag,
            label: 'Sales',
            selected: current == MainNavItem.sales,
            onTap: () => context.go(AppRoutes.salesTab),
          ),
          _SidebarItem(
            icon: LucideIcons.shoppingCart,
            label: 'Purchases',
            selected: current == MainNavItem.purchases,
            onTap: () => context.go(AppRoutes.purchasesTab),
          ),
          _SidebarItem(
            icon: LucideIcons.landmark,
            label: 'Accounts',
            selected: current == MainNavItem.accounts,
            onTap: () => context.go(AppRoutes.accountsTab),
          ),
          _SidebarItem(
            icon: LucideIcons.barChart3,
            label: 'Reports',
            selected: current == MainNavItem.reports,
            onTap: () => context.go(AppRoutes.reports),
          ),
          const Divider(height: 24, indent: 16, endIndent: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text('More', style: AppTextStyles.label().copyWith(color: AppColors.mutedText)),
          ),
          _SidebarItem(
            icon: LucideIcons.layoutGrid,
            label: 'All modules',
            selected: current == MainNavItem.more,
            onTap: () => context.go(AppRoutes.more),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        tileColor: selected ? AppColors.lightBlue : null,
        leading: Icon(icon, color: selected ? AppColors.primary : AppColors.secondaryText),
        title: Text(
          label,
          style: AppTextStyles.body().copyWith(
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? AppColors.primary : AppColors.primaryText,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}