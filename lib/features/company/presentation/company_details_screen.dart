import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/flow_scaffold.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../navigation/app_routes.dart';

class CompanyDetailsScreen extends StatelessWidget {
  const CompanyDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      title: 'Company Details',
      subtitle: 'Enter Company Details',
      bottom: PrimaryButton(
        label: 'Continue',
        onPressed: () => context.push(AppRoutes.businessConfig),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Business information', style: AppTextStyles.screenHeading()),
          const SizedBox(height: AppDimensions.lg),
          const AppCard(
            child: Column(
              children: [
                AppTextField(label: 'GSTIN', hint: '22AAAAA0000A1Z5'),
                SizedBox(height: 16),
                AppTextField(label: 'Address', hint: 'Street, City, State'),
                SizedBox(height: 16),
                AppTextField(label: 'Contact email', hint: 'billing@company.com'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}