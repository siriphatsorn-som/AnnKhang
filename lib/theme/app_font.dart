import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import './app_color.dart';

class AppText {
  static TextTheme textTheme = GoogleFonts.kanitTextTheme().copyWith(
 
    headlineLarge: const TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.bold,
      color: AppColors.textPrimary,
    ),
    headlineMedium: const TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    ),

    bodyLarge: const TextStyle(
      fontSize: 16,
      color: AppColors.textPrimary,
    ),
    bodyMedium: const TextStyle(
      fontSize: 14,
      color: AppColors.textSecondary,
    ),

    labelLarge: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: Colors.white,
    ),
  );
}