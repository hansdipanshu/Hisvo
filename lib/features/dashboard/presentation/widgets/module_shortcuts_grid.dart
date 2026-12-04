import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/dashboard_typography.dart';
import '../../../../navigation/app_routes.dart';

class _ShortcutDef {
  const _ShortcutDef(this.icon, this.label, this.route);
  final IconData icon;
  final String label;
  final String route;
}

class _ShortcutModule {
  const _ShortcutModule(this.title, this.subtitle, this.items);
  final String title;
  final String subtitle;
  final List<_ShortcutDef> items;
}

/// Swipable shortcut modules — avoids one dense 4×4 grid on the home screen.
class ModuleShortcutsGrid extends StatefulWidget {
  const ModuleShortcutsGrid({super.key});

  /// Only links with real workbenches or profile/GST flows (no placeholder hubs).
  static const _modules = [
    _ShortcutModule('Sales', 'Billing & collections', [
      _ShortcutDef(LucideIcons.files, 'Invoices', AppRoutes.invoiceList),
      _ShortcutDef(LucideIcons.receipt, 'Purchase bills', AppRoutes.purchaseBillList),
      _ShortcutDef(LucideIcons.wallet, 'Record payment', AppRoutes.recordPayment),
    ]),
    _ShortcutModule('Inventory', 'Stock & customers', [
      _ShortcutDef(LucideIcons.package, 'Products', AppRoutes.productList),
      _ShortcutDef(LucideIcons.userPlus, 'Add customer', AppRoutes.addCustomer),
      _ShortcutDef(LucideIcons.chartBar, 'Stock overview', AppRoutes.stockOverview),
    ]),
    _ShortcutModule('Business card', 'GST, QR & scan', [
      _ShortcutDef(LucideIcons.fileBadge, 'GST profile', AppRoutes.editProfile),
      _ShortcutDef(LucideIcons.qrCode, 'My QR', AppRoutes.profileQr),
      _ShortcutDef(LucideIcons.scanLine, 'Scan profile', AppRoutes.profileScan),
    ]),
  ];

  @override
  State<ModuleShortcutsGrid> createState() => _ModuleShortcutsGridState();
}

class _ModuleShortcutsGridState extends State<ModuleShortcutsGrid> {
  final _pageController = PageController(viewportFraction: 0.92);
  var _page = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _open(String route) => context.push(route);

  @override
  Widget build(BuildContext context) {
    final modules = ModuleShortcutsGrid._modules;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'More shortcuts',
                style: AppTextStyles.sectionHeading().copyWith(fontSize: 17),
              ),
            ),
            Text(
              '${_page + 1}/${modules.length}',
              style: AppTextStyles.bodySecondary().copyWith(fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Swipe for sales, inventory, and business profile tools',
          style: AppTextStyles.bodySecondary().copyWith(fontSize: 12),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 148,
          child: PageView.builder(
            controller: _pageController,
            itemCount: modules.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (context, index) {
              final module = modules[index];
              return Padding(
                padding: EdgeInsets.only(right: index < modules.length - 1 ? 8 : 0),
                child: _ShortcutModuleCard(
                  title: module.title,
                  subtitle: module.subtitle,
                  items: module.items,
                  onTap: _open,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < modules.length; i++)
              GestureDetector(
                onTap: () => _pageController.animateToPage(
                  i,
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutCubic,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: i == _page ? 22 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: i == _page ? AppColors.primary : AppColors.border,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _ShortcutModuleCard extends StatelessWidget {
  const _ShortcutModuleCard({
    required this.title,
    required this.subtitle,
    required this.items,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final List<_ShortcutDef> items;
  final void Function(String route) onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.card),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF4F9FF), Color(0xFFE8F2FC), Color(0xFFDFECFA)],
        ),
        border: Border.all(color: const Color(0xFFB8D4F0).withValues(alpha: 0.5)),
        boxShadow: const [
          BoxShadow(color: Color(0x0C102D50), blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.cardHeading().copyWith(fontSize: 15)),
          Text(subtitle, style: AppTextStyles.bodySecondary().copyWith(fontSize: 11)),
          const SizedBox(height: 10),
          Expanded(
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _ModuleShortcutTile(
                      icon: items[i].icon,
                      label: items[i].label,
                      onTap: () => onTap(items[i].route),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModuleShortcutTile extends StatelessWidget {
  const _ModuleShortcutTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        splashColor: AppColors.primary.withValues(alpha: 0.08),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.primary, size: 26),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: DashboardTypography.quickActionLabel().copyWith(fontSize: 11, height: 1.15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}