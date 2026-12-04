import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/flow_nav_list.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../navigation/app_routes.dart';

class HelpSupportHubScreen extends StatelessWidget {
  const HelpSupportHubScreen({super.key});

  static const _faqs = [
    ('How do I switch companies?', 'Tap your company name on the dashboard header to open company selection.'),
    ('How do I create an invoice?', 'Open Sales → New invoice, or use Create Invoice from Quick Actions on Home.'),
    ('Where are purchase bills?', 'Purchases hub lists bills, new bills, and payment options.'),
    ('How do I record a payment?', 'Use Payments in the bottom bar or search for “Record payment”.'),
    ('How do I view reports?', 'Open Reports from the bottom bar or dashboard View All links.'),
  ];

  static const _moduleGuides = [
    (LucideIcons.shoppingBag, 'Sales & billing', 'Invoices, quotations, estimates, and returns.', AppRoutes.salesTab),
    (LucideIcons.shoppingCart, 'Purchases', 'Bills, suppliers, payments, and purchase history.', AppRoutes.purchasesTab),
    (LucideIcons.packagePlus, 'Products & stock', 'Add products and manage stock from Home shortcuts.', AppRoutes.addProduct),
    (LucideIcons.landmark, 'Accounts', 'Ledgers, expenses, banks, and payment entries.', AppRoutes.accountsTab),
    (LucideIcons.barChart3, 'Reports', 'Sales, purchase, GST, and financial analytics.', AppRoutes.reports),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('Help & Support', style: AppTextStyles.screenHeading().copyWith(fontSize: 18)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            'Guides, FAQs, and support for every HISVO module.',
            style: AppTextStyles.bodySecondary(),
          ),
          const SizedBox(height: 20),
          Text('Frequently asked questions', style: AppTextStyles.sectionHeading().copyWith(fontSize: 17)),
          const SizedBox(height: 10),
          ..._faqs.map(
            (faq) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: AppColors.border),
              ),
              child: ExpansionTile(
                title: Text(faq.$1, style: AppTextStyles.cardHeading().copyWith(fontSize: 14)),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(faq.$2, style: AppTextStyles.bodySecondary()),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Module guides', style: AppTextStyles.sectionHeading().copyWith(fontSize: 17)),
          const SizedBox(height: 8),
          FlowNavList(
            items: [
              for (final g in _moduleGuides)
                FlowNavItem(
                  icon: g.$1,
                  label: g.$2,
                  onTap: () => context.go(g.$4),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Troubleshooting', style: AppTextStyles.sectionHeading().copyWith(fontSize: 17)),
          const SizedBox(height: 8),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppColors.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'If data looks outdated, pull to refresh on the dashboard. '
                'For login or permission issues, check Profile → Security settings. '
                'Import errors are reviewed under Data management.',
                style: AppTextStyles.bodySecondary(),
              ),
            ),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Contact support',
            onPressed: () => context.push(AppRoutes.helpCreateTicket),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => context.push(AppRoutes.helpFaq),
            child: const Text('Open full FAQ flow'),
          ),
          TextButton(
            onPressed: () => context.push(AppRoutes.mainNavigationGuide),
            child: const Text('Main navigation guide'),
          ),
        ],
      ),
    );
  }
}