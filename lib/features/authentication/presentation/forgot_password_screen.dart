import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/auth_providers.dart';
import '../data/hisvo_auth_emails.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/flow_scaffold.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../navigation/app_routes.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _userIdController = TextEditingController();
  var _loading = false;
  var _sent = false;

  @override
  void dispose() {
    _userIdController.dispose();
    super.dispose();
  }

  Future<void> _sendResetEmail() async {
    final userId = _userIdController.text.trim();
    final idError = HisvoAuthEmails.validateUserId(userId);
    if (idError != null) {
      _snack(idError);
      return;
    }

    setState(() => _loading = true);
    try {
      final auth = ref.read(authRepositoryProvider);
      final profile = await auth.lookupUsername(userId);
      if (profile == null) {
        _snack('User ID not found.');
        return;
      }
      await auth.sendPasswordResetForUserId(userId);
      if (!mounted) return;
      setState(() => _sent = true);
      _snack('Password reset email sent. Check your inbox.');
    } on FirebaseAuthException catch (e) {
      _snack(e.message ?? 'Could not send reset email.');
    } catch (_) {
      _snack('Could not send reset email. Check your connection.');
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
      title: 'Forgot Password',
      subtitle: 'Reset via email',
      bottom: PrimaryButton(
        label: _loading ? 'Sending…' : (_sent ? 'Back to sign in' : 'Send reset email'),
        onPressed: _loading
            ? null
            : _sent
                ? () => context.go(AppRoutes.login)
                : _sendResetEmail,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Reset your password', style: AppTextStyles.screenHeading()),
          const SizedBox(height: 8),
          Text(
            _sent
                ? 'Open the link in the email we sent to reset your password, then sign in with your User ID.'
                : 'Enter your User ID. We send a reset link to the email on your account.',
            style: AppTextStyles.bodySecondary(),
          ),
          const SizedBox(height: AppDimensions.lg),
          if (!_sent)
            AppCard(
              child: AppTextField(
                label: 'User ID',
                hint: 'Your HISVO User ID',
                controller: _userIdController,
                prefixIcon: const Icon(LucideIcons.user, size: 20),
              ),
            ),
        ],
      ),
    );
  }
}