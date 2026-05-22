import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Tipografía centralizada con Poppins como fuente principal
class AppTextStyles {
  AppTextStyles._();

  static TextStyle get h1 => GoogleFonts.poppins(
    fontSize: 22, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, letterSpacing: -0.5,
  );

  static TextStyle get h2 => GoogleFonts.poppins(
    fontSize: 18, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, letterSpacing: -0.3,
  );

  static TextStyle get h3 => GoogleFonts.poppins(
    fontSize: 15, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static TextStyle get body => GoogleFonts.poppins(
    fontSize: 13, fontWeight: FontWeight.w400,
    color: AppColors.textSecondary, height: 1.5,
  );

  static TextStyle get bodyBold => GoogleFonts.poppins(
    fontSize: 13, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static TextStyle get caption => GoogleFonts.poppins(
    fontSize: 11, fontWeight: FontWeight.w400,
    color: AppColors.textTertiary,
  );

  static TextStyle get label => GoogleFonts.poppins(
    fontSize: 10, fontWeight: FontWeight.w600,
    color: AppColors.textTertiary, letterSpacing: 0.5,
  );

  static TextStyle get kpiValue => GoogleFonts.poppins(
    fontSize: 22, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, letterSpacing: -0.8,
  );

  static TextStyle get btnText => GoogleFonts.poppins(
    fontSize: 13, fontWeight: FontWeight.w700,
    color: Colors.white,
  );
}
