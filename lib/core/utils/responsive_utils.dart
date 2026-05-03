import 'package:flutter/material.dart';
import 'dart:math' as math;

class ResponsiveUtils {
  static double getScreenWidth(BuildContext context) => MediaQuery.of(context).size.width;
  
  static bool isMobile(BuildContext context) => getScreenWidth(context) < 700;
  static bool isTablet(BuildContext context) => getScreenWidth(context) >= 700 && getScreenWidth(context) < 1100;
  static bool isDesktop(BuildContext context) => getScreenWidth(context) >= 1100;

  /// Returns a font size scaled based on screen width.
  /// [baseSize] is the size for a standard mobile screen (approx 375-400px).
  static double responsiveFontSize(BuildContext context, double baseSize) {
    double width = getScreenWidth(context);
    // Scale factor based on width, capped to avoid overly massive text on huge monitors
    double scaleFactor = width / 400;
    
    // Clamp the scale factor for a more natural feel
    if (isDesktop(context)) {
      scaleFactor = math.min(scaleFactor, 1.5);
    } else if (isTablet(context)) {
      scaleFactor = math.min(scaleFactor, 1.25);
    } else {
      scaleFactor = math.max(scaleFactor, 0.85);
    }

    return baseSize * scaleFactor;
  }

  static double responsivePadding(BuildContext context, double basePadding) {
    if (isDesktop(context)) return basePadding * 2;
    if (isTablet(context)) return basePadding * 1.5;
    return basePadding;
  }
}
