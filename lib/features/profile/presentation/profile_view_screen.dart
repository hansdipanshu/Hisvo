import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/flow_scaffold.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../navigation/app_routes.dart';
import '../../company/data/company_providers.dart';
import '../data/profile_completion.dart';
import '../data/profile_providers.dart';
import 'widgets/gst_details_card.dart';
import 'widgets/profile_avatar_with_completion.dart';
import 'widgets/profile_completion_banner.dart';

class ProfileViewScreen extends ConsumerWidget {
  const ProfileViewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(businessProfileProvider);
    final uid = ref.watch(currentUserIdProvider);
    final photoUrl = ref.watch(userPhotoUrlProvider);

    return profileAsync.when(
      loading: () => const FlowScaffold(
        title: 'Your profile',
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => FlowScaffold(
        title: 'Your profile',
        body: Center(child: Text('Could not load profile', style: Theme.of(context).textTheme.bodyMedium)),
      ),
      data: (profile) {
        final percent = ProfileCompletion.percentFor(profile);
        final complete = ProfileCompletion.isFullyComplete(profile);
        final initials = _initials(profile.displayName);

        return FlowScaffold(
          title: 'Your profile',
          subtitle: complete ? 'Profile complete · share via QR' : '$percent% complete',
          bottom: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (complete)
                PrimaryButton(
                  label: 'My QR code',
                  onPressed: uid == null ? null : () => context.push(AppRoutes.profileQr),
                ),
              if (complete) const SizedBox(height: AppDimensions.sm),
              OutlinedButton.icon(
                onPressed: () => context.push(AppRoutes.profileScan),
                icon: const Icon(LucideIcons.scanLine, size: 18),
                label: const Text('Scan another profile'),
              ),
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ProfileAvatarWithCompletion(
                    completionPercent: percent,
                    imageUrl: photoUrl,
                    initials: initials,
                    size: 72,
                    onTap: () => context.push(AppRoutes.editProfile),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(profile.displayName, style: Theme.of(context).textTheme.titleMedium),
                        if (profile.userId != null) Text('@${profile.userId}'),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.md),
              ProfileCompletionBanner(profile: profile),
              const SizedBox(height: AppDimensions.lg),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Contact', style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 8),
                    _infoRow('Display name', profile.displayName),
                    if (profile.phone != null) _infoRow('Phone', profile.phone!),
                    if (profile.businessName != null) _infoRow('Business name', profile.businessName!),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tax identifiers', style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 8),
                    _infoRow('PAN', profile.pan ?? '—'),
                    _infoRow(
                      'GSTIN',
                      profile.gstin ?? '—',
                      trailing: profile.gstVerified
                          ? const Icon(LucideIcons.badgeCheck, size: 18, color: Colors.green)
                          : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.md),
              if (profile.gst != null)
                GstDetailsCard(details: profile.gst!, verified: profile.gstVerified)
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Verify GSTIN in Edit profile to load legal name and registration status.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ),
              if (!complete) ...[
                const SizedBox(height: AppDimensions.md),
                OutlinedButton.icon(
                  onPressed: () => context.push(AppRoutes.editProfile),
                  icon: const Icon(LucideIcons.pencil, size: 18),
                  label: const Text('Complete profile'),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Widget _infoRow(String label, String value, {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 120, child: Text(label)),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
          if (trailing != null) trailing,
        ],
      ),
    );
  }
}