import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../navigation/app_routes.dart';
import '../data/company_providers.dart';
import '../data/company_repository.dart';
import '../data/demo_companies.dart';

class CompanySelectionScreen extends ConsumerWidget {
  const CompanySelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final companiesAsync = ref.watch(userCompaniesProvider);
    final uid = ref.watch(currentUserIdProvider);
    final activeId = ref.watch(activeCompanyIdProvider).valueOrNull;
    final demoList = CompanyRepository.demoCompanySummaries();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Select Company')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.screenPaddingMobile),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Your companies', style: AppTextStyles.screenHeading()),
              const SizedBox(height: 8),
              Text(
                'Demo companies work offline for invoices. Your Firebase workspaces appear when rules allow.',
                style: AppTextStyles.bodySecondary(),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: companiesAsync.when(
                  loading: () => _CompanyList(
                    companies: demoList,
                    activeId: activeId,
                    onSelect: (id) => _selectCompany(context, ref, uid, id),
                  ),
                  error: (_, __) => _CompanyList(
                    companies: demoList,
                    activeId: activeId,
                    onSelect: (id) => _selectCompany(context, ref, uid, id),
                  ),
                  data: (companies) => _CompanyList(
                    companies: companies.isEmpty ? demoList : companies,
                    activeId: activeId,
                    onSelect: (id) => _selectCompany(context, ref, uid, id),
                  ),
                ),
              ),
              PrimaryButton(
                label: 'Create new company',
                onPressed: () => context.push(AppRoutes.createCompany),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectCompany(
    BuildContext context,
    WidgetRef ref,
    String? uid,
    String companyId,
  ) async {
    final effectiveUid = uid ?? FirebaseAuth.instance.currentUser?.uid;
    if (effectiveUid == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Session expired. Sign in again.')),
        );
      }
      return;
    }
    await setUserActiveCompany(ref, uid: effectiveUid, companyId: companyId);
    if (!context.mounted) return;
    if (DemoCompanies.isDemoId(companyId)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Selected ${DemoCompanies.byId(companyId)!.name}')),
      );
    }
    if (!context.mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }
}

class _CompanyList extends StatelessWidget {
  const _CompanyList({
    required this.companies,
    required this.activeId,
    required this.onSelect,
  });

  final List<CompanySummary> companies;
  final String? activeId;
  final void Function(String companyId) onSelect;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: companies.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final company = companies[index];
        return _CompanyTile(
          company: company,
          selected: activeId == company.id,
          onTap: () => onSelect(company.id),
        );
      },
    );
  }
}

class _CompanyTile extends StatelessWidget {
  const _CompanyTile({
    required this.company,
    required this.onTap,
    this.selected = false,
  });

  final CompanySummary company;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final demo = DemoCompanies.byId(company.id);
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.lightBlue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(LucideIcons.building2, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(company.name, style: AppTextStyles.cardHeading()),
                  Text(
                    demo != null ? 'Demo · GSTIN ${demo.gstin}' : 'Workspace',
                    style: AppTextStyles.bodySecondary(),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(LucideIcons.circleCheck, color: AppColors.primary)
            else
              const Icon(LucideIcons.chevronRight, color: AppColors.mutedText),
          ],
        ),
      ),
    );
  }
}