import 'package:flutter/material.dart';

/// Simple responsive helper — scales sizes/fonts based on screen width
/// so the same screen looks right on small phones, large phones, and tablets.
///
/// Usage:
///   Responsive.init(context);
///   Responsive.w(20)   -> width based on % of screen width
///   Responsive.h(10)    -> height based on % of screen height
///   Responsive.sp(16)   -> scaled font size
class Responsive {
  Responsive._();

  static late MediaQueryData _mediaQueryData;
  static late double screenWidth;
  static late double screenHeight;
  static late double blockWidth; // 1% of width
  static late double blockHeight; // 1% of height

  // Design was based on a 375 x 812 (iPhone X) reference frame
  static const double _designWidth = 375;
  static const double _designHeight = 812;

  static void init(BuildContext context) {
    _mediaQueryData = MediaQuery.of(context);
    screenWidth = _mediaQueryData.size.width;
    screenHeight = _mediaQueryData.size.height;
    blockWidth = screenWidth / 100;
    blockHeight = screenHeight / 100;
  }

  /// Scale a width dimension proportionally to the design frame.
  static double w(double designPixels) {
    return (designPixels / _designWidth) * screenWidth;
  }

  /// Scale a height dimension proportionally to the design frame.
  static double h(double designPixels) {
    return (designPixels / _designHeight) * screenHeight;
  }

  /// Scaled font size with a safety clamp so text never becomes
  /// unreadably small or comically large on tablets.
  static double sp(double designPixels) {
    final scaled = (designPixels / _designWidth) * screenWidth;
    return scaled.clamp(designPixels * 0.8, designPixels * 1.3);
  }

  static bool get isTablet => screenWidth >= 600;
  static bool get isSmallPhone => screenWidth < 360;

  /// Horizontal page padding that grows nicely on tablets instead of
  /// leaving text edge-to-edge on wide screens.
  static double get pagePadding => isTablet ? w(60) : w(24);
}
