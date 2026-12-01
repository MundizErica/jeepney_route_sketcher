import 'package:flutter/material.dart';

/// Brand colors from the prototype.
class AppColors {
  static const blue = Color(0xFF1D4ED8);
  static const yellow = Color(0xFFFFC21A);
  static const red = Color(0xFFC81E3A);
  static const ink = Color(0xFF14213D);
  static const background = Color(0xFFF6F4EE);
  static const muted = Color(0xFF4A5568);

  /// Ink at about 60% opacity, used for already-saved lines on the map.
  static const savedLine = Color(0x9914213D);
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.blue).copyWith(
    primary: AppColors.blue,
    onPrimary: Colors.white,
    secondary: AppColors.yellow,
    onSecondary: AppColors.ink,
    error: AppColors.red,
    onSurface: AppColors.ink,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.ink,
      elevation: 0,
      centerTitle: false,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
  );
}
