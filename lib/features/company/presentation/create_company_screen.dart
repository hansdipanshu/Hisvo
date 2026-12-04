import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/flow_scaffold.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../navigation/app_routes.dart';
import '../data/company_providers.dart';

class CreateCompanyScreen extends ConsumerStatefulWidget {
  const CreateCompanyScreen({super.key});

  @override
  ConsumerState<CreateCompanyScreen> createState() => _CreateCompanyScreenState();
}

class _CreateCompanyScreenState extends ConsumerState<CreateCompanyScreen> {
  final _nameController = TextEditingController();
  final _typeController = TextEditingController();
  var _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _typeController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _snack('Enter a company name.');
      return;
    }
    final uid = ref.read(currentUserIdProvider) ?? FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      _snack('Session expired. Sign in again.');
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(companyRepositoryProvider).createCompany(
            uid: uid,
            name: name,
            businessType: _typeController.text.trim(),
          );
      if (!mounted) return;
      context.go(AppRoutes.home);
    } catch (_) {
      _snack('Could not create company. Try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      title: 'Create Company',
      subtitle: 'New user onboarding',
      bottom: PrimaryButton(
        label: _saving ? 'Creating…' : 'Create workspace',
        onPressed: _saving ? null : _save,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Start your company workspace', style: AppTextStyles.screenHeading()),
          const SizedBox(height: AppDimensions.lg),
          AppCard(
            child: Column(
              children: [
                AppTextField(
                  label: 'Company name',
                  hint: 'Your business name',
                  controller: _nameController,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Business type',
                  hint: 'Trading / Manufacturing',
                  controller: _typeController,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}