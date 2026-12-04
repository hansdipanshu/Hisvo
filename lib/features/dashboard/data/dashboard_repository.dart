import 'package:firebase_database/firebase_database.dart';

import '../../../core/widgets/status_badge.dart';
import 'dashboard_models.dart';

/// Reads live business data from Firebase Realtime Database.
///
/// Expected paths:
/// - `companies/{companyId}/transactions/{txId}` — sale/purchase documents
/// - `companies/{companyId}/name` — display name (optional)
///
/// Transaction fields: `reference`, `partyName`, `amount` (num),
/// `status` (`paid`|`pending`|`overdue`|`draft`), `type` (`sale`|`purchase`),
/// `createdAt` (epoch ms).
class DashboardRepository {
  DashboardRepository(this._database);

  final FirebaseDatabase _database;

  DatabaseReference _transactionsRef(String companyId) =>
      _database.ref('companies/$companyId/transactions');

  Stream<DashboardSnapshot> watchDashboard(String companyId) {
    return _transactionsRef(companyId).onValue.map((event) {
      final raw = event.snapshot.value;
      final txs = _parseTransactions(raw);
      return _aggregate(txs);
    });
  }

  List<_RawTx> _parseTransactions(Object? raw) {
    if (raw is! Map) return const [];
    final list = <_RawTx>[];
    for (final entry in raw.entries) {
      final id = entry.key.toString();
      final value = entry.value;
      if (value is! Map) continue;
      final map = value.map((k, v) => MapEntry(k.toString(), v));
      final amount = _asNum(map['amount']);
      final createdAt = _asInt(map['createdAt']);
      final type = (map['type'] as String? ?? 'sale').toLowerCase();
      list.add(
        _RawTx(
          id: id,
          reference: map['reference'] as String? ?? id,
          partyName: map['partyName'] as String? ?? '—',
          amount: amount,
          status: _parseStatus(map['status'] as String?),
          isPurchase: type == 'purchase',
          createdAt: createdAt,
        ),
      );
    }
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  DashboardSnapshot _aggregate(List<_RawTx> txs) {
    if (txs.isEmpty) return DashboardSnapshot.empty();

    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month);
    final lastMonth = DateTime(now.year, now.month - 1);

    num salesThis = 0, purchasesThis = 0, salesLast = 0, purchasesLast = 0;
    num receivables = 0, payables = 0, recvLast = 0, payLast = 0;

    final monthlySales = <DateTime, num>{};
    final monthlyPurchases = <DateTime, num>{};

    for (final tx in txs) {
      final dt = DateTime.fromMillisecondsSinceEpoch(tx.createdAt);
      final monthKey = DateTime(dt.year, dt.month);
      final inThisMonth = monthKey == thisMonth;
      final inLastMonth = monthKey == lastMonth;

      if (tx.isPurchase) {
        monthlyPurchases[monthKey] = (monthlyPurchases[monthKey] ?? 0) + tx.amount;
        if (inThisMonth) purchasesThis += tx.amount;
        if (inLastMonth) purchasesLast += tx.amount;
        if (_isOutstanding(tx.status)) {
          payables += tx.amount;
          if (inLastMonth) payLast += tx.amount;
        }
      } else {
        monthlySales[monthKey] = (monthlySales[monthKey] ?? 0) + tx.amount;
        if (inThisMonth) salesThis += tx.amount;
        if (inLastMonth) salesLast += tx.amount;
        if (_isOutstanding(tx.status)) {
          receivables += tx.amount;
          if (inLastMonth) recvLast += tx.amount;
        }
      }
    }

    final chartBars = _buildChartBars(monthlySales, monthlyPurchases, now);
    final lastThreeSales = _lastThreeMonthSales(monthlySales, now);
    final all = txs.map(_toDashboardTx).toList();
    final recent = all.take(5).toList();

    return DashboardSnapshot(
      totalSalesThisMonth: salesThis,
      salesGrowthPercent: _percentChange(salesThis, salesLast),
      summaryMetrics: [
        DashboardSummaryMetric(
          title: 'Sales',
          amount: salesThis,
          changePercent: _percentChange(salesThis, salesLast),
          iconName: 'shopping_bag',
        ),
        DashboardSummaryMetric(
          title: 'Purchases',
          amount: purchasesThis,
          changePercent: _percentChange(purchasesThis, purchasesLast),
          iconName: 'shopping_cart',
        ),
        DashboardSummaryMetric(
          title: 'Receivables',
          amount: receivables,
          changePercent: _percentChange(receivables, recvLast),
          iconName: 'users',
          invertTrend: true,
        ),
        DashboardSummaryMetric(
          title: 'Payables',
          amount: payables,
          changePercent: _percentChange(payables, payLast),
          iconName: 'truck',
        ),
      ],
      salesPurchaseChartBars: chartBars,
      recentTransactions: recent,
      allTransactions: all,
      lastThreeMonthSalesNormalized: lastThreeSales,
    );
  }

