import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_providers.dart';
import '../data/phone_number_helper.dart';
import '../data/phone_otp_send_guard.dart';
import '../data/saved_login_store.dart';
import 'auth_navigation.dart';
import 'widgets/otp_resend_control.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/flow_scaffold.dart';
import '../../../core/widgets/primary_button.dart';

class LoginOtpScreen extends ConsumerStatefulWidget {
  const LoginOtpScreen({super.key});

  @override
  ConsumerState<LoginOtpScreen> createState() => _LoginOtpScreenState();
}

class _LoginOtpScreenState extends ConsumerState<LoginOtpScreen> {
  final _otpController = TextEditingController();
  var _verifying = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verifyAndSignIn() async {
    final session = ref.read(loginPendingSessionProvider);
    if (session == null || session.verificationId.isEmpty) {
      _snack('Sign in again from the login screen.');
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
      final phoneCred = auth.phoneCredential(verificationId: session.verificationId, smsCode: code);
      await auth.completeLoginWithPhoneOtp(session: session, phoneCredential: phoneCred);
      await PhoneOtpSendGuard.clearForPhone(session.phoneE164);
      await SavedLoginStore.setRememberEnabled(session.rememberLogin);
      ref.read(loginPendingSessionProvider.notifier).state = null;
      if (!mounted) return;
      _snack('Signed in successfully.');
      await completeAuthAndOpenDashboard(
        ref: ref,
        context: context,
        displayName: session.displayName,
      );
    } on FirebaseAuthException catch (e) {
      _snack(e.message ?? 'Invalid OTP. Check the code and try again.');
    } catch (_) {
      _snack('Could not verify OTP.');
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(loginPendingSessionProvider);
    final masked = session == null ? null : PhoneNumberHelper.mask(session.phoneE164);

    return FlowScaffold(
      title: 'Login OTP',
      subtitle: 'Verify it is you',
      bottom: PrimaryButton(
        label: _verifying ? 'Verifying…' : 'Verify & sign in',
        onPressed: _verifying ? null : _verifyAndSignIn,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Enter OTP', style: AppTextStyles.screenHeading()),
          const SizedBox(height: 8),
          Text(
            masked == null
                ? 'Enter the code sent to your registered mobile.'
                : '6-digit code sent to $masked',
            style: AppTextStyles.bodySecondary(),
          ),
          const SizedBox(height: AppDimensions.lg),
          AppCard(
            child: TextField(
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
          ),
          if (session != null) ...[
            const SizedBox(height: 8),
            Center(
              child: OtpResendControl(
                phoneE164: session.phoneE164,
                resendToken: session.resendToken,
                onResent: (verificationId, resendToken) async {
                  ref.read(loginPendingSessionProvider.notifier).state =
                      session.copyWith(verificationId: verificationId, resendToken: resendToken);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}