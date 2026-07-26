// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'categoria.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Categoria _$CategoriaFromJson(Map<String, dynamic> json) => _Categoria(
  id: json['id'] as String,
  nombre: json['nombre'] as String,
  colorHex: (json['colorHex'] as num).toInt(),
  orden: (json['orden'] as num).toInt(),
  contarEnEstadisticas: json['contarEnEstadisticas'] as bool? ?? true,
);

Map<String, dynamic> _$CategoriaToJson(_Categoria instance) =>
    <String, dynamic>{
      'id': instance.id,
      'nombre': instance.nombre,
      'colorHex': instance.colorHex,
      'orden': instance.orden,
      'contarEnEstadisticas': instance.contarEnEstadisticas,
    };
