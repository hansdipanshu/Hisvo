import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../navigation/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/responsive_helper.dart';
import '../utils/shell_layout.dart';

/// Standard HISVO screen shell for module / flow screens (UI-only).
class FlowScaffold extends StatelessWidget {
  const FlowScaffold({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.showBack = true,
    this.bottom,
  });

  final String title;
  final String? subtitle;
  final Widget body;
  final bool showBack;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final hPad = ResponsiveHelper.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: showBack
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.home),
              )
            : null,
        title: Text(title, style: AppTextStyles.cardHeading().copyWith(fontSize: 17)),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (subtitle != null)
            Padding(
              padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 8),
              child: Text(subtitle!, style: AppTextStyles.bodySecondary()),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: ShellLayout.flowScrollPadding(context).copyWith(left: hPad, right: hPad),
              child: body,
            ),
          ),
          if (bottom != null)
            SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 12),
                child: bottom!,
              ),
            ),
        ],
      ),
    );
  }
}