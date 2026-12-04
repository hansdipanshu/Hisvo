import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class FlowNavItem {
  const FlowNavItem({
    required this.label,
    required this.onTap,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
}

/// Module link list without dividers (smooth grouped navigation).
class FlowNavList extends StatelessWidget {
  const FlowNavList({
    super.key,
    required this.items,
    this.dense = true,
  });

  final List<FlowNavItem> items;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < items.length; i++)
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: items[i].onTap,
              borderRadius: BorderRadius.vertical(
                top: i == 0 ? const Radius.circular(16) : Radius.zero,
                bottom: i == items.length - 1 ? const Radius.circular(16) : Radius.zero,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: dense ? 14 : 16,
                ),
                child: Row(
                  children: [
                    if (items[i].icon != null) ...[
                      Icon(items[i].icon, color: AppColors.primary, size: 22),
                      const SizedBox(width: 14),
                    ],
                    Expanded(child: Text(items[i].label, style: AppTextStyles.body())),
                    const Icon(LucideIcons.chevronRight, size: 18, color: AppColors.mutedText),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}