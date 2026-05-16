import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/colors.dart';

/// Tema oscuro principal de la aplicación.
/// Sigue la paleta proporcionada y aplica tipografías Montserrat (títulos)
/// e Inter (cuerpo) usando `google_fonts`.
class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    final base = ThemeData.dark();

    return base.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.secondaryBackground,
      cardColor: AppColors.surface,
      dividerColor: AppColors.divider,
      colorScheme: ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surface,
        background: AppColors.background,
        error: AppColors.error,
        onPrimary: AppColors.textPrimary,
        onSecondary: AppColors.textPrimary,
        onSurface: AppColors.textPrimary,
        onBackground: AppColors.textPrimary,
        onError: AppColors.textPrimary,
      ),

      // TextTheme usando Google Fonts
      textTheme: TextTheme(
        displayLarge: GoogleFonts.montserrat(color: AppColors.textPrimary, fontSize: 32, fontWeight: FontWeight.w700),
        titleLarge: GoogleFonts.montserrat(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600),
        bodyLarge: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 14),
        bodyMedium: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 13),
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.secondaryBackground,
        elevation: 0,
        titleTextStyle: GoogleFonts.montserrat(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),

      // Se omite `cardTheme` explícito para compatibilidad con distintas versiones
      // de Flutter; usar `Card` con `shape` y `color` en cada tarjeta cuando sea necesario.

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textPrimary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.background,
      ),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.secondaryBackground,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        showUnselectedLabels: true,
      ),
    );
  }
}
