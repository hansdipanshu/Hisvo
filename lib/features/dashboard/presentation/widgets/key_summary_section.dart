import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/dashboard_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/dashboard_period_selector.dart';
import '../../data/hub_chart_period.dart';
import '../../../../core/widgets/trend_indicator.dart';
import '../../data/dashboard_models.dart';

class KeySummarySection extends StatelessWidget {
  const KeySummarySection({
    super.key,
    required this.metrics,
    required this.period,
    required this.onPeriodChanged,
    this.onMetricTap,
  });

  final List<DashboardSummaryMetric> metrics;
  final HubChartPeriod period;
  final ValueChanged<HubChartPeriod> onPeriodChanged;
  final void Function(int index)? onMetricTap;

  IconData _iconFor(String name) => switch (name) {
        'shopping_bag' => LucideIcons.shoppingBag,
        'shopping_cart' => LucideIcons.shoppingCart,
        'users' => LucideIcons.users,
        'truck' => LucideIcons.truck,
        _ => LucideIcons.circle,
      };

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final useTwoByTwo = width < 320;

    return SizedBox(
      width: double.infinity,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.card),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF4F9FF),
              Color(0xFFE3EEFB),
              Color(0xFFD2E4F8),
            ],
            stops: [0.0, 0.45, 1.0],
          ),
          border: Border.all(color: const Color(0xFFB8D4F0).withValues(alpha: 0.55)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x12102D50),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        padding: EdgeInsets.fromLTRB(16, 16, 16, useTwoByTwo ? 16 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Key Summary',
                    style: DashboardTypography.sectionTitle(),
                  ),
                ),
                DashboardPeriodSelector(value: period, onChanged: onPeriodChanged),
              ],
            ),
            SizedBox(height: useTwoByTwo ? 12 : 18),
            if (useTwoByTwo)
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 14,
                crossAxisSpacing: 10,
                childAspectRatio: 1.12,
                children: [
                  for (var i = 0; i < metrics.length; i++)
                    _MetricTile(
                      metric: metrics[i],
                      amountOverride: metrics[i].amount * period.totalMultiplier,
                      icon: _iconFor(metrics[i].iconName),
                      compact: true,
                      onTap: onMetricTap == null ? null : () => onMetricTap!(i),
                    ),
                ],
              )
            else
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < metrics.length; i++) ...[
                      if (i > 0)
                        Container(
                          width: 1,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          color: AppColors.border.withValues(alpha: 0.75),
                        ),
                      Expanded(
                        child: _MetricTile(
                          metric: metrics[i],
                          amountOverride: metrics[i].amount * period.totalMultiplier,
                          icon: _iconFor(metrics[i].iconName),
                          onTap: onMetricTap == null ? null : () => onMetricTap!(i),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.metric,
    required this.amountOverride,
    required this.icon,
    this.compact = false,
    this.onTap,
  });

  final DashboardSummaryMetric metric;
  final num amountOverride;
  final IconData icon;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final iconSize = compact ? 24.0 : 26.0;
    final titleSize = compact ? 11.0 : 12.0;
    final amountSize = compact ? 13.5 : 15.0;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: compact ? 4 : 6, vertical: 6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.primary, size: iconSize),
            const SizedBox(height: 8),
            Text(
              metric.title,
              style: DashboardTypography.metricLabel(titleSize),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                formatInr(amountOverride),
                style: DashboardTypography.metricAmount(amountSize),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 6),
            TrendIndicator(
              percent: metric.changePercent,
              invertColors: metric.invertTrend,
              compact: true,
            ),
          ],
        ),
      ),
    );
  }
}