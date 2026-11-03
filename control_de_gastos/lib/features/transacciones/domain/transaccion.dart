import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/json/num_parsers.dart';

part 'transaccion.freezed.dart';
part 'transaccion.g.dart';

/// Una transacción bancaria. Los campos vienen de la tabla `transacciones` de
/// Supabase. Solo `categoria`, `concepto`, `nota` y `etiquetas` son editables por
/// la app; el resto es de solo lectura (lo escribe el backend).
@freezed
abstract class Transaccion with _$Transaccion {
  const Transaccion._();

  const factory Transaccion({
    required String id,
    @JsonKey(fromJson: toFechaLocal) required DateTime fecha,
    required String tipo,
    String? subtipo,
    @JsonKey(name: 'monto_bs', fromJson: toDoubleNonNull)
    required double montoBs,
    @JsonKey(name: 'tasa_dolar', fromJson: toDoubleNullable) double? tasaDolar,
    @JsonKey(name: 'monto_usd', fromJson: toDoubleNullable) double? montoUsd,
    @JsonKey(name: 'tasa_euro', fromJson: toDoubleNullable) double? tasaEuro,
    @JsonKey(name: 'monto_eur', fromJson: toDoubleNullable) double? montoEur,
    @JsonKey(name: 'comision_bs', fromJson: toDoubleNullable)
    double? comisionBs,
    @JsonKey(name: 'comision_fuente') String? comisionFuente,
    String? referencia,
    @JsonKey(name: 'celular_origen') String? celularOrigen,
    @JsonKey(name: 'contacto_destino') String? contactoDestino,
    @JsonKey(name: 'banco_destino') String? bancoDestino,
    String? beneficiario,
    String? comercio,
    @JsonKey(name: 'tarjeta_ultimos') String? tarjetaUltimos,
    String? categoria,
    String? concepto,
    String? nota,
    @JsonKey(fromJson: toStringList)
    @Default(<String>[])
    List<String> etiquetas,
    @JsonKey(name: 'mes_corte') String? mesCorte,
    // Momento en que la fila entró a la base (lo pone Postgres).
    @JsonKey(name: 'creado_en', fromJson: toFechaLocalNullable)
    DateTime? creadoEn,
  }) = _Transaccion;

  factory Transaccion.fromJson(Map<String, dynamic> json) =>
      _$TransaccionFromJson(json);

  // ── Helpers de dominio ─────────────────────────────────────────────────
  bool get esEntrada => tipo == 'entrada';
  bool get esRechazado => tipo == 'rechazado';

  /// 'enriquecimiento' se trata como salida en la UI (ver master-plan §4).
  bool get esSalida => !esEntrada && !esRechazado;

  /// Nombre mostrable: concepto editado si existe, si no un dato legible.
  String get nombreLegible {
    final c = concepto?.trim();
    if (c != null && c.isNotEmpty) return c;
    return comercio ??
        beneficiario ??
        contactoDestino ??
        celularOrigen ??
        'Movimiento';
  }

  bool get tieneCategoria {
    final cat = categoria?.trim();
    return cat != null && cat.isNotEmpty && cat != 'Sin categoría';
  }
}
