import 'package:flutter/material.dart';

class DrTireColors {
  // Antigravity Brand Colors
  static const Color neonGreen = Color(0xFF00FF9D);    // Cyberpunk Green
  static const Color neonPurple = Color(0xFFBD00FF);   // Deep Neon Purple
  static const Color neonRed = Color(0xFFFF003C);      // Warning Red
  static const Color neonYellow = Color(0xFFFFD600);   // Alert Yellow

  // Semantic Aliases
  static const Color safeGreen = neonGreen;
  static const Color warningYellow = neonYellow;
  static const Color dangerRed = neonRed;
  static const Color accentBlue = Color(0xFF00D1FF);   // Cyan Accent

  // Backgrounds & Surfaces (Glassmorphism)
  static const Color background = Color(0xFF020202);   // Deep Void
  static const Color surface = Color(0x99141414);      // Semi-transparent Dark
  static const Color surfaceLight = Color(0x99222222); // Semi-transparent Light
  static const Color glassBorder = Color(0xFF333333);  // Border for cards

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF888888); 
  static const Color textMuted = Color(0xFF555555); // Restored for compatibility 
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [neonGreen, Color(0xFF00CC7A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient purpleGradient = LinearGradient(
    colors: [neonPurple, Color(0xFF9D00D6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
