import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/shell_layout.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/quick_action_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../dashboard/data/dashboard_models.dart';
import 'hub_chart_card.dart';

class HubTabWithChart extends StatelessWidget {
  const HubTabWithChart({
    super.key,
    required this.screenTitle,
    required this.subtitle,
    required this.legendColors,
    required this.baseTotal,
    required this.bars,
    required this.sales,
    required this.quickActions,
    this.trailingTextButton,
    this.onTrailingTap,
  });

  final String screenTitle;
  final String subtitle;
  final List<Color> legendColors;
  final num baseTotal;
  final List<DashboardChartBar> bars;
  final bool sales;
  final List<({IconData icon, String label, VoidCallback onTap})> quickActions;
  final String? trailingTextButton;
  final VoidCallback? onTrailingTap;

  @override
  Widget build(BuildContext context) {
    final chartHeight = MediaQuery.sizeOf(context).height * 0.46;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: ShellLayout.contentPadding(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(screenTitle, style: AppTextStyles.screenHeading()),
                  const SizedBox(height: 6),
                  Text(subtitle, style: AppTextStyles.bodySecondary()),
                ],
              ),
            ),
            Padding(
              padding: ShellLayout.contentPadding(context).copyWith(top: 0),
              child: SizedBox(
                height: chartHeight,
                child: AppCard(
                  padding: const EdgeInsets.all(12),
                  child: HubChartCard(
                    baseTotal: baseTotal,
                    bars: bars,
                    sales: sales,
                    legendColors: legendColors,
                  ),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: ShellLayout.contentPadding(context).copyWith(top: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SectionHeader(title: 'Quick access'),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        for (var i = 0; i < quickActions.length; i++) ...[
                          if (i > 0) const SizedBox(width: 12),
                          Expanded(
                            child: AspectRatio(
                              aspectRatio: 1.35,
                              child: QuickActionCard(
                                icon: quickActions[i].icon,
                                label: quickActions[i].label,
                                onTap: quickActions[i].onTap,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (trailingTextButton != null && onTrailingTap != null) ...[
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: onTrailingTap,
                        child: Text(trailingTextButton!),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}