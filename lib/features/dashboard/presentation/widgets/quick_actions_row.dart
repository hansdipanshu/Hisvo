import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../navigation/app_routes.dart';
import '../../../../core/widgets/quick_action_card.dart';

class QuickActionsRow extends StatelessWidget {
  const QuickActionsRow({super.key});

  @override
  Widget build(BuildContext context) {
    final gap = MediaQuery.sizeOf(context).width < 360 ? 6.0 : 10.0;

    return Row(
      children: [
        Expanded(
          child: QuickActionCard(
            icon: LucideIcons.filePlus,
            label: 'Create\nInvoice',
            onTap: () => context.push(AppRoutes.createInvoice),
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          child: QuickActionCard(
            icon: LucideIcons.shoppingCart,
            label: 'New\nPurchase',
            onTap: () => context.push(AppRoutes.createPurchaseBill),
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          child: QuickActionCard(
            icon: LucideIcons.package,
            label: 'Add\nProduct',
            onTap: () => context.push(AppRoutes.addProduct),
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          child: QuickActionCard(
            icon: LucideIcons.userPlus,
            label: 'Add\nCustomer',
            onTap: () => context.push(AppRoutes.addCustomer),
          ),
        ),
      ],
    );
  }
}