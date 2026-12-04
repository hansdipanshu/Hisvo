import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/profile_avatar.dart';

/// Avatar with profile completion % badge at the bottom-left.
class ProfileAvatarWithCompletion extends StatelessWidget {
  const ProfileAvatarWithCompletion({
    super.key,
    required this.completionPercent,
    this.imageUrl,
    this.size = 56,
    this.initials = 'U',
    this.onTap,
  });

  final int completionPercent;
  final String? imageUrl;
  final double size;
  final String initials;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final badgeSize = size * 0.46;
    final progress = (completionPercent / 100).clamp(0.0, 1.0);

    final avatar = Stack(
      clipBehavior: Clip.none,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(
            value: progress,
            strokeWidth: 3,
            backgroundColor: AppColors.border.withValues(alpha: 0.4),
            color: completionPercent >= 100 ? AppColors.success : AppColors.primary,
          ),
        ),
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: ProfileAvatar(size: size - 6, imageUrl: imageUrl, initials: initials),
          ),
        ),
        Positioned(
          left: -2,
          bottom: -2,
          child: Container(
            width: badgeSize,
            height: badgeSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: completionPercent >= 100 ? AppColors.success : AppColors.primary,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.white, width: 2),
              boxShadow: const [
                BoxShadow(color: Color(0x22000000), blurRadius: 4, offset: Offset(0, 1)),
              ],
            ),
            child: Text(
              '$completionPercent%',
              style: TextStyle(
                color: AppColors.white,
                fontSize: badgeSize * 0.28,
                fontWeight: FontWeight.w700,
                height: 1,
              ),
            ),
          ),
        ),
      ],
    );

    if (onTap == null) return avatar;
    return GestureDetector(onTap: onTap, child: avatar);
  }
}