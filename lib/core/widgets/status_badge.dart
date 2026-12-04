import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum HisvoDocumentStatus { paid, pending, overdue, draft }

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final HisvoDocumentStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status) {
      HisvoDocumentStatus.paid => ('Paid', AppColors.successBackground, AppColors.success),
      HisvoDocumentStatus.pending => ('Pending', AppColors.warningBackground, AppColors.warning),
      HisvoDocumentStatus.overdue => ('Overdue', AppColors.errorBackground, AppColors.error),
      HisvoDocumentStatus.draft => ('Draft', AppColors.softBlue, AppColors.mutedText),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: AppTextStyles.label(color: fg).copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}