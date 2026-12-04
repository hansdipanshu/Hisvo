import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/auth_providers.dart';
import '../data/hisvo_auth_emails.dart';
import '../data/saved_login_store.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/flow_scaffold.dart';
import '../../../core/widgets/primary_button.dart';
import 'auth_navigation.dart';

class RegistrationScreen extends ConsumerStatefulWidget {
  const RegistrationScreen({super.key});

  @override
  ConsumerState<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends ConsumerState<RegistrationScreen> {
  final _userIdController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  var _loading = false;

  @override
  void dispose() {
    _userIdController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String? _validateEmail(String raw) {
    final email = raw.trim().toLowerCase();
    if (!email.contains('@') || !email.contains('.')) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  Future<void> _createAccount() async {
    final userId = _userIdController.text.trim();
    final idError = HisvoAuthEmails.validateUserId(userId);
    if (idError != null) {
      _snack(idError);
      return;
    }
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _snack('Enter your full name.');
      return;
    }
    final emailError = _validateEmail(_emailController.text);
    if (emailError != null) {
      _snack(emailError);
      return;
    }
    final email = _emailController.text.trim().toLowerCase();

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
      final auth = ref.read(authRepositoryProvider);
      if (await auth.isUserIdTaken(userId)) {
        _snack('This User ID is already taken. Choose another or sign in.');
        return;
      }

      await auth.registerWithUserIdPassword(
        userId: userId,
        password: password,
        displayName: name,
        contactEmail: email,
      );
      await SavedLoginStore.setRememberEnabled(true);
      if (!mounted) return;
      _snack('Account created.');
      await completeAuthAndOpenDashboard(ref: ref, context: context, displayName: name);
    } on FirebaseAuthException catch (e) {
      _snack(_registrationMessage(e));
    } catch (_) {
      _snack('Registration failed. Check your connection.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _registrationMessage(FirebaseAuthException e) {
    return switch (e.code) {
      'email-already-in-use' => 'This email is already registered. Sign in instead.',
      'weak-password' => 'Password is too weak. Use at least 6 characters.',
      'invalid-email' => 'Email format is invalid.',
      'operation-not-allowed' => 'Sign-up is disabled in Firebase Console → Authentication.',
      'network-request-failed' => 'No network. Check connection.',
      _ => e.message ?? 'Registration failed (${e.code}).',
    };
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 5)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      title: 'Create Account',
      subtitle: 'Create your HISVO account',
      bottom: PrimaryButton(
        label: _loading ? 'Please wait…' : 'Create account',
        onPressed: _loading ? null : _createAccount,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Register for HISVO', style: AppTextStyles.screenHeading()),
          const SizedBox(height: 8),
          Text(
            'Choose a User ID and password. Your email is used for sign-in and password recovery.',
            style: AppTextStyles.bodySecondary(),
          ),
          const SizedBox(height: AppDimensions.lg),
          AppCard(
            child: Column(
              children: [
                AppTextField(
                  label: 'User ID',
                  hint: 'letters, numbers, underscore (3–24)',
                  controller: _userIdController,
                  prefixIcon: const Icon(LucideIcons.user, size: 20),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Full name',
                  hint: 'Your name',
                  controller: _nameController,
                  prefixIcon: const Icon(LucideIcons.user, size: 20),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Email',
                  hint: 'you@example.com',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: const Icon(LucideIcons.mail, size: 20),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Password',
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