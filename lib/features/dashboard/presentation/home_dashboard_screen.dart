import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/dashboard_typography.dart';
import '../../../core/utils/greeting_helper.dart';
import '../../../core/utils/responsive_helper.dart';
import '../../../core/utils/shell_layout.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/company_switcher.dart';
import '../../../core/widgets/dashboard_period_chip.dart';
import '../../../core/widgets/icon_button_light.dart';
import '../../../core/widgets/primary_button.dart';
import '../../profile/data/profile_providers.dart';
import '../../profile/presentation/widgets/profile_avatar_with_completion.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/transaction_card.dart';
import '../../company/data/company_providers.dart';
import '../data/dashboard_models.dart';
import '../data/dashboard_providers.dart';
import '../data/hub_chart_period.dart';
import '../../../core/widgets/dashboard_period_selector.dart';
import '../../../navigation/app_routes.dart';
import 'widgets/business_overview_card.dart';
import 'widgets/key_summary_section.dart';
import 'widgets/quick_actions_row.dart';
import 'widgets/module_shortcuts_grid.dart';
import 'widgets/sales_vs_purchases_chart.dart';

String _initialsFromName(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return 'U';
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}

class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(dashboardSnapshotProvider);
    final companyName = ref.watch(activeCompanyNameProvider).valueOrNull ?? 'Select company';
    final userName = ref.watch(userDisplayNameProvider);
    final photoUrl = ref.watch(userPhotoUrlProvider);
    final completionPercent = ref.watch(profileCompletionPercentProvider);
    final initials = _initialsFromName(userName);

  final width = MediaQuery.sizeOf(context).width;
    final padding = width < 600 ? 18.0 : ResponsiveHelper.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF3F8FF),
              AppColors.background,
              AppColors.background,
            ],
            stops: [0.0, 0.35, 1.0],
          ),
        ),
        child: SafeArea(
          top: false,
          child: dashboardAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => _DashboardBody(
              padding: padding,
              companyName: companyName,
              userName: userName,
              photoUrl: photoUrl,
              initials: initials,
              completionPercent: completionPercent,
              data: DashboardSnapshot.empty(),
              errorMessage: 'Could not load live data. Check Firebase rules and connection.',
            ),
            data: (data) => _DashboardBody(
              padding: padding,
              companyName: companyName,
              userName: userName,
              photoUrl: photoUrl,
              initials: initials,
              completionPercent: completionPercent,
              data: data,
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardBody extends StatefulWidget {
  const _DashboardBody({
    required this.padding,
    required this.companyName,
    required this.userName,
    required this.photoUrl,
    required this.initials,
    required this.completionPercent,
    required this.data,
    this.errorMessage,
  });

  final double padding;
  final String companyName;
  final String userName;
  final String? photoUrl;
  final String initials;
  final int completionPercent;
  final DashboardSnapshot data;
  final String? errorMessage;

  @override
  State<_DashboardBody> createState() => _DashboardBodyState();
}

class _DashboardBodyState extends State<_DashboardBody> {
  HubChartPeriod _period = HubChartPeriod.monthly;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final mult = _period.totalMultiplier;
    final chartBars = HubChartPeriodData.scaleSnapshotBars(data.salesPurchaseChartBars, _period);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(widget.padding, 4, widget.padding, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.errorMessage != null) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(widget.errorMessage!, style: AppTextStyles.label(color: AppColors.warning)),
                  ),
                ],
                Row(
                  children: [
                    CompanySwitcher(
                      companyName: widget.companyName,
                      onTap: () => context.push(AppRoutes.companySelection),
                    ),
                    const Spacer(),
                    IconButtonLight(
                      icon: LucideIcons.bell,
                      showDot: true,
                      onPressed: () => context.push(AppRoutes.notificationCentre),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ProfileAvatarWithCompletion(
                      completionPercent: widget.completionPercent,
                      imageUrl: widget.photoUrl,
                      initials: widget.initials,
                      size: 56,
                      onTap: () => context.push(
                            widget.completionPercent >= 100
                                ? AppRoutes.viewProfile
                                : AppRoutes.editProfile,
                          ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(timeBasedGreeting(), style: DashboardTypography.greeting(context)),
                          Text(
                            widget.userName,
                            style: DashboardTypography.userName(context),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.completionPercent >= 100
                                ? 'Profile complete'
                                : 'Profile ${widget.completionPercent}% complete',
                            style: AppTextStyles.label(
                              color: widget.completionPercent >= 100
                                  ? AppColors.success
                                  : AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.xxl),
                GestureDetector(
                  onTap: () => context.push(AppRoutes.businessOverview),
                  child: BusinessOverviewCard(
                    totalSales: data.totalSalesThisMonth,
                    growthPercent: data.salesGrowthPercent,
                    barHeights: data.lastThreeMonthSalesNormalized,
                  ),
                ),
                const SizedBox(height: AppDimensions.lg),
                KeySummarySection(
                  metrics: data.summaryMetrics,
                  period: _period,
                  onPeriodChanged: (p) => setState(() => _period = p),
                  onMetricTap: (index) {
                    final route = switch (index) {
                      0 => AppRoutes.salesSummary,
                      1 => AppRoutes.purchasesTab,
                      2 => AppRoutes.outstandingDetails,
                      _ => AppRoutes.outstandingDetails,
                    };
                    context.push(route);
                  },
                ),
                const SizedBox(height: AppDimensions.sectionSpacing),
                SectionHeader(
                  title: 'Quick Actions',
                  actionLabel: 'View All',
                  onAction: () => context.push(AppRoutes.modules),
                ),
                const SizedBox(height: AppDimensions.md),
                const QuickActionsRow(),
                const SizedBox(height: AppDimensions.sectionSpacing),
                SectionHeader(
                  title: 'Sales vs Purchases',
                  trailing: DashboardPeriodSelector(
                    value: _period,
                    onChanged: (p) => setState(() => _period = p),
                  ),
                ),
                const SizedBox(height: AppDimensions.md),
                AppCard(
                  padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
                  child: SalesVsPurchasesChart(
                    salesAmount: data.totalSalesThisMonth * mult,
                    purchasesAmount: (data.summaryMetrics.length > 1
                            ? data.summaryMetrics[1].amount
                            : 0) *
                        mult,
                    bars: chartBars,
                  ),
                ),
                const SizedBox(height: AppDimensions.sectionSpacing),
                SectionHeader(
                  title: 'Recent Transactions',
                  actionLabel: 'View All',
                  onAction: () => context.push(AppRoutes.recentTransactions),
                ),
                const SizedBox(height: 4),
                AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: data.recentTransactions.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: Text(
                            'No transactions yet. Add sales or purchase bills to see them here.',
                            style: AppTextStyles.bodySecondary(),
                            textAlign: TextAlign.center,
                          ),
                        )
                      : Column(
                          children: [
                            for (final tx in data.recentTransactions)
                              InkWell(
                                onTap: () => context.push(AppRoutes.transactionDetails),
                                child: TransactionCard(
                                  reference: tx.reference,
                                  partyName: tx.partyName,
                                  amount: tx.amount,
                                  status: tx.status,
                                  isPurchase: tx.isPurchase,
                                ),
                              ),
                          ],
                        ),
                ),
                const SizedBox(height: AppDimensions.lg),
                PrimaryButton(
                  label: 'Income & Expenses Summary',
                  onPressed: () => context.push(AppRoutes.financialSummary),
                  expand: true,
                ),
                const SizedBox(height: 14),
                const ModuleShortcutsGrid(),
                SizedBox(height: ShellLayout.bottomInset(context) + 8),
              ],
            ),
          ),
        ),
      ],
    );
  }
}