import '../../../../core/widgets/status_badge.dart';

class DashboardSummaryMetric {
  const DashboardSummaryMetric({
    required this.title,
    required this.amount,
    required this.changePercent,
    required this.iconName,
    this.invertTrend = false,
  });

  final String title;
  final num amount;
  final double changePercent;
  final String iconName;
  final bool invertTrend;
}

class DashboardChartBar {
  const DashboardChartBar({required this.height, required this.isSales});

  final double height;
  final bool isSales;
}

class DashboardTransaction {
  const DashboardTransaction({
    required this.id,
    required this.reference,
    required this.partyName,
    required this.amount,
    required this.status,
    this.isPurchase = false,
  });

  final String id;
  final String reference;
  final String partyName;
  final num amount;
  final HisvoDocumentStatus status;
  final bool isPurchase;
}

class DashboardSnapshot {
  const DashboardSnapshot({
    required this.totalSalesThisMonth,
    required this.salesGrowthPercent,
    required this.summaryMetrics,
    required this.salesPurchaseChartBars,
    required this.recentTransactions,
    required this.allTransactions,
    required this.lastThreeMonthSalesNormalized,
  });

  final num totalSalesThisMonth;
  final double salesGrowthPercent;
  final List<DashboardSummaryMetric> summaryMetrics;
  final List<DashboardChartBar> salesPurchaseChartBars;
  final List<DashboardTransaction> recentTransactions;
  final List<DashboardTransaction> allTransactions;
  /// Three values in 0..1 for the Business Overview mini chart.
  final List<double> lastThreeMonthSalesNormalized;

  static DashboardSnapshot empty() {
    const bars = <DashboardChartBar>[
      DashboardChartBar(height: 0.05, isSales: true),
      DashboardChartBar(height: 0.05, isSales: false),
      DashboardChartBar(height: 0.05, isSales: true),
      DashboardChartBar(height: 0.05, isSales: false),
      DashboardChartBar(height: 0.05, isSales: true),
      DashboardChartBar(height: 0.05, isSales: false),
      DashboardChartBar(height: 0.05, isSales: true),
      DashboardChartBar(height: 0.05, isSales: false),
      DashboardChartBar(height: 0.05, isSales: true),
      DashboardChartBar(height: 0.05, isSales: false),
      DashboardChartBar(height: 0.05, isSales: true),
      DashboardChartBar(height: 0.05, isSales: false),
    ];
    return DashboardSnapshot(
      totalSalesThisMonth: 0,
      salesGrowthPercent: 0,
      summaryMetrics: const [
        DashboardSummaryMetric(
          title: 'Sales',
          amount: 0,
          changePercent: 0,
          iconName: 'shopping_bag',
        ),
        DashboardSummaryMetric(
          title: 'Purchases',
          amount: 0,
          changePercent: 0,
          iconName: 'shopping_cart',
        ),
        DashboardSummaryMetric(
          title: 'Receivables',
          amount: 0,
          changePercent: 0,
          iconName: 'users',
          invertTrend: true,
        ),
        DashboardSummaryMetric(
          title: 'Payables',
          amount: 0,
          changePercent: 0,
          iconName: 'truck',
        ),
      ],
      salesPurchaseChartBars: bars,
      recentTransactions: const [],
      allTransactions: const [],
      lastThreeMonthSalesNormalized: const [0.12, 0.12, 0.12],
    );
  }
}