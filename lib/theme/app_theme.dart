import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryGreen = Color(0xFF1B4332);
  static const Color inactiveGrey = Color(0xFFE5E5E5);
  static const Color textDark = Color(0xFF2D2D2D);
  static const Color white = Colors.white;
  static const Color pink = Color(0xFFFFC0CB);

  static ThemeData themeData = ThemeData(
    primaryColor: primaryGreen,
    scaffoldBackgroundColor: white,
    colorScheme: ColorScheme.light(
      primary: primaryGreen,
      secondary: pink,
      surface: white,
      background: white,
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 48,
        fontWeight: FontWeight.bold,
        color: textDark,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: textDark,
      ),
      labelLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: white,
      ),
    ),
  );
} 