import 'package:flutter/material.dart';

/// Color palette for Munch — clean, eco-friendly vibe.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF10B981);   // Emerald
  static const Color primaryDark = Color(0xFF059669);
  static const Color background = Color(0xFF0F1419);
  static const Color cardSurface = Color(0xFF1A1F26);
  static const Color cardElevated = Color(0xFF242B33);
  static const Color success = Color(0xFF34D399);
  static const Color warning = Color(0xFFFBBF24);
  static const Color danger = Color(0xFFF87171);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color border = Color(0xFF334155);

  // Error container (allergens, warnings)
  static const Color errorContainer = Color(0xFFFFE4E1);
  static const Color onErrorContainer = Color(0xFF7C2D2D);
  static const Color errorContainerDark = Color(0xFF5C1016);
  static const Color onErrorContainerDark = Color(0xFFFFDAD6);

  // Light theme
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightCardSurface = Color(0xFFFFFFFF);
  static const Color lightCardElevated = Color(0xFFF1F5F9);
  static const Color lightOnSurface = Color(0xFF0F172A);
  static const Color lightTextMuted = Color(0xFF64748B);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightOutlineVariant = Color(0xFFCBD5E1);
  static const Color lightSurfaceContainerLow = Color(0xFFF1F5F9);

  // Dark theme
  static const Color darkOutlineVariant = Color(0xFF475569);
}
