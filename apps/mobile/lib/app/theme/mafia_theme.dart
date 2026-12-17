import 'package:flutter/material.dart';

abstract final class MafiaTheme {
  static const Color background = Color(0xFF09070D);
  static const Color surface = Color(0xFF17121F);
  static const Color purple = Color(0xFF6D35A8);
  static const Color purpleBright = Color(0xFF9B5DE5);
  static const Color gold = Color(0xFFD8B46A);
  static const Color text = Color(0xFFF4EFF8);

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: purpleBright,
      brightness: Brightness.dark,
      surface: surface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      fontFamily: 'sans-serif',
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: text,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
        bodyLarge: TextStyle(color: text),
        bodyMedium: TextStyle(color: text),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: text,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFF352744)),
        ),
      ),
    );
  }
}
