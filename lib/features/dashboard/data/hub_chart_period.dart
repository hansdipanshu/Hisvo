import 'dashboard_models.dart';

enum HubChartPeriod { weekly, monthly, yearly }

extension HubChartPeriodLabel on HubChartPeriod {
  String get shortLabel => switch (this) {
        HubChartPeriod.weekly => 'Weekly',
        HubChartPeriod.monthly => 'Monthly',
        HubChartPeriod.yearly => 'Yearly',
      };

  double get totalMultiplier => switch (this) {
        HubChartPeriod.weekly => 0.28,
        HubChartPeriod.monthly => 1,
        HubChartPeriod.yearly => 10,
      };

  double get barHeightScale => switch (this) {
        HubChartPeriod.weekly => 0.72,
        HubChartPeriod.monthly => 1,
        HubChartPeriod.yearly => 1.08,
      };
}

class HubChartSeries {
  const HubChartSeries({
    required this.values,
    required this.categoryLabels,
    required this.footer,
    required this.totalMultiplier,
  });

  final List<double> values;
  final List<String> categoryLabels;
  final String footer;
  final double totalMultiplier;
}

abstract final class HubChartPeriodData {
  static HubChartSeries resolve({
    required HubChartPeriod period,
    required List<DashboardChartBar> bars,
    required bool sales,
  }) {
    final base = _barHeights(bars, sales: sales);
    final scaled = _scaleValues(base, period.barHeightScale);
    return switch (period) {
      HubChartPeriod.weekly => HubChartSeries(
          values: scaled,
          categoryLabels: const ['W1', 'W2', 'W3', 'W4'],
          footer: 'Weekly view (4 buckets)',
          totalMultiplier: period.totalMultiplier,
        ),
      HubChartPeriod.monthly => HubChartSeries(
          values: scaled,
          categoryLabels: const ['W1', 'W2', 'W3', 'W4'],
          footer: 'Monthly view (4 weeks)',
          totalMultiplier: period.totalMultiplier,
        ),
      HubChartPeriod.yearly => HubChartSeries(
          values: scaled,
          categoryLabels: const ['Q1', 'Q2', 'Q3', 'Q4'],
          footer: 'Yearly view (quarters)',
          totalMultiplier: period.totalMultiplier,
        ),
    };
  }

  static List<DashboardChartBar> scaleSnapshotBars(
    List<DashboardChartBar> bars,
    HubChartPeriod period,
  ) {
    if (bars.isEmpty) return bars;
    return bars
        .map(
          (b) => DashboardChartBar(
            height: (b.height * period.barHeightScale).clamp(0.05, 1.0),
            isSales: b.isSales,
          ),
        )
        .toList();
  }

  static List<double> _barHeights(List<DashboardChartBar> bars, {required bool sales}) {
    final filtered = bars.where((b) => b.isSales == sales).toList();
    if (filtered.isEmpty) {
      return switch (sales) {
        true => const [7.0, 10.0, 14.0, 18.0],
        false => const [6.0, 9.0, 13.0, 17.0],
      };
    }
    final padded = List<DashboardChartBar>.from(filtered);
    while (padded.length < 4) {
      padded.add(padded.last);
    }
    return padded.take(4).map((b) => (b.height * 20).clamp(2.0, 20.0)).toList();
  }

  static List<double> _scaleValues(List<double> input, double factor) {
    return input.map((v) => (v * factor).clamp(2.0, 20.0)).toList();
  }
}