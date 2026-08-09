// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bolsillo.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Bolsillo _$BolsilloFromJson(Map<String, dynamic> json) => _Bolsillo(
  id: json['id'] as String,
  nombre: json['nombre'] as String,
  moneda: json['moneda'] as String? ?? 'usdt',
  orden: (json['orden'] as num?)?.toInt() ?? 0,
  archivado: json['archivado'] as bool? ?? false,
);

Map<String, dynamic> _$BolsilloToJson(_Bolsillo instance) => <String, dynamic>{
  'id': instance.id,
  'nombre': instance.nombre,
  'moneda': instance.moneda,
  'orden': instance.orden,
  'archivado': instance.archivado,
};

_MovimientoAhorro _$MovimientoAhorroFromJson(Map<String, dynamic> json) =>
    _MovimientoAhorro(
      id: json['id'] as String,
      bolsilloId: json['bolsillo_id'] as String,
      fecha: DateTime.parse(json['fecha'] as String),
      monto: toDoubleNonNull(json['monto']),
      nota: json['nota'] as String?,
    );

Map<String, dynamic> _$MovimientoAhorroToJson(_MovimientoAhorro instance) =>
    <String, dynamic>{
      'id': instance.id,
      'bolsillo_id': instance.bolsilloId,
      'fecha': instance.fecha.toIso8601String(),
      'monto': instance.monto,
      'nota': instance.nota,
    };
