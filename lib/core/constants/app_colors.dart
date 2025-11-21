import 'package:flutter/material.dart';

class AppColors {
  // Light Mode Colors
  // Neutral Slate / Gray Palette
  static const Color background = Color(0xFFF7F9FB); // Very light slate
  static const Color surface = Colors.white;
  static const Color textPrimary = Color(0xFF1A1F2C); // Dark slate
  static const Color textSecondary = Color(0xFF64748B); // Medium slate
  static const Color textTertiary = Color(0xFF94A3B8); // Light slate
  static const Color border = Color(0xFFE2E8F0); // Light gray border

  // Dark Mode Colors - Soft Slate Grey Palette
  static const Color backgroundDark = Color(0xFF1A1D29); // Soft dark slate
  static const Color surfaceDark = Color(0xFF242837); // Slightly lighter slate
  static const Color surfaceVariantDark = Color(0xFF2D3142); // Card backgrounds
  static const Color textPrimaryDark = Color(0xFFE8EAF0); // Soft white
  static const Color textSecondaryDark = Color(0xFFA0A4B8); // Muted slate
  static const Color textTertiaryDark = Color(0xFF6B7280); // Subtle slate
  static const Color borderDark = Color(0xFF363B4D); // Subtle border

  // Accents (same for both themes)
  static const Color primary = Color(0xFF0F766E); // Teal 700
  static const Color primaryLight = Color(0xFFCCFBF1); // Teal 100
  static const Color primaryDark = Color(0xFF134E4A); // Teal 800
  static const Color secondary = Color(0xFF3B82F6); // Blue 500
  
  // Functional
  static const Color error = Color(0xFFEF4444); // Red 500
  static const Color success = Color(0xFF10B981); // Emerald 500
  static const Color warning = Color(0xFFF59E0B); // Amber 500
  
  // Shadows
  static const Color shadow = Color(0x0D000000); // Very subtle black
  static const Color shadowDark = Color(0x1A000000); // Slightly stronger for dark mode
}
