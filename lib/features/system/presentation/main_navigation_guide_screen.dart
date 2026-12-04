import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/flow_scaffold.dart';

/// Section 16 — primary & secondary navigation reference.
class MainNavigationGuideScreen extends StatelessWidget {
  const MainNavigationGuideScreen({super.key});

  static const _primary = [
  'Dashboard',
  'Sales',
  'Purchases',
  'Inventory',
  'Accounts',
  'Reports',
  'More',
  ];

  static const _secondary = [
    'Customers',
    'Suppliers',
    'GST Management',
    'E-Way Bills',
    'Document Management',
    'Import / Export',
    'Notifications',
    'Help & Support',
    'Settings',
    'Profile',
  ];

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      title: 'Main navigation',
      subtitle: 'Section 16',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCard(
            child: Row(
              children: [
                const Icon(LucideIcons.map, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Bottom bar matches primary items; More holds secondary modules.',
                    style: AppTextStyles.bodySecondary(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Primary navigation', style: AppTextStyles.sectionHeading()),
          const SizedBox(height: 8),
          ..._primary.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(child: Text(item, style: AppTextStyles.body())),
            ),
          ),
          const SizedBox(height: 16),
          Text('More menu', style: AppTextStyles.sectionHeading()),
          const SizedBox(height: 8),
          ..._secondary.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(child: Text(item, style: AppTextStyles.body())),
            ),
          ),
        ],
      ),
    );
  }
}