  List<DashboardChartBar> _buildChartBars(
    Map<DateTime, num> sales,
    Map<DateTime, num> purchases,
    DateTime now,
  ) {
    final months = <DateTime>[];
    for (var i = 5; i >= 0; i--) {
      months.add(DateTime(now.year, now.month - i));
    }

    num maxVal = 1;
    final pairs = <({num s, num p})>[];
    for (final m in months) {
      final s = sales[m] ?? 0;
      final p = purchases[m] ?? 0;
      pairs.add((s: s, p: p));
      if (s > maxVal) maxVal = s;
      if (p > maxVal) maxVal = p;
    }

    final bars = <DashboardChartBar>[];
    for (final pair in pairs) {
      bars.add(DashboardChartBar(height: (pair.s / maxVal).clamp(0.05, 1.0), isSales: true));
      bars.add(DashboardChartBar(height: (pair.p / maxVal).clamp(0.05, 1.0), isSales: false));
    }
    return bars;
  }

  List<double> _lastThreeMonthSales(Map<DateTime, num> sales, DateTime now) {
    final amounts = <num>[];
    for (var i = 2; i >= 0; i--) {
      final m = DateTime(now.year, now.month - i);
      amounts.add(sales[m] ?? 0);
    }
    final max = amounts.fold<num>(0, (a, b) => b > a ? b : a);
    if (max == 0) return const [0.12, 0.12, 0.12];
    return amounts.map((v) => (v / max).clamp(0.12, 1.0).toDouble()).toList();
  }

  static double _percentChange(num current, num previous) {
    if (previous == 0) return current == 0 ? 0 : 100;
    return ((current - previous) / previous) * 100;
  }

  static bool _isOutstanding(HisvoDocumentStatus status) =>
      status == HisvoDocumentStatus.pending || status == HisvoDocumentStatus.overdue;

  static HisvoDocumentStatus _parseStatus(String? raw) => switch (raw?.toLowerCase()) {
        'paid' => HisvoDocumentStatus.paid,
        'pending' => HisvoDocumentStatus.pending,
        'overdue' => HisvoDocumentStatus.overdue,
        'draft' => HisvoDocumentStatus.draft,
        _ => HisvoDocumentStatus.pending,
      };

  static num _asNum(Object? v) {
    if (v is num) return v;
    if (v is String) return num.tryParse(v) ?? 0;
    return 0;
  }

  static int _asInt(Object? v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  DashboardTransaction _toDashboardTx(_RawTx tx) => DashboardTransaction(
        id: tx.id,
        reference: tx.reference,
        partyName: tx.partyName,
        amount: tx.amount,
        status: tx.status,
        isPurchase: tx.isPurchase,
      );
}

class _RawTx {
  const _RawTx({
    required this.id,
    required this.reference,
    required this.partyName,
    required this.amount,
    required this.status,
    required this.isPurchase,
    required this.createdAt,
  });

  final String id;
  final String reference;
  final String partyName;
  final num amount;
  final HisvoDocumentStatus status;
  final bool isPurchase;
  final int createdAt;
}