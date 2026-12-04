import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/flow_scaffold.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../navigation/app_routes.dart';
import '../../../company/data/company_providers.dart';
import '../../../invoice/data/invoice_style_providers.dart';
import '../../../invoice/domain/invoice_models.dart';
import '../../../invoice/presentation/invoice_created_sheet.dart';
import '../../../invoice/presentation/widgets/invoice_creation_side_rail.dart';
import '../../../invoice/presentation/widgets/invoice_live_preview.dart';
import '../../../invoice/presentation/widgets/invoice_style_panel.dart';
import '../../../invoice/services/invoice_file_actions.dart';
import '../../../invoice/services/invoice_pdf_builder.dart';
import '../../../profile/data/profile_providers.dart';
import 'module_workbench_providers.dart';

class CreateInvoiceWorkbenchScreen extends ConsumerStatefulWidget {
  const CreateInvoiceWorkbenchScreen({super.key});

  @override
  ConsumerState<CreateInvoiceWorkbenchScreen> createState() => _CreateInvoiceWorkbenchScreenState();
}

class _CreateInvoiceWorkbenchScreenState extends ConsumerState<CreateInvoiceWorkbenchScreen> {
  final _customer = TextEditingController();
  final _reference = TextEditingController();
  final _amount = TextEditingController(text: '0');
  final _tax = TextEditingController(text: '18');
  final _notes = TextEditingController();
  var _saving = false;
  var _showCustomize = false;
  File? _lastPdf;

  @override
  void dispose() {
    _customer.dispose();
    _reference.dispose();
    _amount.dispose();
    _tax.dispose();
    _notes.dispose();
    super.dispose();
  }

  InvoiceDocumentData _draftDocument(String companyName, String? gstin) {
    final amt = double.tryParse(_amount.text.trim()) ?? 0;
    final tax = double.tryParse(_tax.text.trim()) ?? 0;
    final invNo = _reference.text.trim().isEmpty ? 'INV-PREVIEW' : _reference.text.trim();
    return InvoiceDocumentData(
      invoiceNumber: invNo,
      customerName: _customer.text.trim().isEmpty ? 'Customer' : _customer.text.trim(),
      companyName: companyName,
      companyGstin: gstin,
      amount: amt,
      taxPercent: tax,
      issuedAt: DateTime.now(),
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
    );
  }

  String _resolvedInvoiceNumber() {
    return _reference.text.trim().isEmpty
        ? 'INV-${DateTime.now().millisecondsSinceEpoch}'
        : _reference.text.trim();
  }

  Future<File> _buildAndSavePdf(InvoiceDocumentData data) async {
    final style = ref.read(invoiceStyleProvider);
    final bytes = await InvoicePdfBuilder.buildBytes(data: data, style: style);
    final fileName = InvoiceFileActions.sanitizeFileName(data.invoiceNumber);
    return InvoiceFileActions.writePdf(bytes: bytes, fileName: fileName, toDownloads: true);
  }

