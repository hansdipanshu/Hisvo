import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';

/// Vertical category bar chart (legend + grid + rounded bars).
class HubCategoryBarChart extends StatelessWidget {
  const HubCategoryBarChart({
    super.key,
    required this.chartTitle,
    required this.values,
    required this.categoryLabels,
    required this.legendColors,
    this.totalAmount,
    this.footer = 'Compares values between categories',
  });

  final String chartTitle;
  final List<double> values;
  final List<String> categoryLabels;
  final List<Color> legendColors;
  final num? totalAmount;
  final String footer;

  static const demoValues = [8.0, 12.0, 16.0, 20.0];
  static const demoLabels = ['Item 1', 'Item 2', 'Item 3', 'Item 4'];

  static const salesLegendColors = [
    Color(0xFF9FE8F0),
    Color(0xFF5EC6E8),
    Color(0xFF2E9AE8),
    Color(0xFF0878E8),
  ];

  static const purchaseLegendColors = [
    Color(0xFFB8F0E8),
    Color(0xFF72D9C8),
    Color(0xFF3BB8A8),
    Color(0xFF1A8F7A),
  ];

  @override
  Widget build(BuildContext context) {
    final n = values.length.clamp(1, 4);
    final vals = values.take(n).toList();
    final labels = categoryLabels.take(n).toList();
    final colors = legendColors.take(n).toList();
    final maxVal = vals.fold<double>(20, (m, v) => v > m ? v : m);
    final maxY = maxVal <= 20 ? 20.0 : (maxVal * 1.15).ceilToDouble();
    final barWidth = MediaQuery.sizeOf(context).width < 360 ? 16.0 : 20.0;
    final topRadius = const Radius.circular(6);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          chartTitle,
          style: AppTextStyles.cardHeading().copyWith(fontSize: 18),
          textAlign: TextAlign.center,
        ),
        if (totalAmount != null) ...[
          const SizedBox(height: 4),
          Text(
            formatInr(totalAmount!),
            style: AppTextStyles.label(color: AppColors.primary),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < n; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: colors[i], shape: BoxShape.circle),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              groupsSpace: 18,
              maxY: maxY,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: maxY / 4,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: AppColors.border.withValues(alpha: 0.7),
                  strokeWidth: 1,
                ),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    interval: maxY / 4,
                    getTitlesWidget: (value, _) {
                      if (value < 0 || value > maxY) return const SizedBox.shrink();
                      return Text(
                        value.toInt().toString(),
                        style: AppTextStyles.label(color: AppColors.mutedText),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 22,
                    getTitlesWidget: (value, _) {
                      final i = value.toInt();
                      if (i < 0 || i >= labels.length) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          labels[i],
                          style: AppTextStyles.label(color: AppColors.secondaryText).copyWith(fontSize: 11),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: [
                for (var i = 0; i < n; i++)
                  BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: vals[i],
                        width: barWidth,
                        color: colors[i],
                        borderRadius: BorderRadius.vertical(top: topRadius),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          footer,
          style: AppTextStyles.bodySecondary(),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}