import 'package:flutter/material.dart';

/// Design tokens exported from Stitch (holistopulse_design_system.md).
class HlpColors {
  static const Color primary = Color(0xFF004F7B);
  static const Color primaryContainer = Color(0xFF02689F);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFE7F2FF);
  static const Color onSecondaryContainer = Color(0xFF003352);

  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceLow = Color(0xFFF4F8FC);
  static const Color surfaceContainer = Color(0xFFEBF3FA);
  static const Color onSurface = Color(0xFF191C20);
  static const Color onSurfaceVariant = Color(0xFF40474F);
  static const Color outline = Color(0xFF586878);
  static const Color outlineVariant = Color(0xFFD0DCE8);

  static const Color error = Color(0xFFBA1A1A);
  static const Color errorContainer = Color(0xFFFFDAD6);
}

class HlpTheme {
  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: HlpColors.primary,
        onPrimary: HlpColors.onPrimary,
        primaryContainer: HlpColors.primaryContainer,
        secondary: HlpColors.primaryContainer,
        secondaryContainer: HlpColors.secondaryContainer,
        onSecondaryContainer: HlpColors.onSecondaryContainer,
        surface: HlpColors.surface,
        onSurface: HlpColors.onSurface,
        onSurfaceVariant: HlpColors.onSurfaceVariant,
        outline: HlpColors.outline,
        outlineVariant: HlpColors.outlineVariant,
        error: HlpColors.error,
        errorContainer: HlpColors.errorContainer,
      ),
      scaffoldBackgroundColor: HlpColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: HlpColors.surface,
        foregroundColor: HlpColors.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: HlpColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: HlpColors.outlineVariant, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: HlpColors.surfaceLow,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: HlpColors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: HlpColors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: HlpColors.primary, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: HlpColors.primary,
          foregroundColor: HlpColors.onPrimary,
          minimumSize: const Size.fromHeight(46),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          elevation: 0,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
