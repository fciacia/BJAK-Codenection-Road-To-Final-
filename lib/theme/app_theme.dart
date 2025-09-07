import 'package:flutter/material.dart';
import 'app_colors.dart';

ThemeData buildAppTheme() {
  final baseColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary, // Dark Navy Blue
    onPrimary: Colors.white,
    secondary: AppColors.secondary, // Bright Purple
    onSecondary: Colors.white,
    tertiary: AppColors.accent, // Warm Yellow
    onTertiary: AppColors.primary, // Dark text on yellow
    error: AppColors.error,
    onError: Colors.white,
    surface: AppColors.backgroundWhite,
    onSurface: AppColors.primary,
    outline: AppColors.neutral.withValues(alpha: 0.3),
    surfaceContainerHighest: AppColors.yellowLight,
    onSurfaceVariant: AppColors.primary,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: baseColorScheme,
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.neutral.withValues(alpha: 0.3), width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.neutral.withValues(alpha: 0.3), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.secondary.withValues(alpha: 0.6), width: 2),
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(160, 48),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 2,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(160, 48),
        side: BorderSide(color: AppColors.secondary, width: 2),
        foregroundColor: AppColors.secondary,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      margin: EdgeInsets.zero,
      color: AppColors.backgroundWhite,
      surfaceTintColor: AppColors.backgroundWhite,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.backgroundWhite,
      foregroundColor: AppColors.primary,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: AppColors.primary,
        fontSize: 24,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}


