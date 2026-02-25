import 'package:flutter/material.dart';

class AppColors {
  // Backgrounds
  static const Color background = Color(0xFF121212); // Deep Automotive Dark
  static const Color surface = Color(0xFF1E1E1E); // Card Background
  static const Color surfaceLight = Color(0xFF2C2C2C); // Brighter Surface

  // Status Colors
  static const Color safe = Color(0xFF00E676); // Bright Green
  static const Color warning = Color(0xFFFFEA00); // Vivid Yellow
  static const Color danger = Color(0xFFFF1744); // Sharp Red
  static const Color inactive = Color(0xFF757575); // Grey

  // Brand Gradients
  static const LinearGradient brandGradient = LinearGradient(
    colors: [Color(0xFF2979FF), Color(0xFF00E5FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0BEC5);
}
