import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../gst/data/gst_taxpayer_details.dart';

class GstDetailsCard extends StatelessWidget {
  const GstDetailsCard({super.key, required this.details, this.verified = false});

  final GstTaxpayerDetails details;
  final bool verified;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                verified ? LucideIcons.badgeCheck : LucideIcons.building2,
                color: verified ? AppColors.success : AppColors.primary,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  verified ? 'GSTIN verified' : 'GST taxpayer details',
                  style: AppTextStyles.cardHeading(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _row('GSTIN', details.gstin),
          _row('Legal name', details.legalName),
          if (details.tradeName != null) _row('Trade name', details.tradeName!),
          if (details.state != null) _row('State', details.state!),
          if (details.regDate != null) _row('Registration', details.regDate!),
          if (details.status != null) _row('Status', details.status!),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 110, child: Text(label, style: AppTextStyles.bodySecondary())),
          Expanded(child: Text(value, style: AppTextStyles.body())),
        ],
      ),
    );
  }
}