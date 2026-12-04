import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'app_card.dart';
import 'flow_nav_list.dart';
import 'flow_scaffold.dart';
import 'primary_button.dart';

class FlowLink {
  const FlowLink({required this.label, required this.route});

  final String label;
  final String route;
}

/// Placeholder module screen with design-system UI and flow navigation.
class ModuleFlowScreen extends StatelessWidget {
  const ModuleFlowScreen({
    super.key,
    required this.title,
    required this.flowPath,
    this.description,
    this.icon = LucideIcons.layers,
    this.continueRoute,
    this.continueLabel = 'Continue',
    this.links = const [],
  });

  final String title;
  final String flowPath;
  final String? description;
  final IconData icon;
  final String? continueRoute;
  final String continueLabel;
  final List<FlowLink> links;

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      title: title,
      subtitle: flowPath,
      bottom: continueRoute == null
          ? null
          : PrimaryButton(
              label: continueLabel,
              onPressed: () => context.push(continueRoute!),
            ),
      body: Column(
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTextStyles.cardHeading()),
                      const SizedBox(height: 4),
                      Text(
                        description ?? 'Screen UI ready — backend connection pending.',
                        style: AppTextStyles.bodySecondary(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (links.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text('Flow navigation', style: AppTextStyles.sectionHeading().copyWith(fontSize: 16)),
            const SizedBox(height: 8),
            AppCard(
              padding: EdgeInsets.zero,
              showBorder: true,
              child: FlowNavList(
                items: [
                  for (final link in links)
                    FlowNavItem(
                      label: link.label,
                      onTap: () => context.push(link.route),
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