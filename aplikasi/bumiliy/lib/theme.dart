import 'package:flutter/material.dart';

/// Warna NewbornCare. Ubah di sini, semua layar ikut berubah.
abstract final class AppColors {
  static const pink = Color(0xFFC2386E);
  static const pinkText = Color(0xFFB52F63);
  static const pinkLight = Color(0xFFFBD9E6);
  static const pinkSoft = Color(0xFFFDEBF2);
  static const pinkPale = Color(0xFFFDF5F8);
  static const shutter = Color(0xFFE0528A);
  static const ink = Color(0xFF3B1628);
  static const muted = Color(0xFF7A5A68);
  static const line = Color(0xFFF0DDE5);
  static const border = Color(0xFFC9A3B3);
  static const warnBg = Color(0xFFFFF3DF);
  static const warnIcon = Color(0xFF8A5200);
  static const warnText = Color(0xFF5C380B);
  static const camera = Color(0xFF24121A);
  static const cameraDot = Color(0xFF5B4AA0);
  static const error = Color(0xFFB3261E);
}

abstract final class AppText {
  static const h1 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    height: 1.2,
  );
  static const tabTitle = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    height: 1.2,
  );
  static const h2 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w800,
    height: 1.3,
  );
  static const strong = TextStyle(fontWeight: FontWeight.w800);
  static const sub = TextStyle(
    fontWeight: FontWeight.w600,
    color: AppColors.muted,
  );
  static const small = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.muted,
  );
}

ThemeData buildTheme() {
  // Nunito sudah cukup renggang; hapus jarak huruf bawaan Material.
  const tight = TextStyle(letterSpacing: 0);
  OutlineInputBorder border(Color color, [double width = 1.5]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
  const buttonText = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 17,
    fontWeight: FontWeight.w800,
  );
  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(18),
  );

  final base = ThemeData(
    fontFamily: 'Nunito',
    visualDensity: VisualDensity.standard,
    textTheme: const TextTheme(
      titleLarge: tight,
      titleMedium: tight,
      titleSmall: tight,
      bodyLarge: tight,
      bodyMedium: tight,
      bodySmall: tight,
      labelLarge: tight,
      labelMedium: tight,
      labelSmall: tight,
    ),
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.pink,
      primary: AppColors.pink,
      onPrimary: Colors.white,
      surface: Colors.white,
      onSurface: AppColors.ink,
      surfaceContainerHigh: Colors.white,
      surfaceContainerHighest: AppColors.pinkSoft,
      error: AppColors.error,
    ),
    inputDecorationTheme: InputDecorationTheme(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      hintStyle: AppText.sub.copyWith(fontSize: 16),
      errorMaxLines: 2,
      border: border(AppColors.border),
      enabledBorder: border(AppColors.border),
      focusedBorder: border(AppColors.pink, 2),
      errorBorder: border(AppColors.error),
      focusedErrorBorder: border(AppColors.error, 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        foregroundColor: AppColors.pinkText,
        side: const BorderSide(color: AppColors.pink, width: 2),
        shape: buttonShape,
        textStyle: buttonText.copyWith(fontSize: 16),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        foregroundColor: AppColors.pinkText,
        textStyle: buttonText.copyWith(fontSize: 16),
      ),
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
  );
}
