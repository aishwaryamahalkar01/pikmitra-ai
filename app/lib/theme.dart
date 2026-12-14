import 'package:flutter/material.dart';

class AppColors {
  static const olive900 = Color(0xFF3B4A1A);
  static const olive700 = Color(0xFF556B2F);
  static const olive500 = Color(0xFF6B8E23);
  static const olive200 = Color(0xFFCBD5A8);
  static const olive100 = Color(0xFFE9EFD6);
  static const olive50 = Color(0xFFF5F8EC);
  static const text = Color(0xFF1F2A12);
  static const muted = Color(0xFF6B7560);
  static const warn = Color(0xFFD9822B);
  static const danger = Color(0xFFC0392B);
}

ThemeData buildTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.olive700,
        brightness: Brightness.light,
      ).copyWith(
        primary: AppColors.olive700,
        onPrimary: Colors.white,
        surface: Colors.white,
      );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.olive700,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.olive700,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.olive700,
        minimumSize: const Size.fromHeight(52),
        side: const BorderSide(color: AppColors.olive200),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.olive50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.olive700, width: 1.5),
      ),
    ),
  );
}
