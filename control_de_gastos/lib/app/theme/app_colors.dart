import 'package:flutter/material.dart';

/// Paleta extraída del prototipo de diseño (`design/template_decoded.html`).
/// Tema oscuro suave. No introducir colores fuera de esta paleta sin actualizar
/// la referencia visual.
abstract final class AppColors {
  // Fondos
  static const Color fondoApp = Color(0xFF0E1215);
  static const Color fondoPantalla = Color(0xFF12171B);
  static const Color tarjeta = Color(0xFF1B2228);
  static const Color superficieElevada = Color(0xFF242E35);
  static const Color superficieHover = Color(0xFF20292F);

  // Marca / acento
  static const Color acento = Color(0xFF6EC9D8); // turquesa

  // Semánticos de flujo
  static const Color entrada = Color(0xFF7FD6A4); // verde
  static const Color salida = Color(0xFFEA9C8D); // salmón
  static const Color advertencia = Color(
    0xFFE3C98E,
  ); // ámbar (rechazado / alertas)

  // Texto
  static const Color textoPrimario = Color(0xFFE8EDF0);
  static const Color textoSecundario = Color(0xFF8B98A0);
  static const Color textoTenue = Color(0xFF5B6770);
  static const Color textoAzulado = Color(0xFF9EB8C4);

  // Bordes
  static const Color bordeTarjeta = Color(0x0FFFFFFF); // rgba(255,255,255,0.06)
  static const Color bordeSutil = Color(0x0DFFFFFF); // rgba(255,255,255,0.05)

  // Barra de navegación inferior — rgba(18,23,27,0.9)
  static const Color navFondo = Color(0xE612171B);
}
