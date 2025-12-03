import 'package:flutter/material.dart';
import 'colors.dart';
import 'text_styles.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: AppColors.deepPlum,
      scaffoldBackgroundColor: AppColors.cream,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.deepPlum,
        primary: AppColors.deepPlum,
        secondary: AppColors.softPink,
        surface: AppColors.white,
      ),
      useMaterial3: true,
      textTheme: TextTheme(
        displayLarge: AppTextStyles.heroTitle,
        displayMedium: AppTextStyles.pageTitle,
        displaySmall: AppTextStyles.sectionTitle,
        headlineMedium: AppTextStyles.cardTitle,
        headlineSmall: AppTextStyles.subtitle,
        bodyLarge: AppTextStyles.bodyLarge,
        bodyMedium: AppTextStyles.body,
        bodySmall: AppTextStyles.bodySmall,
        labelSmall: AppTextStyles.caption,
      ),
    );
  }
}
