// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'configuracion.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Configuracion _$ConfiguracionFromJson(Map<String, dynamic> json) =>
    _Configuracion(
      id: json['id'] as String,
      limiteMensualBs: toDoubleNullable(json['limite_mensual_bs']),
      limiteMensualUsd: toDoubleNullable(json['limite_mensual_usd']),
      alertaPorcentaje: (json['alerta_porcentaje'] as num?)?.toInt() ?? 80,
      monedaPrincipal: json['moneda_principal'] as String?,
      saldoBase: toDoubleNullable(json['saldo_base']),
      saldoFecha: toFechaLocalNullable(json['saldo_fecha']),
      metaAhorro: toDoubleNullable(json['meta_ahorro']),
      metaAhorroMoneda: json['meta_ahorro_moneda'] as String?,
      metaAhorroCategoria: json['meta_ahorro_categoria'] as String?,
      ahorroBaseEur: toDoubleNullable(json['ahorro_base_eur']),
      ahorroFecha: toFechaLocalNullable(json['ahorro_fecha']),
      revisionDesde: toFechaLocalNullable(json['revision_desde']),
    );

Map<String, dynamic> _$ConfiguracionToJson(_Configuracion instance) =>
    <String, dynamic>{
      'id': instance.id,
      'limite_mensual_bs': instance.limiteMensualBs,
      'limite_mensual_usd': instance.limiteMensualUsd,
      'alerta_porcentaje': instance.alertaPorcentaje,
      'moneda_principal': instance.monedaPrincipal,
      'saldo_base': instance.saldoBase,
      'saldo_fecha': instance.saldoFecha?.toIso8601String(),
      'meta_ahorro': instance.metaAhorro,
      'meta_ahorro_moneda': instance.metaAhorroMoneda,
      'meta_ahorro_categoria': instance.metaAhorroCategoria,
      'ahorro_base_eur': instance.ahorroBaseEur,
      'ahorro_fecha': instance.ahorroFecha?.toIso8601String(),
      'revision_desde': instance.revisionDesde?.toIso8601String(),
    };
