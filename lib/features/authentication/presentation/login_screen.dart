import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/config/hisvo_dev_flags.dart';
import '../data/auth_providers.dart';
import '../data/hisvo_auth_emails.dart';
import '../data/saved_login_store.dart';
import 'auth_navigation.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../navigation/app_routes.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _userIdController = TextEditingController();
  final _passwordController = TextEditingController();
  var _loading = false;
  var _rememberLogin = true;
  var _restoringFields = true;

  @override
  void initState() {
    super.initState();
    _restoreSavedLogin();
  }

  Future<void> _restoreSavedLogin() async {
    final remember = await SavedLoginStore.readRememberEnabled();
    final saved = await SavedLoginStore.read();
    if (!mounted) return;
    setState(() {
      _rememberLogin = remember;
      if (saved != null) {
        _userIdController.text = saved.userId;
        if (saved.password != null && saved.password!.isNotEmpty) {
          _passwordController.text = saved.password!;
        }
      } else if (kHisvoPrefillTestLogin) {
        _userIdController.text = kHisvoTestUserId;
        _passwordController.text = kHisvoTestPassword;
      }
      _restoringFields = false;
    });
  }

  @override
  void dispose() {
    _userIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final userId = _userIdController.text.trim();
    final password = _passwordController.text;
    final idError = HisvoAuthEmails.validateUserId(userId);
    if (idError != null) {
      _showMessage(idError);
      return;
    }
    if (password.isEmpty) {
      _showMessage('Enter your password.');
      return;
    }

    setState(() => _loading = true);
    try {
      final auth = ref.read(authRepositoryProvider);
      await auth.signInWithUserId(
        userId: userId,
        password: password,
        rememberLogin: _rememberLogin,
      );
      await SavedLoginStore.setRememberEnabled(_rememberLogin);
      final profile = await auth.lookupUsername(userId);
      if (!mounted) return;
      await completeAuthAndOpenDashboard(
        ref: ref,
        context: context,
        displayName: profile?.displayName ?? userId,
      );
    } on FirebaseAuthException catch (e) {
      _showMessage(_friendlyAuthError(e));
    } catch (_) {
      _showMessage('Sign in failed. Check your connection.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _friendlyAuthError(FirebaseAuthException e) {
    return switch (e.code) {
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' ||
      'invalid-login-credentials' =>
        'User ID or password is incorrect. If you are new, use Create account first.',
      'user-disabled' => 'This account has been disabled.',
      _ => e.message ?? 'Sign in failed (${e.code}).',
    };
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Sign In'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.screenPaddingMobile),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Welcome back', style: AppTextStyles.screenHeading()),
              const SizedBox(height: 8),
              Text(
                'Sign in with your User ID and password.',
                style: AppTextStyles.bodySecondary(),
              ),
              const SizedBox(height: 28),
              AppCard(
                child: Column(
                  children: [
                    AppTextField(
                      label: 'User ID',
                      hint: 'your_unique_id',
                      controller: _userIdController,
                      keyboardType: TextInputType.text,
                      prefixIcon: const Icon(LucideIcons.user, size: 20),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Password',
                      hint: '••••••••',
                      controller: _passwordController,
                      obscureText: true,
                      prefixIcon: const Icon(LucideIcons.lock, size: 20),
                    ),
                    const SizedBox(height: 8),
                    Material(
                      color: Colors.transparent,
                      child: CheckboxListTile(
                        value: _rememberLogin,
                        onChanged: _loading || _restoringFields
                            ? null
                            : (v) => setState(() => _rememberLogin = v ?? true),
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(
                          'Save User ID & password on this device',
                          style: AppTextStyles.bodySecondary(),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => context.push(AppRoutes.forgotPassword),
                        child: const Text('Forgot password?'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    PrimaryButton(
                      label: _loading ? 'Signing in…' : 'Sign in',
                      onPressed: _loading ? null : _signIn,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () => context.push(AppRoutes.registration),
                  child: const Text('Create account'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}