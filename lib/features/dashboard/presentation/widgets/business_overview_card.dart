import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/dashboard_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/growth_pill.dart';
import 'three_bar_growth_chart.dart';

class BusinessOverviewCard extends StatelessWidget {
  const BusinessOverviewCard({
    super.key,
    required this.totalSales,
    required this.growthPercent,
    this.barHeights = const [0.38, 0.62, 0.90],
  });

  final num totalSales;
  final double growthPercent;
  final List<double> barHeights;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final amountSize = width < 360 ? 24.0 : 28.0;
    final chartWidth = (width * 0.38).clamp(108.0, 136.0);
    final chartHeight = width < 360 ? 108.0 : 118.0;

    return SizedBox(
      width: double.infinity,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.cardLarge),
          gradient: const LinearGradient(
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
            colors: [Color(0xFF041E3A), Color(0xFF063B6E), Color(0xFF0A508C)],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40073B70),
              blurRadius: 24,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.cardLarge),
          child: Stack(
            children: [
              Positioned(
                right: 12,
                bottom: 12,
                top: 16,
                child: SizedBox(
                  width: chartWidth,
                  height: chartHeight,
                  child: ThreeBarGrowthChart(heights: barHeights),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20, 22, chartWidth + 6, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Business Overview',
                      style: DashboardTypography.overviewTitle(
                        AppColors.white.withValues(alpha: 0.92),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: Text(
                        formatInr(totalSales),
                        style: DashboardTypography.overviewAmount(AppColors.white, amountSize),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Total Sales This Month',
                      style: DashboardTypography.overviewSubtitle(
                        AppColors.white.withValues(alpha: 0.72),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        GrowthPill(percent: growthPercent, onDarkBackground: true),
                        Text(
                          'vs Last Month',
                          style: DashboardTypography.overviewSubtitle(
                            AppColors.white.withValues(alpha: 0.65),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}