import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../dashboard/data/dashboard_models.dart';
import 'hub_category_bar_chart.dart';
import '../../../dashboard/data/hub_chart_period.dart';

/// Bar chart card with Weekly / Monthly / Yearly filter (Sales & Purchase hubs).
class HubChartCard extends StatefulWidget {
  const HubChartCard({
    super.key,
    required this.baseTotal,
    required this.bars,
    required this.sales,
    required this.legendColors,
    this.chartTitle = 'Bar chart',
  });

  final num baseTotal;
  final List<DashboardChartBar> bars;
  final bool sales;
  final List<Color> legendColors;
  final String chartTitle;

  @override
  State<HubChartCard> createState() => _HubChartCardState();
}

class _HubChartCardState extends State<HubChartCard> {
  HubChartPeriod _period = HubChartPeriod.monthly;

  @override
  Widget build(BuildContext context) {
    final series = HubChartPeriodData.resolve(
      period: _period,
      bars: widget.bars,
      sales: widget.sales,
    );
    final displayTotal = widget.baseTotal * series.totalMultiplier;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PeriodFilterRow(
          value: _period,
          onChanged: (p) => setState(() => _period = p),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: HubCategoryBarChart(
            chartTitle: widget.chartTitle,
            values: series.values,
            categoryLabels: series.categoryLabels,
            legendColors: widget.legendColors,
            totalAmount: displayTotal,
            footer: series.footer,
          ),
        ),
      ],
    );
  }
}

class _PeriodFilterRow extends StatelessWidget {
  const _PeriodFilterRow({
    required this.value,
    required this.onChanged,
  });

  final HubChartPeriod value;
  final ValueChanged<HubChartPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.inputBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: HubChartPeriod.values.map((p) {
          final selected = p == value;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Material(
                color: selected ? AppColors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(9),
                elevation: selected ? 1 : 0,
                shadowColor: const Color(0x22000000),
                child: InkWell(
                  onTap: () => onChanged(p),
                  borderRadius: BorderRadius.circular(9),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      p.shortLabel,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.label(
                        color: selected ? AppColors.primary : AppColors.secondaryText,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}