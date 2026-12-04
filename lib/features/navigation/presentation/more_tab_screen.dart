import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/shell_layout.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/quick_action_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../navigation/app_routes.dart';
import '../../company/data/company_providers.dart';
import '../../company/data/demo_companies.dart';
import '../../company/data/demo_invoice_seed.dart';
import '../../invoice/data/invoice_style_providers.dart';
import '../../invoice/services/invoice_file_actions.dart';
import '../../invoice/services/invoice_pdf_builder.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MoreTabScreen extends ConsumerStatefulWidget {
  const MoreTabScreen({super.key});

  @override
  ConsumerState<MoreTabScreen> createState() => _MoreTabScreenState();
}

class _MoreTabScreenState extends ConsumerState<MoreTabScreen> {
  var _pdfBusy = false;
  File? _lastDemoPdf;

  DemoCompany get _selectedDemo {
    final activeId = ref.read(activeCompanyIdProvider).valueOrNull;
    return DemoCompanies.byId(activeId) ?? DemoInvoiceSeed.primary;
  }

  Future<void> _seedDemoCompanies() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await ref.read(companyRepositoryProvider).ensureDemoCompanies(uid);
  }

  Future<void> _selectDemoCompany(DemoCompany demo) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await _seedDemoCompanies();
    await setUserActiveCompany(ref, uid: uid, companyId: demo.id);
    if (mounted) setState(() {});
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Active company: ${demo.name}')),
      );
    }
  }

  Future<void> _downloadDemoInvoice() async {
    setState(() => _pdfBusy = true);
    try {
      await _seedDemoCompanies();
      final data = DemoInvoiceSeed.sampleInvoiceDocument(company: _selectedDemo);
      final style = ref.read(invoiceStyleProvider);
      final bytes = await InvoicePdfBuilder.buildBytes(data: data, style: style);
      final fileName = InvoiceFileActions.sanitizeFileName(data.invoiceNumber);
      final file = await InvoiceFileActions.writePdf(
        bytes: bytes,
        fileName: fileName,
        toDownloads: true,
      );
      _lastDemoPdf = file;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('PDF saved: ${file.path}')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not create PDF. Try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _pdfBusy = false);
    }
  }

  Future<void> _shareDemoPdf() async {
    final file = _lastDemoPdf;
    if (file == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Download the demo PDF first.')),
      );
      return;
    }
    final demo = _selectedDemo;
    await InvoiceFileActions.sharePdf(
      file: file,
      customerName: demo.sampleCustomer,
      invoiceNumber: demo.sampleInvoiceNumber,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(activeCompanyIdProvider);
    final billing = ref.watch(activeCompanyInvoiceProfileProvider);
    final activeId = ref.watch(activeCompanyIdProvider).valueOrNull;
    final selectedDemo = DemoCompanies.byId(activeId) ?? DemoInvoiceSeed.primary;
    final companyName = billing?.displayName ?? selectedDemo.name;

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
                    Text('More', style: AppTextStyles.screenHeading()),
                    const SizedBox(height: 8),
                    Text(
                      'All tools on one screen — no extra hub menus.',
                      style: AppTextStyles.bodySecondary(),
                    ),
                    const SizedBox(height: 20),
                    const SectionHeader(title: 'Demo companies (invoice reference)'),
                    const SizedBox(height: 8),
                    Text(
                      'Pick a demo business. It becomes your active company for new invoices and sample PDFs.',
                      style: AppTextStyles.bodySecondary(),
                    ),
                    const SizedBox(height: 12),
                    ...DemoCompanies.all.map(
                      (demo) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _DemoCompanyTile(
                          demo: demo,
                          selected: activeId == demo.id,
                          onTap: () => _selectDemoCompany(demo),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(companyName, style: AppTextStyles.cardHeading()),
                          const SizedBox(height: 6),
                          if (billing != null) ...[
                            _InfoLine('Legal', billing.legalName),
                            _InfoLine('GSTIN', billing.gstin ?? '—'),
                            _InfoLine('PAN', billing.pan ?? '—'),
                            _InfoLine('Address', billing.address ?? '—'),
                            _InfoLine('Phone', billing.phone ?? '—'),
                            _InfoLine('Email', billing.email ?? '—'),
                          ] else ...[
                            _InfoLine('Legal', selectedDemo.legalName),
                            _InfoLine('GSTIN', selectedDemo.gstin),
                            _InfoLine('PAN', selectedDemo.pan),
                            _InfoLine('Address', selectedDemo.address),
                            _InfoLine('Phone', selectedDemo.phone),
                            _InfoLine('Email', selectedDemo.email),
                          ],
                          const SizedBox(height: 12),
                          Text(
                            'Sample: ${selectedDemo.sampleInvoiceNumber} · '
                            '${selectedDemo.sampleCustomer} · '
                            '₹${selectedDemo.sampleAmount.toStringAsFixed(0)} + '
                            '${selectedDemo.sampleTaxPercent}% GST',
                            style: AppTextStyles.bodySecondary(),
                          ),
                          const SizedBox(height: 14),
                          PrimaryButton(
                            label: _pdfBusy ? 'Generating PDF…' : 'Download demo invoice (PDF)',
                            onPressed: _pdfBusy ? null : _downloadDemoInvoice,
                            expand: true,
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton(
                            onPressed: _pdfBusy ? null : _shareDemoPdf,
                            child: const Text('Share last PDF'),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () => context.push(AppRoutes.createInvoice),
                            child: const Text('Create your own invoice'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const _MoreSection(
                      title: 'Sales & billing',
                      actions: [
                        _MoreAction(LucideIcons.filePlus, 'New invoice', AppRoutes.createInvoice),
                        _MoreAction(LucideIcons.files, 'Invoice list', AppRoutes.invoiceList),
                        _MoreAction(LucideIcons.userPlus, 'Add customer', AppRoutes.addCustomer),
                        _MoreAction(LucideIcons.users, 'Customers', AppRoutes.customerList),
                      ],
                    ),
                    const _MoreSection(
                      title: 'Purchases & parties',
                      actions: [
                        _MoreAction(LucideIcons.plus, 'New purchase bill', AppRoutes.createPurchaseBill),
                        _MoreAction(LucideIcons.receipt, 'Purchase bills', AppRoutes.purchaseBillList),
                        _MoreAction(LucideIcons.truck, 'Add supplier', AppRoutes.addSupplier),
                      ],
                    ),
                    const _MoreSection(
                      title: 'Compliance & documents',
                      actions: [
                        _MoreAction(LucideIcons.fileText, 'GSTR-1', AppRoutes.gstr1),
                        _MoreAction(LucideIcons.route, 'New E-Way bill', AppRoutes.ewayCreate),
                        _MoreAction(LucideIcons.folderOpen, 'Documents', AppRoutes.documentsDashboard),
                      ],
                    ),
                    const _MoreSection(
                      title: 'Data, alerts & help',
                      actions: [
                        _MoreAction(LucideIcons.sheet, 'Import Excel', AppRoutes.importExcel),
                        _MoreAction(LucideIcons.bell, 'Notifications', AppRoutes.notificationCentre),
                        _MoreAction(LucideIcons.lifeBuoy, 'Help & FAQ', AppRoutes.helpFaq),
                        _MoreAction(LucideIcons.user, 'My profile', AppRoutes.viewProfile),
                        _MoreAction(LucideIcons.settings, 'Profile settings', AppRoutes.profile, switchTab: true),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.xxl),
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

class _DemoCompanyTile extends StatelessWidget {
  const _DemoCompanyTile({
    required this.demo,
    required this.selected,
    required this.onTap,
  });

  final DemoCompany demo;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Row(
          children: [
            Icon(
              selected ? LucideIcons.circleCheck : LucideIcons.circle,
              color: selected ? AppColors.primary : AppColors.mutedText,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(demo.name, style: AppTextStyles.cardHeading()),
                  Text(
                    '${demo.gstin} · ${demo.address.split(',').first}',
                    style: AppTextStyles.bodySecondary(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(LucideIcons.chevronRight, size: 18, color: AppColors.mutedText),
          ],
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: RichText(
        text: TextSpan(
          style: AppTextStyles.bodySecondary(),
          children: [
            TextSpan(text: '$label: ', style: AppTextStyles.label()),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}

class _MoreAction {
  const _MoreAction(this.icon, this.label, this.route, {this.switchTab = false});
  final IconData icon;
  final String label;
  final String route;
  final bool switchTab;
}

class _MoreSection extends StatelessWidget {
  const _MoreSection({required this.title, required this.actions});

  final String title;
  final List<_MoreAction> actions;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: title),
        const SizedBox(height: 8),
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
              childAspectRatio: 1.35,
            ),
            itemBuilder: (context, i) {
              final a = actions[i];
              return QuickActionCard(
                icon: a.icon,
                label: a.label,
                onTap: () {
                  if (a.switchTab) {
                    context.go(a.route);
                  } else {
                    context.push(a.route);
                  }
                },
              );
            },
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}