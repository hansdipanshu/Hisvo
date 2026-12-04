import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Green growth badge used on the Business Overview card.
class GrowthPill extends StatelessWidget {
  const GrowthPill({
    super.key,
    required this.percent,
    this.onDarkBackground = false,
  });

  final double percent;
  final bool onDarkBackground;

  @override
  Widget build(BuildContext context) {
    final fg = onDarkBackground ? const Color(0xFF86EFAC) : AppColors.success;
    final bg = onDarkBackground
        ? const Color(0xFF1FA84D).withValues(alpha: 0.35)
        : AppColors.successBackground;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.trendingUp, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            '+${percent.toStringAsFixed(1)}%',
            style: AppTextStyles.label(color: onDarkBackground ? const Color(0xFF86EFAC) : fg).copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}