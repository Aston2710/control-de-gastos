import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/json/num_parsers.dart';

part 'configuracion.freezed.dart';
part 'configuracion.g.dart';

/// Configuración del usuario (tabla `configuracion` en Supabase, fila única).
@freezed
abstract class Configuracion with _$Configuracion {
  const Configuracion._();

  const factory Configuracion({
    required String id,
    @JsonKey(name: 'limite_mensual_bs', fromJson: toDoubleNullable)
    double? limiteMensualBs,
    @JsonKey(name: 'limite_mensual_usd', fromJson: toDoubleNullable)
    double? limiteMensualUsd,
    @JsonKey(name: 'alerta_porcentaje') @Default(80) int alertaPorcentaje,
    @JsonKey(name: 'moneda_principal') String? monedaPrincipal,
    @JsonKey(name: 'saldo_base', fromJson: toDoubleNullable) double? saldoBase,
    @JsonKey(name: 'saldo_fecha', fromJson: toFechaLocalNullable)
    DateTime? saldoFecha,
    @JsonKey(name: 'meta_ahorro', fromJson: toDoubleNullable)
    double? metaAhorro,
    @JsonKey(name: 'meta_ahorro_moneda') String? metaAhorroMoneda,
    @JsonKey(name: 'meta_ahorro_categoria') String? metaAhorroCategoria,
    // Ancla del ahorro total: euros que ya existían antes de `ahorroFecha`.
    // Mismo patrón que saldoBase/saldoFecha, pero para la "segunda cuenta".
    @JsonKey(name: 'ahorro_base_eur', fromJson: toDoubleNullable)
    double? ahorroBaseEur,
    @JsonKey(name: 'ahorro_fecha', fromJson: toFechaLocalNullable)
    DateTime? ahorroFecha,
    // Corte de la bandeja "Por revisar": solo entran movimientos desde aquí.
    @JsonKey(name: 'revision_desde', fromJson: toFechaLocalNullable)
    DateTime? revisionDesde,
  }) = _Configuracion;

  factory Configuracion.fromJson(Map<String, dynamic> json) =>
      _$ConfiguracionFromJson(json);
}
