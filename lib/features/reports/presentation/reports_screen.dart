import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/shell_layout.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/quick_action_card.dart';
import '../../../navigation/app_routes.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  static const _reportTypes = [
    (LucideIcons.shoppingBag, 'Sales', AppRoutes.reportSales),
    (LucideIcons.shoppingCart, 'Purchases', AppRoutes.reportPurchase),
    (LucideIcons.package, 'Inventory', AppRoutes.reportInventory),
    (LucideIcons.users, 'Customer outstanding', AppRoutes.reportCustomerOutstanding),
    (LucideIcons.truck, 'Supplier outstanding', AppRoutes.reportSupplierOutstanding),
    (LucideIcons.wallet, 'Income & expense', AppRoutes.reportIncomeExpense),
    (LucideIcons.bookOpen, 'Ledger', AppRoutes.reportLedger),
    (LucideIcons.landmark, 'Financial', AppRoutes.reportFinancial),
    (LucideIcons.calendar, 'Date-wise', AppRoutes.reportDateWiseTransactions),
  ];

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
                    Text('Reports', style: AppTextStyles.screenHeading()),
                    const SizedBox(height: 8),
                    Text(
                      'Section 13: pick a report, set dates and filters, then export.',
                      style: AppTextStyles.bodySecondary(),
                    ),
                    const SizedBox(height: 16),
                    PrimaryButton(
                      label: 'Open reports dashboard',
                      onPressed: () => context.push(AppRoutes.reportsAnalyticsDashboard),
                    ),
                    const SizedBox(height: 24),
                    AppCard(
                      padding: const EdgeInsets.all(12),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _reportTypes.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 1.45,
                        ),
                        itemBuilder: (context, index) {
                          final (icon, label, route) = _reportTypes[index];
                          return QuickActionCard(
                            icon: icon,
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