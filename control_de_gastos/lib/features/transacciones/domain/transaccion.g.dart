// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaccion.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Transaccion _$TransaccionFromJson(Map<String, dynamic> json) => _Transaccion(
  id: json['id'] as String,
  fecha: toFechaLocal(json['fecha']),
  tipo: json['tipo'] as String,
  subtipo: json['subtipo'] as String?,
  montoBs: toDoubleNonNull(json['monto_bs']),
  tasaDolar: toDoubleNullable(json['tasa_dolar']),
  montoUsd: toDoubleNullable(json['monto_usd']),
  tasaEuro: toDoubleNullable(json['tasa_euro']),
  montoEur: toDoubleNullable(json['monto_eur']),
  comisionBs: toDoubleNullable(json['comision_bs']),
  comisionFuente: json['comision_fuente'] as String?,
  referencia: json['referencia'] as String?,
  celularOrigen: json['celular_origen'] as String?,
  contactoDestino: json['contacto_destino'] as String?,
  bancoDestino: json['banco_destino'] as String?,
  beneficiario: json['beneficiario'] as String?,
  comercio: json['comercio'] as String?,
  tarjetaUltimos: json['tarjeta_ultimos'] as String?,
  categoria: json['categoria'] as String?,
  concepto: json['concepto'] as String?,
  nota: json['nota'] as String?,
  etiquetas: json['etiquetas'] == null
      ? const <String>[]
      : toStringList(json['etiquetas']),
  mesCorte: json['mes_corte'] as String?,
  creadoEn: toFechaLocalNullable(json['creado_en']),
);

Map<String, dynamic> _$TransaccionToJson(_Transaccion instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fecha': instance.fecha.toIso8601String(),
      'tipo': instance.tipo,
      'subtipo': instance.subtipo,
      'monto_bs': instance.montoBs,
      'tasa_dolar': instance.tasaDolar,
      'monto_usd': instance.montoUsd,
      'tasa_euro': instance.tasaEuro,
      'monto_eur': instance.montoEur,
      'comision_bs': instance.comisionBs,
      'comision_fuente': instance.comisionFuente,
      'referencia': instance.referencia,
      'celular_origen': instance.celularOrigen,
      'contacto_destino': instance.contactoDestino,
      'banco_destino': instance.bancoDestino,
      'beneficiario': instance.beneficiario,
      'comercio': instance.comercio,
      'tarjeta_ultimos': instance.tarjetaUltimos,
      'categoria': instance.categoria,
      'concepto': instance.concepto,
      'nota': instance.nota,
      'etiquetas': instance.etiquetas,
      'mes_corte': instance.mesCorte,
      'creado_en': instance.creadoEn?.toIso8601String(),
    };
