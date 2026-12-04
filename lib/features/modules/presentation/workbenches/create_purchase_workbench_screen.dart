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
import 'module_workbench_providers.dart';

class CreatePurchaseWorkbenchScreen extends ConsumerStatefulWidget {
  const CreatePurchaseWorkbenchScreen({super.key});

  @override
  ConsumerState<CreatePurchaseWorkbenchScreen> createState() => _CreatePurchaseWorkbenchScreenState();
}

class _CreatePurchaseWorkbenchScreenState extends ConsumerState<CreatePurchaseWorkbenchScreen> {
  final _supplier = TextEditingController();
  final _billNo = TextEditingController();
  final _amount = TextEditingController();
  var _saving = false;

  @override
  void dispose() {
    _supplier.dispose();
    _billNo.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final companyId = ref.read(activeCompanyIdProvider).valueOrNull;
    if (companyId == null) {
      _snack('Select a company first.');
      return;
    }
    final amt = double.tryParse(_amount.text.trim());
    if (_supplier.text.trim().isEmpty || amt == null || amt <= 0) {
      _snack('Supplier and valid amount are required.');
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(businessWritesRepositoryProvider).savePurchaseBill(
            companyId: companyId,
            supplierName: _supplier.text,
            billNo: _billNo.text,
            amount: amt,
          );
      if (!mounted) return;
      _snack('Purchase bill saved.');
      context.go(AppRoutes.home);
    } catch (_) {
      _snack('Save failed — check Firebase rules.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      title: 'New Purchase',
      subtitle: 'Purchases → Supplier bill',
      bottom: PrimaryButton(label: _saving ? 'Saving…' : 'Save purchase bill', onPressed: _saving ? null : _save),
      body: Column(
        children: [
          AppTextField(label: 'Supplier name', controller: _supplier, prefixIcon: const Icon(LucideIcons.truck, size: 20)),
          const SizedBox(height: AppDimensions.md),
          AppTextField(label: 'Bill number', controller: _billNo, prefixIcon: const Icon(LucideIcons.fileText, size: 20)),
          const SizedBox(height: AppDimensions.md),
          AppTextField(
            label: 'Amount (₹)',
            controller: _amount,
            keyboardType: TextInputType.number,
            prefixIcon: const Icon(LucideIcons.banknote, size: 20),
          ),
        ],
      ),
    );
  }
}