import 'package:flutter/material.dart';

/// AI generated theme to match e-ink aesthetic
class AppTheme {
  static const Color _paper = Color(0xFFF5F5F0);      // Warm off-white
  static const Color _paperLight = Color(0xFFFAFAF7); // Lighter paper for cards
  static const Color _ink = Color(0xFF1A1A1A);        // Near black
  static const Color _inkLight = Color(0xFF4A4A4A);   // Gray for secondary text
  static const Color _inkMuted = Color(0xFF8A8A8A);   // Muted gray
  static const Color _border = Color(0xFFD0D0D0);     // Subtle border
  static const Color _success = Color(0xFF2E7D32);    // Dark green for connected
  static const Color _error = Color(0xFFC62828);      // Dark red for errors

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: _paper,
      colorScheme: const ColorScheme.light(
        surface: _paper,
        onSurface: _ink,
        surfaceContainerLowest: _paperLight,
        surfaceContainerLow: _paperLight,
        surfaceContainer: _paperLight,
        primary: _ink,
        onPrimary: _paper,
        primaryContainer: _ink,
        onPrimaryContainer: _paper,
        secondary: _inkLight,
        onSecondary: _paper,
        secondaryContainer: _border,
        onSecondaryContainer: _ink,
        outline: _border,
        outlineVariant: _border,
        error: _error,
        onError: _paper,
      ),
      appBarTheme: const AppBarTheme(
        toolbarHeight: 64.0,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: _paper,
        foregroundColor: _ink,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: _paperLight,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: _border, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: _border,
        thickness: 1,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: _ink,
          foregroundColor: _paper,
          disabledBackgroundColor: _border,
          disabledForegroundColor: _inkMuted,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: _ink,
          side: const BorderSide(color: _ink, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: _ink,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _paperLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: _border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: _border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: _ink, width: 2),
        ),
        labelStyle: const TextStyle(color: _inkLight),
        hintStyle: const TextStyle(color: _inkMuted),
      ),
      iconTheme: const IconThemeData(
        color: _ink,
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: _ink,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: _ink,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontWeight: FontWeight.w700,
          color: _ink,
        ),
        headlineMedium: TextStyle(
          fontWeight: FontWeight.w700,
          color: _ink,
        ),
        headlineSmall: TextStyle(
          fontWeight: FontWeight.w600,
          color: _ink,
        ),
        titleLarge: TextStyle(
          fontWeight: FontWeight.w600,
          color: _ink,
        ),
        titleMedium: TextStyle(
          fontWeight: FontWeight.w600,
          color: _ink,
        ),
        titleSmall: TextStyle(
          fontWeight: FontWeight.w600,
          color: _inkLight,
        ),
        bodyLarge: TextStyle(color: _ink),
        bodyMedium: TextStyle(color: _ink),
        bodySmall: TextStyle(color: _inkLight),
        labelLarge: TextStyle(
          fontWeight: FontWeight.w600,
          color: _ink,
        ),
        labelMedium: TextStyle(color: _inkLight),
        labelSmall: TextStyle(color: _inkMuted),
      ),
    );
  }

  static const Color success = _success;
  static const Color error = _error;
  static const Color muted = _inkMuted;

}
