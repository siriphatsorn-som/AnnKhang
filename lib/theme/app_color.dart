import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFFD2482A);
  static const Color primaryLight = Color(0xFFFF8C55);
  static const Color primaryDark = Color(0xFFC44E1A);
  static const Color accent = Color(0xFFFFB347);

  static const Color background = Color(0xFFFFF8F4);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color card = Color(0xFFFFF1E8);

  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF6B6B6B);
  static const Color textHint = Color(0xFFAAAAAA);

  static const Color error = Colors.red;
  static const Color success = Colors.green;

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFE8652A), Color(0xFFFF9A5C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
  colors: [Color(0xFFFFFBF7), Color(0xFFFFF0E6), Color(0xFFFFD4B0)],
  stops: [0.0, 0.5, 1.0],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);
}
