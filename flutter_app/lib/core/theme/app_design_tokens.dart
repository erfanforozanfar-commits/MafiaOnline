import 'package:flutter/material.dart';

/// Shared visual constants for the Mafia Online design system.
abstract final class MafiaSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double section = 28;
}

abstract final class MafiaRadius {
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 24;
  static const double pill = 999;
}

abstract final class MafiaSizes {
  static const double iconButton = 44;
  static const double listIcon = 46;
  static const double buttonHeight = 50;
  static const double bottomNavigation = 72;
  static const double contentMaxWidth = 640;
}

abstract final class MafiaPalette {
  static const Color background = Color(0xFF101116);
  static const Color surface = Color(0xFF1B1D25);
  static const Color surfaceAlt = Color(0xFF242733);
  static const Color gold = Color(0xFFC9A45C);
  static const Color goldDark = Color(0xFF8C6B3D);
  static const Color text = Color(0xFFF4F1EA);
  static const Color muted = Color(0xFF9A9DA8);
  static const Color border = Color(0xFF30333E);
  static const Color success = Color(0xFF62B68A);
  static const Color warning = Color(0xFFE0AE58);
  static const Color danger = Color(0xFFE07878);
  static const Color info = Color(0xFF78A9C8);
}
