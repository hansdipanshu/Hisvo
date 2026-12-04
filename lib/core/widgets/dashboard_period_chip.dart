import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/dashboard_typography.dart';

class DashboardPeriodChip extends StatelessWidget {
  const DashboardPeriodChip({
    super.key,
    this.label = 'This Month',
    this.onTap,
  });

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: DashboardTypography.periodChip()),
              const SizedBox(width: 4),
              const Icon(LucideIcons.chevronDown, size: 16, color: AppColors.secondaryText),
            ],
          ),
        ),
      ),
    );
  }
}