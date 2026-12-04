import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../authentication/data/auth_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/flow_scaffold.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../navigation/app_routes.dart';

class LogoutConfirmScreen extends ConsumerStatefulWidget {
  const LogoutConfirmScreen({super.key});

  @override
  ConsumerState<LogoutConfirmScreen> createState() => _LogoutConfirmScreenState();
}

class _LogoutConfirmScreenState extends ConsumerState<LogoutConfirmScreen> {
  var _busy = false;

  Future<void> _confirmLogout() async {
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).signOut();
      if (!mounted) return;
      context.go(AppRoutes.welcome);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      title: 'Log out',
      subtitle: 'Profile & settings',
      bottom: PrimaryButton(
        label: _busy ? 'Signing out…' : 'Confirm logout',
        onPressed: _busy ? null : _confirmLogout,
      ),
      body: AppCard(
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.lightBlue,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(LucideIcons.logOut, color: AppColors.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                'You will need your User ID and password to sign in again.',
                style: AppTextStyles.bodySecondary(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}