import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dr_tire/theme/colors.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: Colors.grey[100],
      primaryColor: DrTireColors.safeGreen,
      
      // Color Scheme
      colorScheme: ColorScheme.light(
        primary: DrTireColors.safeGreen,
        secondary: DrTireColors.accentBlue,
        surface: Colors.white,
        error: DrTireColors.dangerRed,
        background: Colors.grey[100]!,
      ),

      // Typography
      textTheme: TextTheme(
        displayLarge: GoogleFonts.outfit(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
        displayMedium: GoogleFonts.outfit(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
        bodyLarge: GoogleFonts.outfit(
          fontSize: 18,
          color: Colors.black87,
        ),
        bodyMedium: GoogleFonts.outfit(
          fontSize: 16,
          color: Colors.black54,
        ),
        labelLarge: GoogleFonts.outfit(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),

      // Card Theme
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.symmetric(vertical: 8),
      ),

      // App Bar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 1,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black87),
        titleTextStyle: GoogleFonts.outfit(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
      
      // Icon Theme
      iconTheme: const IconThemeData(
        color: Colors.black87,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: DrTireColors.background,
      primaryColor: DrTireColors.safeGreen,
      
      // Color Scheme
      colorScheme: const ColorScheme.dark(
        primary: DrTireColors.safeGreen,
        secondary: DrTireColors.accentBlue,
        surface: DrTireColors.surface,
        error: DrTireColors.dangerRed,
        background: DrTireColors.background,
      ),

      // Typography
      textTheme: TextTheme(
        displayLarge: GoogleFonts.outfit(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: DrTireColors.textPrimary,
        ),
        displayMedium: GoogleFonts.outfit(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: DrTireColors.textPrimary,
        ),
        bodyLarge: GoogleFonts.outfit(
          fontSize: 18,
          color: DrTireColors.textPrimary,
        ),
        bodyMedium: GoogleFonts.outfit(
          fontSize: 16,
          color: DrTireColors.textSecondary,
        ),
        labelLarge: GoogleFonts.outfit(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: DrTireColors.textPrimary,
        ),
      ),

      // Card Theme
      cardTheme: CardThemeData(
        color: DrTireColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.symmetric(vertical: 8),
      ),

      // App Bar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: DrTireColors.background,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.outfit(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: DrTireColors.textPrimary,
        ),
      ),
      
      // Icon Theme
      iconTheme: const IconThemeData(
        color: DrTireColors.textPrimary,
      ),
    );
  }
}
