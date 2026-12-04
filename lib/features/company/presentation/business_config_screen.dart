import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/flow_scaffold.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../navigation/app_routes.dart';

class BusinessConfigScreen extends StatelessWidget {
  const BusinessConfigScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      title: 'Business Configuration',
      subtitle: 'Configure Business Information → Dashboard',
      bottom: PrimaryButton(
        label: 'Go to Main Dashboard',
        onPressed: () => context.go(AppRoutes.home),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Configure your workspace', style: AppTextStyles.screenHeading()),
          const SizedBox(height: AppDimensions.lg),
          const AppCard(
            child: Column(
              children: [
                AppTextField(label: 'Financial year start', hint: 'April'),
                SizedBox(height: 16),
                AppTextField(label: 'Default currency', hint: 'INR (₹)'),
                SizedBox(height: 16),
                AppTextField(label: 'Invoice prefix', hint: 'INV'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}