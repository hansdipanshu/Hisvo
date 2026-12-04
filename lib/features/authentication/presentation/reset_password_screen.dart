import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/auth_providers.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/flow_scaffold.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../navigation/app_routes.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  var _loading = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  PhoneAuthCredential? _credential() {
    final extra = GoRouterState.of(context).extra;
    if (extra is PhoneAuthCredential) return extra;
    return null;
  }

  Future<void> _updatePassword() async {
    final session = ref.read(passwordRecoverySessionProvider);
    if (session == null) {
      _snack('Session expired. Start from Forgot password.');
      context.go(AppRoutes.forgotPassword);
      return;
    }

    final credential = _credential();
    if (credential == null) {
      _snack('Verify OTP first.');
      context.go(AppRoutes.verification);
      return;
    }

    final password = _passwordController.text;
    if (password.length < 6) {
      _snack('Password must be at least 6 characters.');
      return;
    }
    if (password != _confirmController.text) {
      _snack('Passwords do not match.');
      return;
    }

    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).resetPasswordAfterPhoneOtp(
            userId: session.userId,
            newPassword: password,
            phoneCredential: credential,
          );
      ref.read(passwordRecoverySessionProvider.notifier).state = null;
      if (!mounted) return;
      _snack('Password updated. You are signed in.');
      context.go(AppRoutes.companySelection);
    } on FirebaseAuthException catch (e) {
      _snack(e.message ?? 'Could not update password.');
    } catch (_) {
      _snack('Could not update password. Deploy Firebase Functions (see functions/).');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      title: 'Reset Password',
      subtitle: 'After OTP verification',
      bottom: PrimaryButton(
        label: _loading ? 'Updating…' : 'Set new password',
        onPressed: _loading ? null : _updatePassword,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Choose a new password', style: AppTextStyles.screenHeading()),
          const SizedBox(height: 8),
          Text(
            'Your mobile OTP was verified. Set a new password for your User ID.',
            style: AppTextStyles.bodySecondary(),
          ),
          const SizedBox(height: AppDimensions.lg),
          AppCard(
            child: Column(
              children: [
                AppTextField(
                  label: 'New password',
                  hint: 'At least 6 characters',
                  controller: _passwordController,
                  obscureText: true,
                  prefixIcon: const Icon(LucideIcons.lock, size: 20),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Confirm password',
                  hint: '••••••••',
                  controller: _confirmController,
                  obscureText: true,
                  prefixIcon: const Icon(LucideIcons.lock, size: 20),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}