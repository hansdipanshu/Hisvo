import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/flow_scaffold.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../navigation/app_routes.dart';
import '../../company/data/company_providers.dart';
import '../data/profile_providers.dart';
import '../data/profile_qr_codec.dart';

class ProfileQrScreen extends ConsumerWidget {
  const ProfileQrScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(currentUserIdProvider);
    final profile = ref.watch(businessProfileProvider).valueOrNull;

    if (uid == null) {
      return const FlowScaffold(
        title: 'Profile QR',
        body: Center(child: Text('Sign in to view your QR code.')),
      );
    }

    final payload = ProfileQrCodec.encode(uid);
    final name = profile?.publicLegalName ?? profile?.displayName ?? 'HISVO profile';

    return FlowScaffold(
      title: 'Your profile QR',
      subtitle: 'Others can scan this to view your verified business profile',
      bottom: OutlinedButton.icon(
        onPressed: () => context.push(AppRoutes.profileScan),
        icon: const Icon(LucideIcons.scanLine, size: 18),
        label: const Text('Scan a profile'),
      ),
      body: Column(
        children: [
          AppCard(
            child: Column(
              children: [
                Text(name, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
                if (profile?.gstin != null) ...[
                  const SizedBox(height: 4),
                  Text(profile!.gstin!, style: Theme.of(context).textTheme.bodySmall),
                ],
                const SizedBox(height: AppDimensions.lg),
                QrImageView(
                  data: payload,
                  version: QrVersions.auto,
                  size: 240,
                  backgroundColor: Colors.white,
                  eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.primary),
                  dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: Colors.black),
                ),
                const SizedBox(height: AppDimensions.md),
                Text(
                  'Scan opens your public HISVO profile with GST details.',
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          if (profile?.profileComplete != true)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                'Complete GST verification in Edit profile for a full public card.',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
}