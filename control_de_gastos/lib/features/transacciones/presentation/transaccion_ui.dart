import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../domain/transaccion.dart';

/// Helpers de presentación para transacciones (color, signo, etiquetas, método).

Color colorTipo(Transaccion t) {
  if (t.esEntrada) return AppColors.entrada;
  if (t.esRechazado) return AppColors.advertencia;
  return AppColors.salida;
}

/// Color del texto del monto (entrada resalta en verde; el resto, neutro).
Color colorMonto(Transaccion t) =>
    t.esEntrada ? AppColors.entrada : AppColors.textoPrimario;

String signoMonto(Transaccion t) => t.esEntrada ? '+' : '−';

String etiquetaTipo(Transaccion t) {
  if (t.esEntrada) return 'Entrada';
  if (t.esRechazado) return 'Rechazado';
  return 'Salida';
}

/// Inicial para el chip (primera letra del nombre legible).
String inicial(Transaccion t) {
  final n = t.nombreLegible.trim();
  return n.isEmpty ? '?' : n.substring(0, 1).toUpperCase();
}

/// Método de pago legible, derivado del subtipo.
String metodoLegible(Transaccion t) {
  switch (t.subtipo) {
    case 'recibido':
    case 'enviado':
      return 'Pago móvil';
    case 'transferencia':
      return 'Transferencia';
    case 'tarjeta':
      final u = t.tarjetaUltimos;
      return (u != null && u.isNotEmpty) ? 'Tarjeta ·· $u' : 'Tarjeta';
    case 'pago_inmediato':
      return 'Pago inmediato';
    case 'servicio':
      return 'Pago de servicio';
    case 'rechazado':
      return 'Rechazado';
    case null:
      return 'Manual';
    default:
      return t.subtipo!;
  }
}
