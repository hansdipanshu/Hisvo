import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../data/auth_providers.dart';
import 'auth_navigation.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/flow_scaffold.dart';
import '../../../core/widgets/primary_button.dart';

class EmailVerificationScreen extends ConsumerStatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  ConsumerState<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends ConsumerState<EmailVerificationScreen> {
  var _checking = false;
  var _resending = false;

  Future<void> _checkVerified() async {
    setState(() => _checking = true);
    try {
      final verified = await ref.read(authRepositoryProvider).reloadEmailVerified();
      if (!mounted) return;
      if (verified) {
        _snack('Email verified!');
        final user = ref.read(firebaseAuthProvider).currentUser;
        await completeAuthAndOpenDashboard(
          ref: ref,
          context: context,
          displayName: user?.displayName ?? user?.email?.split('@').first ?? 'Account',
        );
        return;
      }
      _snack('Email not verified yet. Open the link in your inbox.');
    } catch (_) {
      _snack('Could not refresh status.');
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _resend() async {
    setState(() => _resending = true);
    try {
      await ref.read(authRepositoryProvider).resendVerificationEmail();
      _snack('Verification email sent again.');
    } catch (_) {
      _snack('Could not resend. Wait a minute and try again.');
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final email = ref.watch(firebaseAuthProvider).currentUser?.email ?? 'your email';

    return FlowScaffold(
      title: 'Verify email',
      subtitle: 'Required for international accounts',
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PrimaryButton(
            label: _checking ? 'Checking…' : 'I verified — continue',
            onPressed: _checking ? null : _checkVerified,
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _resending ? null : _resend,
            icon: const Icon(LucideIcons.mail, size: 18),
            label: Text(_resending ? 'Sending…' : 'Resend verification email'),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Check your inbox', style: AppTextStyles.screenHeading()),
          const SizedBox(height: 8),
          Text(
            'We sent a verification link to $email. Tap the link, then return here and press continue.',
            style: AppTextStyles.bodySecondary(),
          ),
          const SizedBox(height: AppDimensions.lg),
          const AppCard(
            child: Row(
              children: [
                Icon(LucideIcons.shieldCheck, size: 32),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Firebase Authentication secures your email & password. OTP SMS is used for India (+91) only.',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}