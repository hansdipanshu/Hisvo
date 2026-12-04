import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/flow_scaffold.dart';

/// Section 20 — in-app reference for cross-module navigation rules.
class SystemRulesScreen extends StatelessWidget {
  const SystemRulesScreen({super.key});

  static const _rules = [
    'Every company maintains separate business records.',
    'Users only access modules permitted by assigned roles.',
    'Sales invoices update inventory and accounting records.',
    'Purchase bills update inventory and supplier accounting.',
    'Customer and supplier ledgers reflect their transactions.',
    'Financial calculations use validated transaction data.',
    'Documents are reachable from their transaction records.',
    'Reports use selected company data and date filters.',
    'Data will synchronize across Android, iOS, and Web.',
    'Major operations provide clear success and error feedback.',
  ];

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      title: 'System navigation rules',
      subtitle: 'Section 20',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCard(
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.lightBlue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(LucideIcons.shieldCheck, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'These rules govern how modules connect once backend sync is live.',
                    style: AppTextStyles.bodySecondary(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(_rules.length, (i) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: AppColors.lightBlue,
                      child: Text(
                        '${i + 1}',
                        style: AppTextStyles.label().copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(_rules[i], style: AppTextStyles.body())),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}