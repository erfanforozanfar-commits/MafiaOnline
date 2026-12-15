import 'package:flutter/material.dart';

class AppTheme {
  static const background = Color(0xFF101116);
  static const surface = Color(0xFF1B1D25);
  static const surfaceAlt = Color(0xFF242733);
  static const accent = Color(0xFFC9A45C);
  static const text = Color(0xFFF4F1EA);
  static const muted = Color(0xFF9A9DA8);

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: const ColorScheme.dark(
          primary: accent,
          secondary: Color(0xFF8C6B3D),
          surface: surface,
          onSurface: text,
        ),
        fontFamily: 'Vazirmatn',
        cardTheme: CardThemeData(
          color: surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFF30333E)),
          ),
        ),
      );
}
