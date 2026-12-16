import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_design_tokens.dart';

class AppTheme {
  static const background = MafiaPalette.background;
  static const surface = MafiaPalette.surface;
  static const surfaceAlt = MafiaPalette.surfaceAlt;
  static const accent = MafiaPalette.gold;
  static const text = MafiaPalette.text;
  static const muted = MafiaPalette.muted;

  static ThemeData get dark => _buildTheme(
        brightness: Brightness.dark,
        background: MafiaPalette.background,
        surface: MafiaPalette.surface,
        surfaceAlt: MafiaPalette.surfaceAlt,
        foreground: MafiaPalette.text,
        muted: MafiaPalette.muted,
        accent: MafiaPalette.gold,
        border: MafiaPalette.border,
      );

  static ThemeData get light => _buildTheme(
        brightness: Brightness.light,
        background: const Color(0xFFF6F4EF),
        surface: Colors.white,
        surfaceAlt: const Color(0xFFECE9E1),
        foreground: const Color(0xFF20212A),
        muted: const Color(0xFF747783),
        accent: const Color(0xFF98702F),
        border: const Color(0xFFE1DDD3),
      );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color surfaceAlt,
    required Color foreground,
    required Color muted,
    required Color accent,
    required Color border,
  }) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accent,
        brightness: brightness,
        primary: accent,
        secondary: MafiaPalette.info,
        surface: surface,
        onSurface: foreground,
      ),
      textTheme: GoogleFonts.vazirmatnTextTheme(
        (brightness == Brightness.dark
                ? ThemeData.dark()
                : ThemeData.light())
            .textTheme,
      ).apply(bodyColor: foreground, displayColor: foreground),
      primaryTextTheme: GoogleFonts.vazirmatnTextTheme(
        (brightness == Brightness.dark
                ? ThemeData.dark()
                : ThemeData.light())
            .primaryTextTheme,
      ),
    );

    return base.copyWith(
      colorScheme: base.colorScheme.copyWith(
        outline: border,
        outlineVariant: border,
      ),
      visualDensity: VisualDensity.standard,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: foreground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: MafiaSizes.bottomNavigation,
        backgroundColor: surface,
        indicatorColor: accent.withValues(alpha: .18),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            color: selected ? accent : muted,
            fontSize: 11,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceAlt,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: MafiaSpacing.md,
          vertical: MafiaSpacing.sm,
        ),
        hintStyle: TextStyle(color: muted, fontSize: 12),
        labelStyle: TextStyle(color: muted, fontSize: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(MafiaRadius.md),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(MafiaRadius.md),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(MafiaRadius.md),
          borderSide: BorderSide(color: accent, width: 1.4),
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MafiaRadius.xl),
          side: BorderSide(color: border),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, MafiaSizes.buttonHeight),
          backgroundColor: accent,
          foregroundColor: brightness == Brightness.dark
              ? const Color(0xFF211A12)
              : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(MafiaRadius.md),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, MafiaSizes.buttonHeight),
          foregroundColor: foreground,
          side: BorderSide(color: border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(MafiaRadius.md),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(color: border, thickness: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: brightness == Brightness.dark
            ? const Color(0xFF30333E)
            : const Color(0xFF292A31),
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MafiaRadius.md),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
