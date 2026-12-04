import 'package:flutter/material.dart';

enum HisvoBreakpoint {
  smallMobile,
  mobile,
  tablet,
  desktop,
  largeDesktop,
}

abstract final class ResponsiveHelper {
  static HisvoBreakpoint breakpointOf(double width) {
    if (width < 360) return HisvoBreakpoint.smallMobile;
    if (width < 600) return HisvoBreakpoint.mobile;
    if (width < 1024) return HisvoBreakpoint.tablet;
    if (width < 1440) return HisvoBreakpoint.desktop;
    return HisvoBreakpoint.largeDesktop;
  }

  static HisvoBreakpoint fromContext(BuildContext context) {
    return breakpointOf(MediaQuery.sizeOf(context).width);
  }

  static bool isMobile(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w < 1024;
  }

  static double horizontalPadding(BuildContext context) {
    return isMobile(context)
        ? 16
        : 24;
  }
}