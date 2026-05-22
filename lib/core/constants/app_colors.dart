import 'package:flutter/material.dart';

/// Paleta de colores agro: azul cielo + blanco nube + verde campo
class AppColors {
  AppColors._();

  // ── Azul Cielo (primario) ──────────────────────────────
  static const Color sky         = Color(0xFF4BA3D3); // botones, acciones principales
  static const Color sky2        = Color(0xFF6DB8E2); // hover / estado activo
  static const Color sky3        = Color(0xFFA8D8F0); // bordes suaves
  static const Color sky4        = Color(0xFFD6EEFA); // fondos de headers
  static const Color sky5        = Color(0xFFEBF6FD); // fondos de chips e íconos

  // ── Verde Campo (éxito / naturaleza) ──────────────────
  static const Color fieldGreen  = Color(0xFF52B788); // éxito, ingresos
  static const Color green2      = Color(0xFF74C69D); // hover verde
  static const Color green3      = Color(0xFFB7E4C7); // bordes verdes suaves
  static const Color green4      = Color(0xFFD8F3DC); // fondos badges verdes
  static const Color green5      = Color(0xFFF0FAF2); // fondo muy suave

  // ── Blanco Nube (fondos) ──────────────────────────────
  static const Color cloudWhite  = Color(0xFFF8FBFF); // fondo general de pantalla
  static const Color surface1    = Color(0xFFEEF4FA); // superficies secundarias
  static const Color surface2    = Color(0xFFE0ECF5); // bordes generales
  static const Color surface3    = Color(0xFFF8FBFF); // fondo de cards

  // ── Texto ─────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFF1C3344); // títulos
  static const Color textSecondary = Color(0xFF3A5C74); // cuerpo
  static const Color textTertiary  = Color(0xFF6B90A8); // labels / subtítulos
  static const Color textHint      = Color(0xFFA8C6D8); // placeholders

  // ── Semánticos ────────────────────────────────────────
  static const Color warning  = Color(0xFFE9A23B); // advertencia / renovación
  static const Color danger   = Color(0xFFD95C5C); // peligro / gastos
  static const Color success  = Color(0xFF52B788); // alias de fieldGreen
  static const Color info     = Color(0xFF4BA3D3); // alias de sky

  // ── Separadores ───────────────────────────────────────
  static const Color divider  = Color(0x1F4BA3D3); // rgba(75,163,211,0.12)
  static const Color border   = Color(0xFFE0ECF5); // borde estándar
}
