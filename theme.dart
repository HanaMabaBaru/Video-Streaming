import 'package:flutter/material.dart';

class Palette {
  // Palette dari gambar yang kamu kirim
  static const vermilion = Color(0xFFDA3931);
  static const spanishOrange = Color(0xFFE56E2E);
  static const hunyadiYellow = Color(0xFFEAA72F);
  static const darkCyan = Color(0xFF259AA1);
  static const cerulean = Color(0xFF146982);

  // Turunan gelap untuk latar belakang dan permukaan
  static const bgBase = Color(0xFF0B1419);
  static const surface = Color(0xFF13232B);
  static const surfaceHigh = Color(0xFF1C323C);

  static const coverColors = [
    spanishOrange,
    hunyadiYellow,
    vermilion,
    darkCyan,
    cerulean,
  ];
}

ThemeData buildTheme() {
  final scheme = ColorScheme.dark(
    primary: Palette.darkCyan,
    onPrimary: Colors.white,
    secondary: Palette.hunyadiYellow,
    tertiary: Palette.spanishOrange,
    error: Palette.vermilion,
    surface: Palette.surface,
    onSurface: Colors.white,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Palette.bgBase,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      foregroundColor: Colors.white,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Palette.darkCyan,
      foregroundColor: Colors.white,
    ),
    dividerColor: Colors.white10,
  );
}
