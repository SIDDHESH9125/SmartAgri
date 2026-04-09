import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Earthy tones and modern colors
  static const Color primaryGreen = Color(0xFF2E4F36); // Deep rich green
  static const Color accentGreen = Color(
    0xFF81C784,
  ); // Lighter green for accents
  static const Color backgroundLight = Color(
    0xFFFBFBFB,
  ); // Extremely light grey/white
  static const Color surfaceColor = Colors.white;
  static const Color textDark = Color(
    0xFF2A3A2C,
  ); // Dark greenish-grey for main text
  static const Color textLight = Color(
    0xFF8B9B8E,
  ); // Lighter grey-green for secondary text

  static const Color errorRed = Color(0xFFD32F2F);
  static const Color alertOrange = Color(0xFFF57C00);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryGreen,
        primary: primaryGreen,
        secondary: accentGreen,
        surface: surfaceColor,
        error: errorRed,
      ),
      scaffoldBackgroundColor: backgroundLight,
      textTheme: GoogleFonts.outfitTextTheme().copyWith(
        displayLarge: GoogleFonts.outfit(
          color: textDark,
          fontWeight: FontWeight.bold,
        ),
        titleLarge: GoogleFonts.outfit(
          color: textDark,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: GoogleFonts.outfit(color: textDark),
        bodyMedium: GoogleFonts.outfit(color: textDark),
        labelLarge: GoogleFonts.lora(
          color: textDark,
          fontWeight: FontWeight.bold,
        ),
        labelMedium: GoogleFonts.lora(
          color: textDark,
          fontWeight: FontWeight.w600,
        ),
        labelSmall: GoogleFonts.lora(
          color: textLight,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shadowColor: Colors.black.withOpacity(0.05),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          elevation: 0,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return textLight;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) {
            return primaryGreen;
          }
          return Colors.grey.shade300;
        }),
      ),
    );
  }
}
