// ============================================================
//  app_colors.dart  –  CricFlow color palette
// ============================================================

import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color background      = Color(0xFF0F1621);
  static const Color cardBackground  = Color(0xFF1B2430);
  static const Color inputBackground = Color(0xFF243040);

  static const Color textPrimary   = Colors.white;
  static const Color textSecondary = Colors.white70;
  static const Color textHint      = Colors.white38;

  static const Color accent     = Color(0xFF1AFF8C);   // vivid green
  static const Color accentBlue = Color(0xFF4FC3F7);

  static const Color live     = Color(0xFF1AFF8C);
  static const Color finished = Color(0xFF4CAF50);
  static const Color upcoming = Color(0xFF4FC3F7);

  static const Color divider = Colors.white24;
  static const Color border  = Colors.white10;

  static const LinearGradient placeholderGradient = LinearGradient(
    colors: [Color(0xFF1E2D45), Color(0xFF0F1621)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}