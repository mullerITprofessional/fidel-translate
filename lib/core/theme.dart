import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Brand Colors
  static const Color darkBg = Color(0xFF0A0B10);
  static const Color darkCard = Color(0xFF161722);
  static const Color lightBg = Color(0xFFF9FAFB);
  static const Color lightCard = Color(0xFFFFFFFF);

  // Gradient Colors
  static const Color primaryGradStart = Color(0xFF6366F1); // Modern Indigo
  static const Color primaryGradEnd = Color(0xFF8B5CF6);   // Amethyst Purple
  static const Color goldAccent = Color(0xFFF59E0B);       // Ethiopian Gold
  static const Color greenAccent = Color(0xFF10B981);      // Teal Green

  // Dark Theme Definition
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBg,
      primaryColor: primaryGradStart,
      cardColor: darkCard,
      colorScheme: const ColorScheme.dark(
        primary: primaryGradStart,
        secondary: primaryGradEnd,
        surface: darkCard,
        error: Color(0xFFEF4444),
      ),
      textTheme: TextTheme(
        headlineLarge: GoogleFonts.outfit(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        headlineMedium: GoogleFonts.outfit(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        titleLarge: GoogleFonts.outfit(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        bodyLarge: GoogleFonts.outfit(
          fontSize: 16,
          color: Colors.white70,
        ),
        bodyMedium: GoogleFonts.outfit(
          fontSize: 14,
          color: Colors.white60,
        ),
      ),
      cardTheme: CardTheme(
        color: darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF2E2F3E), width: 1.5),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
      ),
    );
  }

  // Light Theme Definition
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBg,
      primaryColor: primaryGradStart,
      cardColor: lightCard,
      colorScheme: const ColorScheme.light(
        primary: primaryGradStart,
        secondary: primaryGradEnd,
        surface: lightCard,
        error: Color(0xFFEF4444),
      ),
      textTheme: TextTheme(
        headlineLarge: GoogleFonts.outfit(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Color(0xFF111827),
        ),
        headlineMedium: GoogleFonts.outfit(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: Color(0xFF111827),
        ),
        titleLarge: GoogleFonts.outfit(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Color(0xFF111827),
        ),
        bodyLarge: GoogleFonts.outfit(
          fontSize: 16,
          color: Color(0xFF4B5563),
        ),
        bodyMedium: GoogleFonts.outfit(
          fontSize: 14,
          color: Color(0xFF6B7280),
        ),
      ),
      cardTheme: CardTheme(
        color: lightCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE5E7EB), width: 1.5),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Color(0xFF111827)),
      ),
    );
  }

  // Primary Gradient Decorator
  static BoxDecoration get primaryGradient {
    return const BoxDecoration(
      gradient: LinearGradient(
        colors: [primaryGradStart, primaryGradEnd],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
  }
}
