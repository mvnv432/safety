import 'package:flutter/material.dart';

class AppTheme {
  static const background = Color(0xFF101720);
  static const surface = Color(0xFF1B2531);
  static const primary = Color(0xFF5DD6C0);

  static const normal = Color(0xFF42C99A);
  static const warning = Color(0xFFEAB65C);
  static const emergency = Color(0xFFF47777);
  static const unknown = Color(0xFF94A3B8);

  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: background,
    colorScheme: const ColorScheme.dark(
      primary: primary,
      surface: surface,
      error: emergency,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      elevation: 0,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
