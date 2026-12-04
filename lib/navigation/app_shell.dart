import 'package:flutter/material.dart';

import '../core/utils/responsive_helper.dart';
import 'mobile_bottom_navigation.dart';
import 'shell_top_bar.dart';
import 'web_sidebar_navigation.dart';

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.currentNav,
    required this.child,
  });

  final MainNavItem currentNav;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);

    if (isMobile) {
      return Scaffold(
        extendBody: true,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ShellTopBar(),
            Expanded(child: child),
          ],
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: MobileBottomNavigation(current: currentNav),
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          WebSidebarNavigation(current: currentNav),
          Expanded(child: child),
        ],
      ),
    );
  }
}