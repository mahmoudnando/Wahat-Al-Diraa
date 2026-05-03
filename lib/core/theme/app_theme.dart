import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // --- Enhanced Premium Color Palette ---
  static const Color primaryColor = Color(0xFFC5A059); // Royal Gold
  static const Color secondaryColor = Color(0xFF0F172A); // Midnight Navy
  static const Color accentColor = Color(0xFF1E293B); // Slate Blue
  
  static const Color successColor = Color(0xFF059669); // Forest Emerald
  static const Color errorColor = Color(0xFFDC2626); // Crimson Red
  static const Color warningColor = Color(0xFFD97706); // Deep Amber
  
  static const Color surfaceLight = Color(0xFFF1F5F9); // Soft Slate
  static const Color surfaceDark = Color(0xFF020617); // Obsidian Black
  
  static const Color cardLight = Colors.white;
  static const Color cardDark = Color(0xFF0F172A);

  static ThemeData lightTheme(BuildContext context) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: surfaceLight,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: secondaryColor,
        surface: cardLight,
        error: errorColor,
        onSurface: secondaryColor,
      ),
      textTheme: GoogleFonts.cairoTextTheme(Theme.of(context).textTheme).copyWith(
        displayLarge: GoogleFonts.cairo(fontWeight: FontWeight.w900, color: secondaryColor, letterSpacing: -0.5),
        displayMedium: GoogleFonts.cairo(fontWeight: FontWeight.w800, color: secondaryColor, letterSpacing: -0.5),
        titleLarge: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: secondaryColor, fontSize: 24),
        titleMedium: GoogleFonts.cairo(fontWeight: FontWeight.w700, color: secondaryColor, fontSize: 20),
        bodyLarge: GoogleFonts.cairo(color: secondaryColor.withValues(alpha: 0.9), fontSize: 16, height: 1.6),
        bodyMedium: GoogleFonts.cairo(color: secondaryColor.withValues(alpha: 0.7), fontSize: 14, height: 1.5),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(32),
          side: BorderSide(color: Colors.white, width: 1),
        ),
        color: cardLight,
        clipBehavior: Clip.antiAlias,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.cairo(
          color: secondaryColor,
          fontSize: 22,
          fontWeight: FontWeight.w900,
        ),
        iconTheme: const IconThemeData(color: secondaryColor, size: 24),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 8,
          shadowColor: primaryColor.withValues(alpha: 0.4),
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          textStyle: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 0.5),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(color: Colors.grey.shade100, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: errorColor, width: 1),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
        hintStyle: GoogleFonts.cairo(color: Colors.grey.shade400, fontWeight: FontWeight.w500),
        labelStyle: GoogleFonts.cairo(color: secondaryColor.withValues(alpha: 0.6), fontWeight: FontWeight.bold),
      ),
      dividerTheme: DividerThemeData(
        color: Colors.grey.shade200,
        thickness: 1,
        space: 40,
      ),
    );
  }

  static ThemeData darkTheme(BuildContext context) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: surfaceDark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: primaryColor,
        surface: cardDark,
        brightness: Brightness.dark,
        onSurface: Colors.white,
        error: errorColor,
      ),
      textTheme: GoogleFonts.cairoTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: GoogleFonts.cairo(fontWeight: FontWeight.w900, color: Colors.white),
        displayMedium: GoogleFonts.cairo(fontWeight: FontWeight.w800, color: Colors.white),
        titleLarge: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 24),
        titleMedium: GoogleFonts.cairo(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 20),
        bodyLarge: GoogleFonts.cairo(color: Colors.white.withValues(alpha: 0.9), fontSize: 16),
        bodyMedium: GoogleFonts.cairo(color: Colors.white.withValues(alpha: 0.7), fontSize: 14),
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(32)),
          side: BorderSide(color: Colors.white10, width: 1),
        ),
        color: cardDark,
        clipBehavior: Clip.antiAlias,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.cairo(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.w900,
        ),
        iconTheme: const IconThemeData(color: Colors.white, size: 24),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 12,
          shadowColor: Colors.black,
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          textStyle: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
        hintStyle: GoogleFonts.cairo(color: Colors.white.withValues(alpha: 0.3)),
      ),
    );
  }
}
