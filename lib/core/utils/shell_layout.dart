import 'package:flutter/material.dart';

import 'responsive_helper.dart';

/// Padding for shell tabs so content clears the floating nav + system insets.
abstract final class ShellLayout {
  static const double _navBarReserve = 88;

  static double bottomInset(BuildContext context) {
    return MediaQuery.viewPaddingOf(context).bottom + _navBarReserve;
  }

  static EdgeInsets contentPadding(
    BuildContext context, {
    double top = 6,
    double extraBottom = 12,
  }) {
    final horizontal = ResponsiveHelper.horizontalPadding(context);
    return EdgeInsets.fromLTRB(
      horizontal,
      top,
      horizontal,
      bottomInset(context) + extraBottom,
    );
  }

  static EdgeInsets flowScrollPadding(BuildContext context) {
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return EdgeInsets.fromLTRB(
      16,
      0,
      16,
      16 + bottom,
    );
  }
}