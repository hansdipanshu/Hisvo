import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../navigation/app_routes.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.screenPaddingMobile),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.lightBlue,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(LucideIcons.building2, color: AppColors.primary, size: 48),
              ),
              const SizedBox(height: 24),
              Text('Manage your business\nwith clarity', style: AppTextStyles.dashboardHeading()),
              const SizedBox(height: 12),
              Text(
                'Sales, purchases, inventory, accounting, and GST — in one premium workspace built for growing companies.',
                style: AppTextStyles.body(color: AppColors.secondaryText),
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Login / Register',
                onPressed: () => context.go(AppRoutes.login),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}