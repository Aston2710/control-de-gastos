import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Tema de la app. Replica el prototipo de diseño: tema oscuro suave, acento
/// turquesa, tipografía Manrope para UI y Space Grotesk para montos.
abstract final class AppTheme {
  static ThemeData get oscuro {
    final base = ThemeData.dark(useMaterial3: true);

    final textTheme = GoogleFonts.manropeTextTheme(base.textTheme).apply(
      bodyColor: AppColors.textoPrimario,
      displayColor: AppColors.textoPrimario,
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.fondoPantalla,
      canvasColor: AppColors.fondoPantalla,
      textTheme: textTheme,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.acento,
        onPrimary: AppColors.fondoApp,
        secondary: AppColors.acento,
        onSecondary: AppColors.fondoApp,
        surface: AppColors.tarjeta,
        onSurface: AppColors.textoPrimario,
        error: AppColors.salida,
      ),
      splashColor: AppColors.acento.withValues(alpha: 0.08),
      highlightColor: Colors.transparent,
    );
  }

  /// Estilo para montos y valores numéricos (fuente Space Grotesk).
  static TextStyle numero({
    double size = 16,
    FontWeight weight = FontWeight.w600,
    Color color = AppColors.textoPrimario,
    double letterSpacing = -0.5,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
    );
  }
}
