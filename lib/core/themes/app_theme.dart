import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Цвета кастомных тем
abstract class AppThemeColors {
  AppThemeColors._();

  // Светлая тема: светло-серый фон, тёмно-синий акцент
  static const Color lightSurface = Color(0xFFE8E8E8);
  static const Color lightBackground = Color(0xFFF5F5F5);
  static const Color lightPrimary = Color(0xFF0D47A1);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightOnSurface = Color(0xFF1A1A1A);

  // Тёмная тема: тёмно-серый фон, мятный акцент
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkPrimary = Color(0xFF4DB6AC);
  static const Color darkOnPrimary = Color(0xFF00332F);
  static const Color darkOnSurface = Color(0xFFE8E8E8);
}

/// Кастомные темы приложения с шрифтом Montserrat.
abstract class AppTheme {
  AppTheme._();

  static TextTheme _montserratTextTheme(TextTheme base) {
    return GoogleFonts.montserratTextTheme(base);
  }

  /// Светлая тема: светло-серый фон, тёмно-синий акцент.
  static ThemeData get light {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.light(
        primary: AppThemeColors.lightPrimary,
        onPrimary: AppThemeColors.lightOnPrimary,
        surface: AppThemeColors.lightSurface,
        onSurface: AppThemeColors.lightOnSurface,
        error: const Color(0xFFC62828),
        onError: Colors.white,
      ),
      scaffoldBackgroundColor: AppThemeColors.lightBackground,
      textTheme: _montserratTextTheme(base.textTheme),
      primaryTextTheme: _montserratTextTheme(base.primaryTextTheme),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppThemeColors.lightSurface,
        foregroundColor: AppThemeColors.lightOnSurface,
        titleTextStyle: GoogleFonts.montserrat(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppThemeColors.lightOnSurface,
        ),
      ),
      cardTheme: CardTheme(
        elevation: 2,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  /// Тёмная тема: тёмно-серый фон, мятный акцент.
  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.dark(
        primary: AppThemeColors.darkPrimary,
        onPrimary: AppThemeColors.darkOnPrimary,
        surface: AppThemeColors.darkSurface,
        onSurface: AppThemeColors.darkOnSurface,
        error: const Color(0xFFCF6679),
        onError: Colors.black87,
      ),
      scaffoldBackgroundColor: AppThemeColors.darkBackground,
      textTheme: _montserratTextTheme(base.textTheme),
      primaryTextTheme: _montserratTextTheme(base.primaryTextTheme),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppThemeColors.darkSurface,
        foregroundColor: AppThemeColors.darkOnSurface,
        titleTextStyle: GoogleFonts.montserrat(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppThemeColors.darkOnSurface,
        ),
      ),
      cardTheme: CardTheme(
        elevation: 2,
        color: AppThemeColors.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
