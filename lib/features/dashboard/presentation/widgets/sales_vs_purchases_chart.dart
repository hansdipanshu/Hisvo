import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/dashboard_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../data/dashboard_models.dart';

class SalesVsPurchasesChart extends StatelessWidget {
  const SalesVsPurchasesChart({
    super.key,
    required this.salesAmount,
    required this.purchasesAmount,
    required this.bars,
  });

  final num salesAmount;
  final num purchasesAmount;
  final List<DashboardChartBar> bars;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final barWidth = width < 360 ? 14.0 : 17.0;
    final chartHeight = width < 360 ? 156.0 : 172.0;
    final topRadius = Radius.circular(barWidth * 0.55);
    final salesCount = bars.where((b) => b.isSales).length;
    final purchaseCount = bars.length - salesCount;
    final barGroups = <BarChartGroupData>[];
    var salesIndex = 0;
    var purchaseIndex = 0;
    for (var i = 0; i < bars.length; i++) {
      final rodColor = bars[i].isSales
          ? Color.lerp(
              const Color(0xFF9DCEF6),
              AppColors.deepNavy,
              salesCount > 1 ? salesIndex / (salesCount - 1) : 1.0,
            )!
          : Color.lerp(
              const Color(0xFFE8F4FD),
              const Color(0xFF6EB5E8),
              purchaseCount > 1 ? purchaseIndex / (purchaseCount - 1) : 1.0,
            )!;
      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: bars[i].height,
              width: barWidth,
              color: rodColor,
              borderRadius: BorderRadius.vertical(top: topRadius),
            ),
          ],
        ),
      );
      if (bars[i].isSales) {
        salesIndex++;
      } else {
        purchaseIndex++;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: _LegendDot(color: AppColors.chartSales, label: 'Sales', amount: salesAmount),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _LegendDot(color: AppColors.chartPurchases, label: 'Purchases', amount: purchasesAmount),
            ),
          ],
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          height: chartHeight,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              groupsSpace: 6,
              maxY: 1,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: 0.25,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: AppColors.border.withValues(alpha: 0.55),
                  strokeWidth: 1,
                ),
              ),
              borderData: FlBorderData(show: false),
              titlesData: const FlTitlesData(show: false),
              barGroups: barGroups,
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
    required this.amount,
  });

  final Color color;
  final String label;
  final num amount;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: DashboardTypography.chartLegendTitle()),
              const SizedBox(height: 2),
              FittedBox(
                alignment: Alignment.centerLeft,
                fit: BoxFit.scaleDown,
                child: Text(formatInr(amount), style: DashboardTypography.chartLegendAmount()),
              ),
            ],
          ),
        ),
      ],
    );
  }
}