import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../features/dashboard/data/hub_chart_period.dart';
import '../theme/app_colors.dart';
import '../theme/dashboard_typography.dart';

/// Tappable period chip — Weekly / Monthly / Yearly (home dashboard & summaries).
class DashboardPeriodSelector extends StatelessWidget {
  const DashboardPeriodSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final HubChartPeriod value;
  final ValueChanged<HubChartPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<HubChartPeriod>(
      initialValue: value,
      onSelected: onChanged,
      offset: const Offset(0, 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (context) => HubChartPeriod.values
          .map(
            (p) => PopupMenuItem(
              value: p,
              child: Text(
                p.shortLabel,
                style: DashboardTypography.periodChip().copyWith(
                  color: p == value ? AppColors.primary : AppColors.primaryText,
                  fontWeight: p == value ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          )
          .toList(),
      child: Material(
        color: AppColors.white,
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
              Text(value.shortLabel, style: DashboardTypography.periodChip()),
              const SizedBox(width: 4),
              const Icon(LucideIcons.chevronDown, size: 16, color: AppColors.secondaryText),
            ],
          ),
        ),
      ),
    );
  }
}