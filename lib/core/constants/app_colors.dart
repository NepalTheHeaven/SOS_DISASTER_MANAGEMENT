import 'package:flutter/material.dart';

/// Central color palette for SafeGuard.
/// Derived from the orange-themed UI mockups.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFFFF5722);
  static const Color primaryDark = Color(0xFFE64A19);
  static const Color primaryLight = Color(0xFFFFAB91);

  // Surfaces
  static const Color background = Color(0xFFFAFAFA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF5F5F5);

  // Admin dark theme surfaces
  static const Color adminBackground = Color(0xFF1A1A1A);
  static const Color adminSurface = Color(0xFF242424);

  // Text
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF6B6B6B);
  static const Color textTertiary = Color(0xFF9E9E9E);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Status
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFF9A825);
  static const Color error = Color(0xFFC62828);
  static const Color info = Color(0xFF1565C0);

  // Case / verification status chips
  static const Color statusInReview = Color(0xFFF9A825);
  static const Color statusVerified = Color(0xFF2E7D32);
  static const Color statusPending = Color(0xFFFB8C00);
  static const Color statusRejected = Color(0xFFC62828);
  static const Color statusActive = Color(0xFFFF5722);

  // Misc
  static const Color border = Color(0xFFE0E0E0);
  static const Color divider = Color(0xFFEEEEEE);
  static const Color shadow = Color(0x1A000000);
}
