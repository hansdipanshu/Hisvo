import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/dashboard_typography.dart';

class TrendIndicator extends StatelessWidget {
  const TrendIndicator({
    super.key,
    required this.percent,
    this.invertColors = false,
    this.compact = false,
  });

  final double percent;
  final bool invertColors;
  final bool compact;

  bool get isPositive => percent >= 0;

  @override
  Widget build(BuildContext context) {
    final upIsGood = !invertColors;
    final good = upIsGood ? isPositive : !isPositive;
    final color = good ? AppColors.success : AppColors.error;
    final icon = isPositive ? LucideIcons.trendingUp : LucideIcons.trendingDown;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: compact ? 12 : 14, color: color),
        const SizedBox(width: 2),
        Text(
          '${isPositive ? '+' : ''}${percent.toStringAsFixed(1)}%',
          style: DashboardTypography.trendPercent(color, compact: compact),
        ),
      ],
    );
  }
}