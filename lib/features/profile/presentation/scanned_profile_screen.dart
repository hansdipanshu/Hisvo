import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/flow_scaffold.dart';
import '../../gst/data/gst_taxpayer_details.dart';
import '../data/profile_providers.dart';
import 'widgets/gst_details_card.dart';

class ScannedProfileScreen extends ConsumerWidget {
  const ScannedProfileScreen({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(publicProfileProvider(uid));

    return profileAsync.when(
      loading: () => const FlowScaffold(
        title: 'Scanned profile',
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => const FlowScaffold(
        title: 'Scanned profile',
        body: Center(child: Text('Could not load this profile.')),
      ),
      data: (public) {
        if (public == null) {
          return const FlowScaffold(
            title: 'Scanned profile',
            body: Center(child: Text('This user has not published a public profile yet.')),
          );
        }

        GstTaxpayerDetails? gst;
        if (public.gstin != null && public.legalName != null) {
          gst = GstTaxpayerDetails(
            gstin: public.gstin!,
            legalName: public.legalName!,
            tradeName: public.tradeName,
            state: public.state,
            regDate: public.regDate,
            status: public.status,
          );
        }

        return FlowScaffold(
          title: public.displayName,
          subtitle: public.userId != null ? 'User ID · ${public.userId}' : 'HISVO business profile',
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                child: Row(
                  children: [
                    const Icon(LucideIcons.userRound, size: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(public.displayName, style: Theme.of(context).textTheme.titleMedium),
                          if (public.userId != null) Text('@${public.userId}'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.md),
              if (gst != null)
                GstDetailsCard(details: gst, verified: true)
              else
                const Text('No GST details shared.'),
            ],
          ),
        );
      },
    );
  }
}