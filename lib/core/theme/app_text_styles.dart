import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

abstract final class AppTextStyles {
  static TextStyle get _base => GoogleFonts.inter();

  static TextStyle dashboardHeading({Color? color}) => _base.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.darkNavy,
        height: 1.2,
      );

  static TextStyle screenHeading({Color? color}) => _base.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.darkNavy,
        height: 1.25,
      );

  static TextStyle sectionHeading({Color? color}) => _base.copyWith(
        fontSize: 19,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.darkNavy,
        height: 1.3,
      );

  static TextStyle cardHeading({Color? color}) => _base.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.darkNavy,
        height: 1.35,
      );

  static TextStyle financialAmount({Color? color, double size = 28}) =>
      _base.copyWith(
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.primaryText,
        height: 1.15,
        letterSpacing: -0.5,
      );

  static TextStyle body({Color? color}) => _base.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.primaryText,
        height: 1.45,
      );

  static TextStyle bodySecondary({Color? color}) => _base.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.secondaryText,
        height: 1.4,
      );

  static TextStyle label({Color? color}) => _base.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: color ?? AppColors.secondaryText,
        height: 1.35,
      );

  static TextStyle button({Color? color}) => _base.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.white,
        height: 1.2,
      );

  static TextStyle navLabel({Color? color}) => _base.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: color ?? AppColors.secondaryText,
        height: 1.2,
      );

  static TextStyle greeting({Color? color}) => _base.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.mutedText,
        height: 1.35,
      );

  static TextStyle userName({Color? color}) => _base.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.darkNavy,
        height: 1.25,
      );
}