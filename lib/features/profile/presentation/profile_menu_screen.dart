import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/config/hisvo_dev_flags.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/shell_layout.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/flow_nav_list.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../../features/company/data/company_providers.dart';
import '../../../navigation/app_routes.dart';
import '../data/business_profile_model.dart';
import '../data/pan_validator.dart';
import '../data/profile_providers.dart';
import 'widgets/profile_avatar_with_completion.dart';
import 'widgets/profile_completion_banner.dart';

class ProfileMenuScreen extends ConsumerWidget {
  const ProfileMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userName = ref.watch(userDisplayNameProvider);
    final companyName = ref.watch(activeCompanyNameProvider).valueOrNull ?? 'No company selected';
    final photoUrl = ref.watch(userPhotoUrlProvider);
    final completionPercent = ref.watch(profileCompletionPercentProvider);
    final profile = ref.watch(businessProfileProvider).valueOrNull;
    final initials = _initials(userName);

    final panOk = profile != null && isValidPanFormat(normalizePan(profile.pan ?? '') ?? '');
    final gstOk = profile?.gstVerified == true && (profile?.gstin?.isNotEmpty ?? false);

    final items = <FlowNavItem>[
      FlowNavItem(
        label: 'My profile',
        icon: LucideIcons.user,
        onTap: () => context.push(AppRoutes.viewProfile),
      ),
      FlowNavItem(
        label: 'Edit profile',
        icon: LucideIcons.pencil,
        onTap: () => context.push(AppRoutes.editProfile),
      ),
      FlowNavItem(
        label: panOk ? 'PAN card · ${profile!.pan}' : 'Add PAN card',
        icon: LucideIcons.idCard,
        onTap: () => context.push(AppRoutes.editProfile),
      ),
      FlowNavItem(
        label: gstOk ? 'GSTIN verified · ${profile!.gstin}' : 'Verify GSTIN (GST)',
        icon: LucideIcons.fileBadge,
        onTap: () => context.push(AppRoutes.editProfile),
      ),
      FlowNavItem(
        label: 'GST & tax management',
        icon: LucideIcons.percent,
        onTap: () => context.push(AppRoutes.gstDashboard),
      ),
      FlowNavItem(
        label: 'My QR code',
        icon: LucideIcons.qrCode,
        onTap: () => context.push(AppRoutes.profileQr),
      ),
      FlowNavItem(
        label: 'Scan profile',
        icon: LucideIcons.scanLine,
        onTap: () => context.push(AppRoutes.profileScan),
      ),
      FlowNavItem(
        label: 'Account settings',
        icon: LucideIcons.settings,
        onTap: () => context.push(AppRoutes.accountSettings),
      ),
      FlowNavItem(
        label: 'Security',
        icon: LucideIcons.shield,
        onTap: () => context.push(AppRoutes.securitySettings),
      ),
      FlowNavItem(
        label: 'Notification settings',
        icon: LucideIcons.bell,
        onTap: () => context.push(AppRoutes.notificationSettings),
      ),
      FlowNavItem(
        label: 'Company',
        icon: LucideIcons.building2,
        onTap: () => context.push(AppRoutes.companySelection),
      ),
      FlowNavItem(
        label: 'Help & support',
        icon: LucideIcons.lifeBuoy,
        onTap: () => context.push(AppRoutes.helpSupportDashboard),
      ),
      if (!kHisvoBypassAuth)
        FlowNavItem(
          label: 'Log out',
          icon: LucideIcons.logOut,
          onTap: () => context.go(AppRoutes.logoutScreen),
        ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: ShellLayout.contentPadding(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Profile', style: AppTextStyles.screenHeading()),
                    const SizedBox(height: 20),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ProfileAvatarWithCompletion(
                                completionPercent: completionPercent,
                                imageUrl: photoUrl,
                                initials: initials,
                                size: 56,
                                onTap: () => context.push(AppRoutes.viewProfile),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(userName, style: AppTextStyles.cardHeading()),
                                    Text(companyName, style: AppTextStyles.bodySecondary()),
                                    const SizedBox(height: 4),
                                    Text(
                                      completionPercent >= 100
                                          ? 'Profile complete'
                                          : 'Profile $completionPercent% complete',
                                      style: AppTextStyles.label(
                                        color: completionPercent >= 100
                                            ? AppColors.success
                                            : AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (profile != null) ...[
                            const SizedBox(height: 16),
                            ProfileCompletionBanner(profile: profile),
                          ] else ...[
                            const SizedBox(height: 12),
                            ProfileCompletionBanner(
                              profile: BusinessProfile(
                                userId: null,
                                displayName: userName,
                              ),
                            ),
                          ],
                          if (completionPercent < 100) ...[
                            const SizedBox(height: 14),
                            PrimaryButton(
                              label: 'Complete profile (PAN + GST)',
                              onPressed: () => context.push(AppRoutes.editProfile),
                              expand: true,
                            ),
                          ],
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _StatusChip(
                                label: panOk ? 'PAN added' : 'PAN missing',
                                ok: panOk,
                                icon: LucideIcons.idCard,
                              ),
                              _StatusChip(
                                label: gstOk ? 'GST verified' : 'GST pending',
                                ok: gstOk,
                                icon: LucideIcons.fileBadge,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const SectionHeader(title: 'Profile & settings'),
                    const SizedBox(height: 8),
                    AppCard(
                      padding: EdgeInsets.zero,
                      child: FlowNavList(items: items),
                    ),
                    SizedBox(height: ShellLayout.bottomInset(context)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.ok,
    required this.icon,
  });

  final String label;
  final bool ok;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final fg = ok ? AppColors.success : AppColors.warning;
    final bg = ok ? AppColors.successBackground : AppColors.warningBackground;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 6),
          Text(label, style: AppTextStyles.label(color: fg)),
        ],
      ),
    );
  }
}