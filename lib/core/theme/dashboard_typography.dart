import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

/// Font sizes/weights aligned with Dashboard.jpeg reference.
abstract final class DashboardTypography {
  static TextStyle hisvoBrand(BuildContext context) {
    return AppTextStyles.cardHeading().copyWith(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.35,
      height: 1.1,
    );
  }

  static TextStyle companyName(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 360;
    return AppTextStyles.bodySecondary().copyWith(
      fontSize: narrow ? 12 : 13,
      fontWeight: FontWeight.w500,
      color: AppColors.primaryText,
      height: 1.3,
    );
  }

  static TextStyle greeting(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 360;
    return AppTextStyles.greeting().copyWith(
      fontSize: narrow ? 13 : 14,
      fontWeight: FontWeight.w400,
    );
  }

  static TextStyle userName(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 360;
    return AppTextStyles.userName().copyWith(
      fontSize: narrow ? 20 : 22,
      fontWeight: FontWeight.w700,
      height: 1.2,
    );
  }

  static TextStyle sectionTitle() => AppTextStyles.sectionHeading().copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        height: 1.25,
      );

  static TextStyle sectionAction() => AppTextStyles.label().copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.secondaryText,
      );

  static TextStyle overviewTitle(Color color) => AppTextStyles.bodySecondary(color: color).copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
      );

  static TextStyle overviewSubtitle(Color color) => AppTextStyles.label(color: color).copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
      );

  static TextStyle metricLabel(double size) => AppTextStyles.label(color: AppColors.secondaryText).copyWith(
        fontSize: size,
        fontWeight: FontWeight.w400,
      );

  static TextStyle metricAmount(double size) => AppTextStyles.cardHeading().copyWith(
        fontSize: size,
        fontWeight: FontWeight.w700,
      );

  static TextStyle overviewAmount(Color color, double size) =>
      AppTextStyles.financialAmount(color: color, size: size).copyWith(
        fontWeight: FontWeight.w600,
      );

  static TextStyle trendPercent(Color color, {bool compact = false}) =>
      AppTextStyles.label(color: color).copyWith(
        fontSize: compact ? 10 : 11,
        fontWeight: FontWeight.w500,
      );

  static TextStyle quickActionLabel() => AppTextStyles.label(color: AppColors.darkNavy).copyWith(
        fontWeight: FontWeight.w500,
        fontSize: 11,
        height: 1.25,
      );

  static TextStyle periodChip() => AppTextStyles.label(color: AppColors.darkNavy).copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
      );

  static TextStyle bottomNavLabel({required bool selected}) => AppTextStyles.navLabel(
        color: selected ? AppColors.white : AppColors.secondaryText,
      ).copyWith(
        fontSize: 12,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      );

  static TextStyle chartLegendTitle() => AppTextStyles.label(color: AppColors.secondaryText).copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
      );

  static TextStyle chartLegendAmount() => AppTextStyles.cardHeading().copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w700,
      );
}