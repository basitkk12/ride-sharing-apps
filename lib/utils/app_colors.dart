import 'package:flutter/material.dart';

/// Centralized color palette matching the RideShare design (blue primary,
/// yellow/orange accents for driver module).
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF2F6FED); // Main blue
  static const Color primaryDark = Color(0xFF1E4FBF);
  static const Color accentOrange = Color(0xFFFF9800); // Driver module accent
  static const Color accentYellow = Color(0xFFFFC107);

  static const Color background = Color(0xFFFFFFFF);
  static const Color scaffoldGrey = Color(0xFFF7F8FA);

  static const Color textDark = Color(0xFF1A1D26);
  static const Color textGrey = Color(0xFF8A8D98);
  static const Color border = Color(0xFFE5E7EB);

  static const Color success = Color(0xFF2ECC71);
  static const Color danger = Color(0xFFE74C3C);
  static const Color white = Color(0xFFFFFFFF);
}
