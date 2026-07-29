import 'package:flutter/material.dart';

class GlassTheme {
  // Base colors
  static const Color background = Color(0xFF0A0A1A);
  static const Color glassWhite = Color(0x26FFFFFF);    // 15% white
  static const Color glassBorder = Color(0x40FFFFFF);   // 25% white
  static const Color accentBlue = Color(0xFF007AFF);    // iOS blue
  static const Color accentGreen = Color(0xFF34C759);

  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: background,
    colorScheme: const ColorScheme.dark(
      primary: accentBlue,
      secondary: accentGreen,
      surface: glassWhite,
    ),
    fontFamily: 'SF Pro Display', // Add font or use default
  );
}