import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

class AppTextStyles {
  // Headings (Caveat)
  static TextStyle get heroTitle => GoogleFonts.caveat(
    fontSize: 60,
    fontWeight: FontWeight.bold,
    color: AppColors.deepPlum,
  );

  static TextStyle get pageTitle => GoogleFonts.caveat(
    fontSize: 48,
    fontWeight: FontWeight.bold,
    color: AppColors.deepPlum,
  );

  static TextStyle get sectionTitle => GoogleFonts.caveat(
    fontSize: 36,
    fontWeight: FontWeight.bold,
    color: AppColors.deepPlum,
  );

  static TextStyle get cardTitle => GoogleFonts.caveat(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.deepPlum,
  );

  static TextStyle get subtitle => GoogleFonts.caveat(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.deepPlum,
  );

  // Body (Poppins)
  static TextStyle get bodyLarge => GoogleFonts.poppins(
    fontSize: 18,
    fontWeight: FontWeight.w400,
    color: AppColors.deepPlum.withValues(alpha: 0.8),
  );

  static TextStyle get body => GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.deepPlum.withValues(alpha: 0.8),
  );

  static TextStyle get bodySmall => GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.deepPlum.withValues(alpha: 0.7),
  );

  static TextStyle get caption => GoogleFonts.poppins(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.deepPlum.withValues(alpha: 0.7),
  );
}
