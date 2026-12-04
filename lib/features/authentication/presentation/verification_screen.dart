import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/auth_providers.dart';
import '../data/phone_number_helper.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/flow_scaffold.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../navigation/app_routes.dart';

/// OTP entry — only used from **Forgot password** (Firebase SMS).
class VerificationScreen extends ConsumerStatefulWidget {
  const VerificationScreen({super.key});

  @override
  ConsumerState<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends ConsumerState<VerificationScreen> {
  final _otpController = TextEditingController();
  var _verifying = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final session = ref.read(passwordRecoverySessionProvider);
    if (session == null || session.verificationId.isEmpty) {
      _snack('Start again from Forgot password.');
      context.go(AppRoutes.forgotPassword);
      return;
    }
    final code = _otpController.text.trim();
    if (code.length < 6) {
      _snack('Enter the 6-digit OTP.');
      return;
    }

    setState(() => _verifying = true);
    try {
      final auth = ref.read(authRepositoryProvider);
      final credential = auth.phoneCredential(verificationId: session.verificationId, smsCode: code);
      if (!mounted) return;
      context.push(AppRoutes.resetPassword, extra: credential);
    } catch (_) {
      _snack('Invalid or expired OTP. Try again.');
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(passwordRecoverySessionProvider);
    final masked = session == null ? null : PhoneNumberHelper.mask(session.phoneE164);

    return FlowScaffold(
      title: 'Enter OTP',
      subtitle: 'Forgot password',
      bottom: PrimaryButton(
        label: _verifying ? 'Verifying…' : 'Verify OTP',
        onPressed: _verifying ? null : _verify,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Firebase SMS code', style: AppTextStyles.screenHeading()),
          const SizedBox(height: 8),
          Text(
            masked == null
                ? 'Enter the code sent to your mobile.'
                : 'Enter the 6-digit code sent to $masked.',
            style: AppTextStyles.bodySecondary(),
          ),
          const SizedBox(height: AppDimensions.lg),
          AppCard(
            child: Column(
              children: [
                TextField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textAlign: TextAlign.center,
                  style: AppTextStyles.cardHeading().copyWith(fontSize: 24, letterSpacing: 8),
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: '••••••',
                    filled: true,
                    fillColor: AppColors.inputBackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () => context.go(AppRoutes.forgotPassword),
                  icon: const Icon(LucideIcons.refreshCw, size: 18),
                  label: const Text('Resend OTP'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}