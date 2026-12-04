import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../navigation/flow_page_config.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'app_card.dart';
import 'flow_scaffold.dart';
import 'primary_button.dart';

/// One scrollable screen for an entire module wizard (no Continue → Continue stack).
class UnifiedModuleFlowScreen extends StatelessWidget {
  const UnifiedModuleFlowScreen({
    super.key,
    required this.steps,
    required this.primaryTitle,
    required this.flowPath,
    required this.icon,
  });

  final List<FlowPageConfig> steps;
  final String primaryTitle;
  final String flowPath;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final last = steps.last;
    final finishRoute = last.continueRoute;

    return FlowScaffold(
      title: primaryTitle,
      subtitle: flowPath,
      bottom: finishRoute == null
          ? null
          : PrimaryButton(
              label: last.continueLabel,
              onPressed: () => context.push(finishRoute),
            ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppCard(
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.lightBlue,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: AppColors.primary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Complete all steps on this screen, then tap "${last.continueLabel}".',
                      style: AppTextStyles.bodySecondary(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('Steps', style: AppTextStyles.sectionHeading().copyWith(fontSize: 16)),
            const SizedBox(height: 10),
            for (var i = 0; i < steps.length; i++) ...[
              _StepCard(index: i + 1, step: steps[i]),
              if (i < steps.length - 1) const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.index, required this.step});

  final int index;
  final FlowPageConfig step;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      showBorder: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: AppColors.lightBlue,
                child: Text(
                  '$index',
                  style: AppTextStyles.bodySecondary().copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(step.title, style: AppTextStyles.cardHeading()),
              ),
              Icon(step.icon, size: 20, color: AppColors.primary),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            step.description ?? 'Enter details for ${step.title.toLowerCase()}.',
            style: AppTextStyles.bodySecondary(),
          ),
          if (step.links.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (final link in step.links)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    const Text('•', style: TextStyle(color: AppColors.primary, fontSize: 16)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(link.label, style: AppTextStyles.bodySecondary()),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}