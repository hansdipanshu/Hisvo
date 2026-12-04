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

class AddCustomerWorkbenchScreen extends ConsumerStatefulWidget {
  const AddCustomerWorkbenchScreen({super.key});

  @override
  ConsumerState<AddCustomerWorkbenchScreen> createState() => _AddCustomerWorkbenchScreenState();
}

class _AddCustomerWorkbenchScreenState extends ConsumerState<AddCustomerWorkbenchScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  var _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final companyId = ref.read(activeCompanyIdProvider).valueOrNull;
    if (companyId == null) {
      _snack('Select a company first.');
      return;
    }
    if (_name.text.trim().isEmpty || _phone.text.trim().length < 10) {
      _snack('Name and 10-digit mobile are required.');
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(businessWritesRepositoryProvider).saveCustomer(
            companyId: companyId,
            name: _name.text,
            phone: _phone.text,
            email: _email.text,
          );
      if (!mounted) return;
      _snack('Customer saved.');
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
      title: 'Add Customer',
      subtitle: 'Customers → New party',
      bottom: PrimaryButton(label: _saving ? 'Saving…' : 'Save customer', onPressed: _saving ? null : _save),
      body: Column(
        children: [
          AppTextField(label: 'Customer name', controller: _name, prefixIcon: const Icon(LucideIcons.user, size: 20)),
          const SizedBox(height: AppDimensions.md),
          AppTextField(
            label: 'Mobile',
            controller: _phone,
            keyboardType: TextInputType.phone,
            prefixIcon: const Icon(LucideIcons.phone, size: 20),
          ),
          const SizedBox(height: AppDimensions.md),
          AppTextField(
            label: 'Email (optional)',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: const Icon(LucideIcons.mail, size: 20),
          ),
        ],
      ),
    );
  }
}