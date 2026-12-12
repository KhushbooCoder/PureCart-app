import 'package:flutter/widgets.dart';

/// Shared responsive breakpoints and sizing helpers for PureCart screens.
class Responsive {
  Responsive._();

  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double maxContentWidth = 1100;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < mobileBreakpoint;

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= mobileBreakpoint && width < tabletBreakpoint;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= tabletBreakpoint;

  static double horizontalPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= tabletBreakpoint) return 28;
    if (width >= mobileBreakpoint) return 22;
    return 16;
  }

  static int productColumns(double availableWidth) {
    if (availableWidth >= 900) return 4;
    if (availableWidth >= 600) return 3;
    return 2;
  }
}
