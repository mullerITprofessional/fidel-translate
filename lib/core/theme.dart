import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Brand & Accent Colors (Top-tier Startup Redesign)
  static const Color darkBg = Color(0xFF030307);       // AMOLED-friendly ultra true-black
  static const Color darkCard = Color(0xFF0D0E18);     // Layered deep obsidian glass
  static const Color lightBg = Color(0xFFF6F8FC);      // Soft, clean background
  static const Color lightCard = Color(0xFFFFFFFF);    // Sleek white card

  // Palette Gradients
  static const Color primaryGradStart = Color(0xFF6366F1); // Electric Indigo
  static const Color primaryGradEnd = Color(0xFF8B5CF6);   // Royal Purple
  static const Color lavenderAccent = Color(0xFFC084FC);   // Soft Lavender
  static const Color deepBlue = Color(0xFF2563EB);         // Deep Blue
  static const Color goldAccent = Color(0xFFF59E0B);       // Ethiopian Gold (Highlights)
  static const Color greenAccent = Color(0xFF10B981);      // Success Emerald Green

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
          fontSize: 30,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
        headlineMedium: GoogleFonts.outfit(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          letterSpacing: 0.2,
        ),
        titleLarge: GoogleFonts.outfit(
          fontSize: 19,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 16,
          color: Colors.white.withOpacity(0.9),
          height: 1.5,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          color: Colors.white.withOpacity(0.65),
          height: 1.4,
        ),
        labelSmall: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: lavenderAccent,
          letterSpacing: 0.8,
        ),
      ),
      cardTheme: CardTheme(
        color: darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withOpacity(0.08), width: 1.5),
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
          fontSize: 30,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF0F172A),
          letterSpacing: 0.5,
        ),
        headlineMedium: GoogleFonts.outfit(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF0F172A),
          letterSpacing: 0.2,
        ),
        titleLarge: GoogleFonts.outfit(
          fontSize: 19,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF0F172A),
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 16,
          color: const Color(0xFF334155),
          height: 1.5,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          color: const Color(0xFF64748B),
          height: 1.4,
        ),
        labelSmall: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: primaryGradEnd,
          letterSpacing: 0.8,
        ),
      ),
      cardTheme: CardTheme(
        color: lightCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: const Color(0xFF0F172A).withOpacity(0.06), width: 1.5),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Color(0xFF0F172A)),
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

  // Subdued Ambient Glassmorphism Decorator
  static BoxDecoration glassDecoration(bool isDarkMode) {
    return BoxDecoration(
      color: isDarkMode ? Colors.white.withOpacity(0.03) : Colors.black.withOpacity(0.02),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: isDarkMode ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05),
        width: 1.2,
      ),
    );
  }
}
