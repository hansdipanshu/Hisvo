import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/config/hisvo_dev_flags.dart';
import '../../../navigation/app_routes.dart';
import '../data/saved_login_store.dart';
import '../../company/data/company_providers.dart';
import '../data/auth_gate.dart';
import '../data/auth_providers.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1400), _routeNext);
  }

  Future<void> _routeNext() async {
    if (!mounted) return;

    // Internal dev: skip login/OTP until Firebase Phone Auth is configured.
    if (kHisvoBypassAuth) {
      await SavedLoginStore.clear();
      if (!mounted) return;
      context.go(AppRoutes.home);
      return;
    }

    final auth = ref.read(authRepositoryProvider);
    final user = await auth.waitForPersistedUser();
    if (!mounted) return;
    if (user == null && !HisvoAuthGate.instance.isAuthenticated) {
      context.go(AppRoutes.welcome);
      return;
    }
    if (user == null) {
      final retry = await auth.waitForPersistedUser(timeout: const Duration(seconds: 6));
      if (!mounted) return;
      if (retry == null) {
        context.go(AppRoutes.welcome);
        return;
      }
      await HisvoAuthGate.instance.noteLoggedIn(retry.uid);
      try {
        final repo = ref.read(companyRepositoryProvider);
        await repo.ensureDefaultWorkspace(
              uid: retry.uid,
              displayName: retry.displayName ?? '',
            );
        await repo.ensureDemoCompanies(retry.uid);
      } catch (_) {}
      if (!mounted) return;
      context.go(AppRoutes.home);
      return;
    }
    await HisvoAuthGate.instance.noteLoggedIn(user.uid);
    try {
      final repo = ref.read(companyRepositoryProvider);
      await repo.ensureDefaultWorkspace(
            uid: user.uid,
            displayName: user.displayName ?? '',
          );
      await repo.ensureDemoCompanies(user.uid);
    } catch (_) {}
    if (!mounted) return;
    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    const logoSize = 128.0;
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/app_icon.png',
              width: logoSize,
              height: logoSize,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 24),
            Text(
              'Business Management & Accounting',
              style: AppTextStyles.bodySecondary(),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}