import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../dashboard/data/dashboard_providers.dart';
import '../../navigation/presentation/widgets/hub_category_bar_chart.dart';
import '../../navigation/presentation/widgets/hub_chart_card.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/flow_nav_list.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../../navigation/app_routes.dart';

/// Purchase dashboard content with bar chart + module links (no purchase summary step).
class PurchaseDashboardBody extends ConsumerWidget {
  const PurchaseDashboardBody({super.key});

  static const _links = [
    (LucideIcons.filePlus, 'Create purchase bill', AppRoutes.createPurchaseBill),
    (LucideIcons.receipt, 'Purchase bill list', AppRoutes.purchaseBillList),
    (LucideIcons.truck, 'Supplier selection', AppRoutes.supplierSelect),
    (LucideIcons.userPlus, 'Add supplier', AppRoutes.addSupplier),
    (LucideIcons.creditCard, 'Purchase payment', AppRoutes.purchasePayment),
    (LucideIcons.history, 'Purchase history', AppRoutes.purchaseHistory),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(dashboardSnapshotProvider).valueOrNull;
    final bars = snapshot?.salesPurchaseChartBars ?? const [];
    final total = snapshot != null && snapshot.summaryMetrics.length > 1
        ? snapshot.summaryMetrics[1].amount
        : 0;
    final chartHeight = MediaQuery.sizeOf(context).height * 0.38;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: chartHeight,
          child: AppCard(
            padding: const EdgeInsets.all(12),
            child: HubChartCard(
              baseTotal: total,
              bars: bars,
              sales: false,
              legendColors: HubCategoryBarChart.purchaseLegendColors,
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.lg),
        const SectionHeader(title: 'Purchase actions'),
        const SizedBox(height: 8),
        AppCard(
          padding: EdgeInsets.zero,
          child: FlowNavList(
            items: [
              for (final link in _links)
                FlowNavItem(
                  label: link.$2,
                  icon: link.$1,
                  onTap: () => context.push(link.$3),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.md),
        PrimaryButton(
          label: 'Purchase bill list',
          onPressed: () => context.push(AppRoutes.purchaseBillList),
          expand: true,
        ),
        const SizedBox(height: 8),
        Text(
          'Compares purchase spend across categories.',
          style: AppTextStyles.bodySecondary(),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppDimensions.xxl),
      ],
    );
  }
}