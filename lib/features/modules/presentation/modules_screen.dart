import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/shell_layout.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/quick_action_card.dart';
import '../../../navigation/app_routes.dart';

class ModulesScreen extends StatelessWidget {
  const ModulesScreen({super.key});

  static const _modules = [
    (LucideIcons.shoppingBag, 'Sales & Billing', AppRoutes.salesDashboard),
    (LucideIcons.shoppingCart, 'Purchases', AppRoutes.purchasesTab),
    (LucideIcons.package, 'Inventory', AppRoutes.inventoryDashboard),
    (LucideIcons.users, 'Customers', AppRoutes.customerList),
    (LucideIcons.truck, 'Suppliers', AppRoutes.supplierList),
    (LucideIcons.landmark, 'Accounting', AppRoutes.financialSummary),
    (LucideIcons.receipt, 'GST & Tax', AppRoutes.gstDashboard),
    (LucideIcons.route, 'E-Way Bill', AppRoutes.ewayDashboard),
    (LucideIcons.barChart3, 'Reports', AppRoutes.reportsAnalyticsDashboard),
    (LucideIcons.folderOpen, 'Documents', AppRoutes.documentsDashboard),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: ShellLayout.contentPadding(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Modules', style: AppTextStyles.screenHeading()),
                    const SizedBox(height: 8),
                    Text(
                      'Sections 5–14: billing, stock, parties, GST, e-way, reports, documents.',
                      style: AppTextStyles.bodySecondary(),
                    ),
                    const SizedBox(height: 24),
                    AppCard(
                      padding: const EdgeInsets.all(12),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _modules.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 1.45,
                        ),
                        itemBuilder: (context, index) {
                          final (icon, label, route) = _modules[index];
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