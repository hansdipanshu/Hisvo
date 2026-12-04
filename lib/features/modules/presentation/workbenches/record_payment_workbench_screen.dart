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

class RecordPaymentWorkbenchScreen extends ConsumerStatefulWidget {
  const RecordPaymentWorkbenchScreen({super.key});

  @override
  ConsumerState<RecordPaymentWorkbenchScreen> createState() => _RecordPaymentWorkbenchScreenState();
}

class _RecordPaymentWorkbenchScreenState extends ConsumerState<RecordPaymentWorkbenchScreen> {
  final _party = TextEditingController();
  final _amount = TextEditingController();
  var _mode = 'Cash';
  var _saving = false;

  @override
  void dispose() {
    _party.dispose();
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
    if (_party.text.trim().isEmpty || amt == null || amt <= 0) {
      _snack('Party name and amount are required.');
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(businessWritesRepositoryProvider).recordPayment(
            companyId: companyId,
            partyName: _party.text,
            amount: amt,
            mode: _mode,
          );
      if (!mounted) return;
      _snack('Payment recorded.');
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
      title: 'Record Payment',
      subtitle: 'Accounts → Receipt / payment',
      bottom: PrimaryButton(label: _saving ? 'Saving…' : 'Record payment', onPressed: _saving ? null : _save),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(label: 'Customer / supplier', controller: _party, prefixIcon: const Icon(LucideIcons.user, size: 20)),
          const SizedBox(height: AppDimensions.md),
          AppTextField(
            label: 'Amount (₹)',
            controller: _amount,
            keyboardType: TextInputType.number,
            prefixIcon: const Icon(LucideIcons.banknote, size: 20),
          ),
          const SizedBox(height: AppDimensions.md),
          DropdownButtonFormField<String>(
            value: _mode,
            decoration: const InputDecoration(labelText: 'Payment mode'),
            items: const [
              DropdownMenuItem(value: 'Cash', child: Text('Cash')),
              DropdownMenuItem(value: 'UPI', child: Text('UPI')),
              DropdownMenuItem(value: 'Bank', child: Text('Bank transfer')),
            ],
            onChanged: _saving ? null : (v) => setState(() => _mode = v ?? 'Cash'),
          ),
        ],
      ),
    );
  }
}