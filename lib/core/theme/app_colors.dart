import 'package:flutter/material.dart';

/// Single source of truth for HISVO colors (see CURSOR_DESIGNANDTHEME.pdf).
abstract final class AppColors {
  static const primary = Color(0xFF0878E8);
  static const deepNavy = Color(0xFF073B70);
  static const darkNavy = Color(0xFF102D50);
  static const secondaryBlue = Color(0xFF3997F5);
  static const lightBlue = Color(0xFFEAF3FF);
  static const softBlue = Color(0xFFF3F8FF);
  static const white = Color(0xFFFFFFFF);

  static const background = Color(0xFFF7F9FD);
  static const secondaryBackground = Color(0xFFF0F5FC);
  static const cardBackground = Color(0xFFFFFFFF);
  static const inputBackground = Color(0xFFF7F9FC);
  static const border = Color(0xFFE5EAF2);
  static const divider = Color(0xFFE5EAF2);

  static const primaryText = Color(0xFF14243A);
  static const secondaryText = Color(0xFF64748B);
  static const mutedText = Color(0xFF94A3B8);
  static const linkBlue = Color(0xFF0878E8);

  static const success = Color(0xFF16A34A);
  static const successBackground = Color(0xFFE8F8EC);
  static const warning = Color(0xFFF59E0B);
  static const warningBackground = Color(0xFFFFF5DF);
  static const error = Color(0xFFDC3545);
  static const errorBackground = Color(0xFFFDECEC);

  static const chartSales = Color(0xFF0878E8);
  static const chartPurchases = Color(0xFF9BC9F8);

  static const financialGradientStart = Color(0xFF073B70);
  static const financialGradientEnd = Color(0xFF0757A6);
  static const buttonGradientStart = Color(0xFF0878E8);
  static const buttonGradientEnd = Color(0xFF0865C5);
}