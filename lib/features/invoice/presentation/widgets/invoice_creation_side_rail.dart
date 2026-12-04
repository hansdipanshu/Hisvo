import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../profile/presentation/widgets/profile_avatar_with_completion.dart';

/// Profile + invoice form completion shown on the left of Create Invoice.
class InvoiceCreationSideRail extends StatelessWidget {
  const InvoiceCreationSideRail({
    super.key,
    required this.profileCompletionPercent,
    required this.invoiceCompletionPercent,
    required this.initials,
    this.photoUrl,
    this.onProfileTap,
  });

  final int profileCompletionPercent;
  final int invoiceCompletionPercent;
  final String initials;
  final String? photoUrl;
  final VoidCallback? onProfileTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      child: Column(
        children: [
          ProfileAvatarWithCompletion(
            completionPercent: profileCompletionPercent,
            imageUrl: photoUrl,
            initials: initials,
            size: 52,
            onTap: onProfileTap,
          ),
          const SizedBox(height: 6),
          Text(
            'Profile',
            style: AppTextStyles.label(color: AppColors.secondaryText),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          _VerticalPercent(
            label: 'Invoice',
            percent: invoiceCompletionPercent,
          ),
        ],
      ),
    );
  }
}

class _VerticalPercent extends StatelessWidget {
  const _VerticalPercent({required this.label, required this.percent});

  final String label;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final progress = (percent / 100).clamp(0.0, 1.0);
    final color = percent >= 100 ? AppColors.success : AppColors.primary;

    return Column(
      children: [
        SizedBox(
          height: 120,
          width: 28,
          child: Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.border.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  heightFactor: progress,
                  widthFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: -6,
                bottom: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.white, width: 1.5),
                  ),
                  child: Text(
                    '$percent%',
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: AppTextStyles.label(color: AppColors.secondaryText),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}