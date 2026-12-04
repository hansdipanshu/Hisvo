import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_radius.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.backgroundColor,
    this.borderRadius,
    this.showBorder = true,
    this.gradient,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final double? borderRadius;
  final bool showBorder;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
  final radius = borderRadius ?? AppRadius.card;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: gradient == null ? (backgroundColor ?? AppColors.white) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: showBorder ? const Border.fromBorderSide(BorderSide(color: AppColors.border)) : null,
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A102D50),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(AppDimensions.cardPadding),
        child: child,
      ),
    );
  }
}