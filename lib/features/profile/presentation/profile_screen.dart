import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/shell_layout.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/flow_nav_list.dart';
import '../../../core/widgets/profile_avatar.dart';
import '../../../features/company/data/company_providers.dart';
import '../../../navigation/app_routes.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userName = ref.watch(userDisplayNameProvider);
    final companyName = ref.watch(activeCompanyNameProvider).valueOrNull ?? 'No company selected';
    final photoUrl = ref.watch(userPhotoUrlProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: ShellLayout.contentPadding(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Profile', style: AppTextStyles.screenHeading()),
              const SizedBox(height: 20),
              AppCard(
                child: Row(
                  children: [
                    ProfileAvatar(size: 56, imageUrl: photoUrl),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(userName, style: AppTextStyles.cardHeading()),
                          Text(companyName, style: AppTextStyles.bodySecondary()),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                padding: EdgeInsets.zero,
                child: FlowNavList(
                  items: [
                    FlowNavItem(
                      label: 'Company Profile',
                      icon: LucideIcons.building2,
                      onTap: () => context.push(AppRoutes.companyProfile),
                    ),
                    FlowNavItem(
                      label: 'Settings',
                      icon: LucideIcons.settings,
                      onTap: () {},
                    ),
                    FlowNavItem(
                      label: 'Notifications',
                      icon: LucideIcons.bell,
                      onTap: () {},
                    ),
                    FlowNavItem(
                      label: 'Sign out',
                      icon: LucideIcons.logOut,
                      onTap: () => context.push(AppRoutes.logoutScreen),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