  Future<void> _save() async {
    final companyId = ref.read(activeCompanyIdProvider).valueOrNull;
    final billing = ref.read(activeCompanyInvoiceProfileProvider);
    final companyName = billing?.legalName ??
        ref.read(activeCompanyNameProvider).valueOrNull ??
        'Your business';
    final gstin = billing?.gstin ?? ref.read(businessProfileProvider).valueOrNull?.gstin;
    if (companyId == null) {
      _snack('Select a company from the dashboard first.');
      return;
    }
    if (_customer.text.trim().isEmpty) {
      _snack('Enter customer name.');
      return;
    }
    final amt = double.tryParse(_amount.text.trim());
    if (amt == null || amt <= 0) {
      _snack('Enter a valid invoice amount.');
      return;
    }
    final tax = double.tryParse(_tax.text.trim()) ?? 0;
    final invoiceNumber = _resolvedInvoiceNumber();

    setState(() => _saving = true);
    try {
      await ref.read(businessWritesRepositoryProvider).saveSaleInvoice(
            companyId: companyId,
            customerName: _customer.text,
            reference: invoiceNumber,
            amount: amt,
            taxPercent: tax,
            status: 'draft',
          );

      final data = InvoiceDocumentData(
        invoiceNumber: invoiceNumber,
        customerName: _customer.text.trim(),
        companyName: companyName,
        companyGstin: gstin,
        amount: amt,
        taxPercent: tax,
        issuedAt: DateTime.now(),
        notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      );

      final pdf = await _buildAndSavePdf(data);
      _lastPdf = pdf;

      if (!mounted) return;
      _snack('Invoice saved. PDF downloaded to Downloads/invoices.');

      await InvoiceCreatedSheet.show(
        context,
        invoiceNumber: invoiceNumber,
        pdfFile: pdf,
        onDownloadAgain: () async {
          final again = await _buildAndSavePdf(data);
          _lastPdf = again;
          if (mounted) _snack('PDF saved: ${again.path}');
        },
        onShareWhatsApp: () async {
          final file = _lastPdf ?? pdf;
          await InvoiceFileActions.sharePdf(
            file: file,
            customerName: data.customerName,
            invoiceNumber: invoiceNumber,
            preferWhatsApp: true,
          );
        },
      );
    } catch (e) {
      _snack('Could not save. Check Firebase connection, then try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final billing = ref.watch(activeCompanyInvoiceProfileProvider);
    final companyName = billing?.legalName ??
        ref.watch(activeCompanyNameProvider).valueOrNull ??
        'Your business';
    final gstin = billing?.gstin ?? ref.watch(businessProfileProvider).valueOrNull?.gstin;
    final style = ref.watch(invoiceStyleProvider);
    final previewData = _draftDocument(companyName, gstin);
    final userName = ref.watch(userDisplayNameProvider);
    final photoUrl = ref.watch(userPhotoUrlProvider);
    final profilePercent = ref.watch(profileCompletionPercentProvider);
    final hasCompany = ref.watch(activeCompanyIdProvider).valueOrNull != null;
    final invoicePercent = invoiceFormCompletionPercent(
      hasCompany: hasCompany,
      customer: _customer.text,
      amountText: _amount.text,
      taxText: _tax.text,
    );

    return FlowScaffold(
      title: 'Create Invoice',
      subtitle: 'Customize fonts & colours → save → PDF download & WhatsApp share',
      bottom: PrimaryButton(
        label: _saving ? 'Saving…' : 'Save & download PDF',
        onPressed: _saving ? null : _save,
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InvoiceCreationSideRail(
            profileCompletionPercent: profilePercent,
            invoiceCompletionPercent: invoicePercent,
            photoUrl: photoUrl,
            initials: _initials(userName),
            onProfileTap: () => context.push(AppRoutes.editProfile),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              children: [
                InvoiceLivePreview(data: previewData, style: style),
                const SizedBox(height: AppDimensions.md),
                InkWell(
                  onTap: () => setState(() => _showCustomize = !_showCustomize),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Icon(
                          _showCustomize ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text('Customize paper size, fonts, colours & logo'),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_showCustomize) ...[
                  const InvoiceStylePanel(),
                  const SizedBox(height: AppDimensions.md),
                ],
                const Divider(height: 24),
                _BillingCompanyBanner(
                  displayName: billing?.displayName ?? companyName,
                  gstin: gstin,
                  onChangeCompany: () => context.push(AppRoutes.companySelection),
                ),
                const SizedBox(height: AppDimensions.md),
                AppTextField(
                  label: 'Customer name',
                  controller: _customer,
                  prefixIcon: const Icon(LucideIcons.user, size: 20),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppDimensions.md),
                AppTextField(
                  label: 'Invoice number (optional)',
                  controller: _reference,
                  prefixIcon: const Icon(LucideIcons.fileText, size: 20),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppDimensions.md),
                AppTextField(
                  label: 'Amount (₹)',
                  controller: _amount,
                  keyboardType: TextInputType.number,
                  prefixIcon: const Icon(LucideIcons.banknote, size: 20),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppDimensions.md),
                AppTextField(
                  label: 'GST %',
                  controller: _tax,
                  keyboardType: TextInputType.number,
                  prefixIcon: const Icon(LucideIcons.percent, size: 20),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppDimensions.md),
                AppTextField(
                  label: 'Notes on invoice (optional)',
                  controller: _notes,
                  prefixIcon: const Icon(LucideIcons.stickyNote, size: 20),
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BillingCompanyBanner extends StatelessWidget {
  const _BillingCompanyBanner({
    required this.displayName,
    required this.gstin,
    required this.onChangeCompany,
  });

  final String displayName;
  final String? gstin;
  final VoidCallback onChangeCompany;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onChangeCompany,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Icon(LucideIcons.building2, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Bill from: $displayName', style: const TextStyle(fontWeight: FontWeight.w600)),
                    if (gstin != null && gstin!.isNotEmpty)
                      Text('GSTIN $gstin', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              TextButton(onPressed: onChangeCompany, child: const Text('Change')),
            ],
          ),
        ),
      ),
    );
  }
}