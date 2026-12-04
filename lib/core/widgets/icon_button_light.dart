import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Circular header action (matches dashboard reference bell).
class IconButtonLight extends StatelessWidget {
  const IconButtonLight({
    super.key,
    required this.icon,
    this.onPressed,
    this.showDot = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: Ink(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.white,
                border: Border.all(color: AppColors.border.withValues(alpha: 0.65)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14102D50),
                    blurRadius: 14,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icon, color: AppColors.primary, size: 22),
            ),
          ),
        ),
        if (showDot)
          Positioned(
            right: 3,
            top: 3,
            child: Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.white, width: 1.5),
              ),
            ),
          ),
      ],
    );
  }
}