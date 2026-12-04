import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/module_flow_screen.dart';
import '../features/modules/presentation/workbenches/module_workbench_registry.dart';
import '../features/profile/presentation/logout_confirm_screen.dart';
import '../features/profile/presentation/profile_screen_registry.dart';
import 'app_routes.dart';
import 'flow_page_config.dart';
import 'flow_pages.dart';
import 'smooth_page.dart';

List<GoRoute> buildModuleFlowRoutes({required GlobalKey<NavigatorState> rootNavigatorKey}) {
  return moduleFlowPages.map((page) {
    if (page.path == AppRoutes.logoutScreen) {
      return GoRoute(
        path: page.path,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => smoothTransitionPage(
          key: state.pageKey,
          child: const LogoutConfirmScreen(),
        ),
      );
    }

    final workbenchBuilder = moduleWorkbenchBuilders[page.path];
    final profileBuilder = profileScreenBuilders[page.path];

    return GoRoute(
      path: page.path,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (context, state) {
        if (profileBuilder != null) {
          return smoothTransitionPage(
            key: state.pageKey,
            child: profileBuilder(),
          );
        }
        if (workbenchBuilder != null) {
          return smoothTransitionPage(
            key: state.pageKey,
            child: workbenchBuilder(),
          );
        }
        return smoothTransitionPage(
          key: state.pageKey,
          child: ModuleFlowScreen(
            title: page.title,
            flowPath: page.flowPath,
            icon: page.icon,
            description: page.description ?? _descriptionFor(page),
            continueRoute: page.continueRoute,
            continueLabel: page.continueLabel,
            links: page.links,
          ),
        );
      },
    );
  }).toList();
}

String _descriptionFor(FlowPageConfig page) {
  if (page.links.isNotEmpty) {
    return 'Use the links below for related actions.';
  }
  if (page.continueRoute != null) {
    return 'Tap Continue for the next step in ${page.title}.';
  }
  return '${page.title} — ready for your business data.';
}