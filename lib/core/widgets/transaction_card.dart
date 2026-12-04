import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/currency_formatter.dart';
import 'status_badge.dart';

class TransactionCard extends StatelessWidget {
  const TransactionCard({
    super.key,
    required this.reference,
    required this.partyName,
    required this.amount,
    required this.status,
    this.isPurchase = false,
  });

  final String reference;
  final String partyName;
  final num amount;
  final HisvoDocumentStatus status;
  final bool isPurchase;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.softBlue,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isPurchase ? LucideIcons.shoppingCart : LucideIcons.fileText,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reference, style: AppTextStyles.cardHeading().copyWith(fontSize: 14)),
                Text(partyName, style: AppTextStyles.bodySecondary()),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatInr(amount),
                style: AppTextStyles.cardHeading(),
              ),
              const SizedBox(height: 4),
              StatusBadge(status: status),
            ],
          ),
        ],
      ),
    );
  }
}