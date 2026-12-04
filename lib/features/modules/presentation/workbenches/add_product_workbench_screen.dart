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

class AddProductWorkbenchScreen extends ConsumerStatefulWidget {
  const AddProductWorkbenchScreen({super.key});

  @override
  ConsumerState<AddProductWorkbenchScreen> createState() => _AddProductWorkbenchScreenState();
}

class _AddProductWorkbenchScreenState extends ConsumerState<AddProductWorkbenchScreen> {
  final _name = TextEditingController();
  final _sku = TextEditingController();
  final _price = TextEditingController();
  final _stock = TextEditingController(text: '0');
  var _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _sku.dispose();
    _price.dispose();
    _stock.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final companyId = ref.read(activeCompanyIdProvider).valueOrNull;
    if (companyId == null) {
      _snack('Select a company first.');
      return;
    }
    final price = double.tryParse(_price.text.trim()) ?? 0;
    final stock = double.tryParse(_stock.text.trim()) ?? 0;
    if (_name.text.trim().isEmpty) {
      _snack('Product name is required.');
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(businessWritesRepositoryProvider).saveProduct(
            companyId: companyId,
            name: _name.text,
            sku: _sku.text,
            salePrice: price,
            openingStock: stock,
          );
      if (!mounted) return;
      _snack('Product saved.');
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
      title: 'Add Product',
      subtitle: 'Inventory → Product master',
      bottom: PrimaryButton(label: _saving ? 'Saving…' : 'Save product', onPressed: _saving ? null : _save),
      body: Column(
        children: [
          AppTextField(label: 'Product name', controller: _name, prefixIcon: const Icon(LucideIcons.package, size: 20)),
          const SizedBox(height: AppDimensions.md),
          AppTextField(label: 'SKU / HSN', controller: _sku, prefixIcon: const Icon(LucideIcons.tag, size: 20)),
          const SizedBox(height: AppDimensions.md),
          AppTextField(
            label: 'Sale price (₹)',
            controller: _price,
            keyboardType: TextInputType.number,
            prefixIcon: const Icon(LucideIcons.tag, size: 20),
          ),
          const SizedBox(height: AppDimensions.md),
          AppTextField(
            label: 'Opening stock',
            controller: _stock,
            keyboardType: TextInputType.number,
            prefixIcon: const Icon(LucideIcons.package, size: 20),
          ),
        ],
      ),
    );
  }
}