import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/shell_layout.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/quick_action_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../navigation/app_routes.dart';
import '../../dashboard/data/dashboard_providers.dart';
import 'widgets/hub_category_bar_chart.dart';
import 'widgets/hub_tab_with_chart.dart';

export 'more_tab_screen.dart';

class SalesTabScreen extends ConsumerWidget {
  const SalesTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(dashboardSnapshotProvider).valueOrNull;
    final bars = snapshot?.salesPurchaseChartBars ?? const [];
    final total = snapshot?.totalSalesThisMonth ?? 0;

    return HubTabWithChart(
      screenTitle: 'Sales',
      subtitle: 'Billing, invoices, and customer revenue.',
      legendColors: HubCategoryBarChart.salesLegendColors,
      baseTotal: total,
      bars: bars,
      sales: true,
      trailingTextButton: 'Open full sales dashboard',
      onTrailingTap: () => context.push(AppRoutes.salesDashboard),
      quickActions: [
        (icon: LucideIcons.filePlus, label: 'New invoice', onTap: () => context.push(AppRoutes.createInvoice)),
        (icon: LucideIcons.files, label: 'Invoices', onTap: () => context.push(AppRoutes.invoiceList)),
      ],
    );
  }
}

class PurchasesTabScreen extends ConsumerWidget {
  const PurchasesTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(dashboardSnapshotProvider).valueOrNull;
    final bars = snapshot?.salesPurchaseChartBars ?? const [];
    final total = snapshot != null && snapshot.summaryMetrics.length > 1
        ? snapshot.summaryMetrics[1].amount
        : 0;

    return HubTabWithChart(
      screenTitle: 'Purchase Dashboard',
      subtitle: 'Bills, suppliers, and procurement.',
      legendColors: HubCategoryBarChart.purchaseLegendColors,
      baseTotal: total,
      bars: bars,
      sales: false,
      quickActions: [
        (icon: LucideIcons.plus, label: 'New bill', onTap: () => context.push(AppRoutes.createPurchaseBill)),
        (icon: LucideIcons.receipt, label: 'Bills', onTap: () => context.push(AppRoutes.purchaseBillList)),
      ],
    );
  }
}

class AccountsTabScreen extends StatelessWidget {
  const AccountsTabScreen({super.key});

  static const _actions = [
    (LucideIcons.layoutDashboard, 'Accounting hub', AppRoutes.accountingDashboard),
    (LucideIcons.banknote, 'Payment entry', AppRoutes.paymentEntry),
    (LucideIcons.receipt, 'Receipt entry', AppRoutes.receiptEntry),
    (LucideIcons.wallet, 'Expenses', AppRoutes.expenseManagement),
  ];

  @override
  Widget build(BuildContext context) {
    return _NavHubScaffold(
      title: 'Accounts',
      subtitle: 'Ledgers, payments, and financial position.',
      icon: LucideIcons.landmark,
      primaryLabel: 'Accounting dashboard',
      primaryRoute: AppRoutes.accountingDashboard,
      actions: _actions,
    );
  }
}

class _NavHubScaffold extends StatelessWidget {
  const _NavHubScaffold({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.primaryLabel,
    required this.primaryRoute,
    required this.actions,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String primaryLabel;
  final String primaryRoute;
  final List<(IconData, String, String)> actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: ShellLayout.contentPadding(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.screenHeading()),
                    const SizedBox(height: 6),
                    Text(subtitle, style: AppTextStyles.bodySecondary()),
                    const SizedBox(height: 12),
                    AppCard(
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: AppColors.lightBlue,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(icon, color: AppColors.primary),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              'Open the full module dashboard and continue your workflow.',
                              style: AppTextStyles.bodySecondary(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    PrimaryButton(
                      label: primaryLabel,
                      onPressed: () => context.push(primaryRoute),
                    ),
                    const SizedBox(height: 24),
                    const SectionHeader(title: 'Quick access'),
                    const SizedBox(height: 12),
                    AppCard(
                      padding: const EdgeInsets.all(12),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: actions.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 1.45,
                        ),
                        itemBuilder: (context, index) {
                          final (ic, label, route) = actions[index];
                          return QuickActionCard(
                            icon: ic,
                            label: label,
                            onTap: () => context.push(route),
                          );
                        },
                      ),
                    ),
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