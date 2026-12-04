import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/widgets/module_flow_screen.dart';

class FlowPageConfig {
  const FlowPageConfig({
    required this.path,
    required this.title,
    required this.flowPath,
    this.icon = LucideIcons.layers,
    this.description,
    this.continueRoute,
    this.continueLabel = 'Continue',
    this.links = const [],
  });

  final String path;
  final String title;
  final String flowPath;
  final IconData icon;
  final String? description;
  final String? continueRoute;
  final String continueLabel;
  final List<FlowLink> links;
}