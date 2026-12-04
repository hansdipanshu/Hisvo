import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../data/profile_completion.dart';
import '../../data/business_profile_model.dart';

class ProfileCompletionBanner extends StatelessWidget {
  const ProfileCompletionBanner({super.key, required this.profile});

  final BusinessProfile profile;

  @override
  Widget build(BuildContext context) {
    final percent = ProfileCompletion.percentFor(profile);
    final missing = ProfileCompletion.missingLabels(profile);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: percent / 100,
                  minHeight: 8,
                  backgroundColor: AppColors.border.withValues(alpha: 0.35),
                  color: percent >= 100 ? AppColors.success : AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text('$percent%', style: AppTextStyles.cardHeading().copyWith(fontSize: 15)),
          ],
        ),
        if (percent < 100 && missing.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            'Add: ${missing.join(' · ')}',
            style: AppTextStyles.bodySecondary().copyWith(fontSize: 12),
          ),
        ],
      ],
    );
  }
}