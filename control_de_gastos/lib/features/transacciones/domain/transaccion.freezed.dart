// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transaccion.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Transaccion {

 String get id;@JsonKey(fromJson: toFechaLocal) DateTime get fecha; String get tipo; String? get subtipo;@JsonKey(name: 'monto_bs', fromJson: toDoubleNonNull) double get montoBs;@JsonKey(name: 'tasa_dolar', fromJson: toDoubleNullable) double? get tasaDolar;@JsonKey(name: 'monto_usd', fromJson: toDoubleNullable) double? get montoUsd;@JsonKey(name: 'tasa_euro', fromJson: toDoubleNullable) double? get tasaEuro;@JsonKey(name: 'monto_eur', fromJson: toDoubleNullable) double? get montoEur;@JsonKey(name: 'comision_bs', fromJson: toDoubleNullable) double? get comisionBs;@JsonKey(name: 'comision_fuente') String? get comisionFuente; String? get referencia;@JsonKey(name: 'celular_origen') String? get celularOrigen;@JsonKey(name: 'contacto_destino') String? get contactoDestino;@JsonKey(name: 'banco_destino') String? get bancoDestino; String? get beneficiario; String? get comercio;@JsonKey(name: 'tarjeta_ultimos') String? get tarjetaUltimos; String? get categoria; String? get concepto; String? get nota;@JsonKey(fromJson: toStringList) List<String> get etiquetas;@JsonKey(name: 'mes_corte') String? get mesCorte;// Momento en que la fila entró a la base (lo pone Postgres).
@JsonKey(name: 'creado_en', fromJson: toFechaLocalNullable) DateTime? get creadoEn;
/// Create a copy of Transaccion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransaccionCopyWith<Transaccion> get copyWith => _$TransaccionCopyWithImpl<Transaccion>(this as Transaccion, _$identity);

  /// Serializes this Transaccion to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Transaccion&&(identical(other.id, id) || other.id == id)&&(identical(other.fecha, fecha) || other.fecha == fecha)&&(identical(other.tipo, tipo) || other.tipo == tipo)&&(identical(other.subtipo, subtipo) || other.subtipo == subtipo)&&(identical(other.montoBs, montoBs) || other.montoBs == montoBs)&&(identical(other.tasaDolar, tasaDolar) || other.tasaDolar == tasaDolar)&&(identical(other.montoUsd, montoUsd) || other.montoUsd == montoUsd)&&(identical(other.tasaEuro, tasaEuro) || other.tasaEuro == tasaEuro)&&(identical(other.montoEur, montoEur) || other.montoEur == montoEur)&&(identical(other.comisionBs, comisionBs) || other.comisionBs == comisionBs)&&(identical(other.comisionFuente, comisionFuente) || other.comisionFuente == comisionFuente)&&(identical(other.referencia, referencia) || other.referencia == referencia)&&(identical(other.celularOrigen, celularOrigen) || other.celularOrigen == celularOrigen)&&(identical(other.contactoDestino, contactoDestino) || other.contactoDestino == contactoDestino)&&(identical(other.bancoDestino, bancoDestino) || other.bancoDestino == bancoDestino)&&(identical(other.beneficiario, beneficiario) || other.beneficiario == beneficiario)&&(identical(other.comercio, comercio) || other.comercio == comercio)&&(identical(other.tarjetaUltimos, tarjetaUltimos) || other.tarjetaUltimos == tarjetaUltimos)&&(identical(other.categoria, categoria) || other.categoria == categoria)&&(identical(other.concepto, concepto) || other.concepto == concepto)&&(identical(other.nota, nota) || other.nota == nota)&&const DeepCollectionEquality().equals(other.etiquetas, etiquetas)&&(identical(other.mesCorte, mesCorte) || other.mesCorte == mesCorte)&&(identical(other.creadoEn, creadoEn) || other.creadoEn == creadoEn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,fecha,tipo,subtipo,montoBs,tasaDolar,montoUsd,tasaEuro,montoEur,comisionBs,comisionFuente,referencia,celularOrigen,contactoDestino,bancoDestino,beneficiario,comercio,tarjetaUltimos,categoria,concepto,nota,const DeepCollectionEquality().hash(etiquetas),mesCorte,creadoEn]);

@override
String toString() {
  return 'Transaccion(id: $id, fecha: $fecha, tipo: $tipo, subtipo: $subtipo, montoBs: $montoBs, tasaDolar: $tasaDolar, montoUsd: $montoUsd, tasaEuro: $tasaEuro, montoEur: $montoEur, comisionBs: $comisionBs, comisionFuente: $comisionFuente, referencia: $referencia, celularOrigen: $celularOrigen, contactoDestino: $contactoDestino, bancoDestino: $bancoDestino, beneficiario: $beneficiario, comercio: $comercio, tarjetaUltimos: $tarjetaUltimos, categoria: $categoria, concepto: $concepto, nota: $nota, etiquetas: $etiquetas, mesCorte: $mesCorte, creadoEn: $creadoEn)';
}


}

/// @nodoc
abstract mixin class $TransaccionCopyWith<$Res>  {
  factory $TransaccionCopyWith(Transaccion value, $Res Function(Transaccion) _then) = _$TransaccionCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(fromJson: toFechaLocal) DateTime fecha, String tipo, String? subtipo,@JsonKey(name: 'monto_bs', fromJson: toDoubleNonNull) double montoBs,@JsonKey(name: 'tasa_dolar', fromJson: toDoubleNullable) double? tasaDolar,@JsonKey(name: 'monto_usd', fromJson: toDoubleNullable) double? montoUsd,@JsonKey(name: 'tasa_euro', fromJson: toDoubleNullable) double? tasaEuro,@JsonKey(name: 'monto_eur', fromJson: toDoubleNullable) double? montoEur,@JsonKey(name: 'comision_bs', fromJson: toDoubleNullable) double? comisionBs,@JsonKey(name: 'comision_fuente') String? comisionFuente, String? referencia,@JsonKey(name: 'celular_origen') String? celularOrigen,@JsonKey(name: 'contacto_destino') String? contactoDestino,@JsonKey(name: 'banco_destino') String? bancoDestino, String? beneficiario, String? comercio,@JsonKey(name: 'tarjeta_ultimos') String? tarjetaUltimos, String? categoria, String? concepto, String? nota,@JsonKey(fromJson: toStringList) List<String> etiquetas,@JsonKey(name: 'mes_corte') String? mesCorte,@JsonKey(name: 'creado_en', fromJson: toFechaLocalNullable) DateTime? creadoEn
});




}
/// @nodoc
class _$TransaccionCopyWithImpl<$Res>
    implements $TransaccionCopyWith<$Res> {
  _$TransaccionCopyWithImpl(this._self, this._then);

  final Transaccion _self;
  final $Res Function(Transaccion) _then;

/// Create a copy of Transaccion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fecha = null,Object? tipo = null,Object? subtipo = freezed,Object? montoBs = null,Object? tasaDolar = freezed,Object? montoUsd = freezed,Object? tasaEuro = freezed,Object? montoEur = freezed,Object? comisionBs = freezed,Object? comisionFuente = freezed,Object? referencia = freezed,Object? celularOrigen = freezed,Object? contactoDestino = freezed,Object? bancoDestino = freezed,Object? beneficiario = freezed,Object? comercio = freezed,Object? tarjetaUltimos = freezed,Object? categoria = freezed,Object? concepto = freezed,Object? nota = freezed,Object? etiquetas = null,Object? mesCorte = freezed,Object? creadoEn = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fecha: null == fecha ? _self.fecha : fecha // ignore: cast_nullable_to_non_nullable
as DateTime,tipo: null == tipo ? _self.tipo : tipo // ignore: cast_nullable_to_non_nullable
as String,subtipo: freezed == subtipo ? _self.subtipo : subtipo // ignore: cast_nullable_to_non_nullable
as String?,montoBs: null == montoBs ? _self.montoBs : montoBs // ignore: cast_nullable_to_non_nullable
as double,tasaDolar: freezed == tasaDolar ? _self.tasaDolar : tasaDolar // ignore: cast_nullable_to_non_nullable
as double?,montoUsd: freezed == montoUsd ? _self.montoUsd : montoUsd // ignore: cast_nullable_to_non_nullable
as double?,tasaEuro: freezed == tasaEuro ? _self.tasaEuro : tasaEuro // ignore: cast_nullable_to_non_nullable
as double?,montoEur: freezed == montoEur ? _self.montoEur : montoEur // ignore: cast_nullable_to_non_nullable
as double?,comisionBs: freezed == comisionBs ? _self.comisionBs : comisionBs // ignore: cast_nullable_to_non_nullable
as double?,comisionFuente: freezed == comisionFuente ? _self.comisionFuente : comisionFuente // ignore: cast_nullable_to_non_nullable
as String?,referencia: freezed == referencia ? _self.referencia : referencia // ignore: cast_nullable_to_non_nullable
as String?,celularOrigen: freezed == celularOrigen ? _self.celularOrigen : celularOrigen // ignore: cast_nullable_to_non_nullable
as String?,contactoDestino: freezed == contactoDestino ? _self.contactoDestino : contactoDestino // ignore: cast_nullable_to_non_nullable
as String?,bancoDestino: freezed == bancoDestino ? _self.bancoDestino : bancoDestino // ignore: cast_nullable_to_non_nullable
as String?,beneficiario: freezed == beneficiario ? _self.beneficiario : beneficiario // ignore: cast_nullable_to_non_nullable
as String?,comercio: freezed == comercio ? _self.comercio : comercio // ignore: cast_nullable_to_non_nullable
as String?,tarjetaUltimos: freezed == tarjetaUltimos ? _self.tarjetaUltimos : tarjetaUltimos // ignore: cast_nullable_to_non_nullable
as String?,categoria: freezed == categoria ? _self.categoria : categoria // ignore: cast_nullable_to_non_nullable
as String?,concepto: freezed == concepto ? _self.concepto : concepto // ignore: cast_nullable_to_non_nullable
as String?,nota: freezed == nota ? _self.nota : nota // ignore: cast_nullable_to_non_nullable
as String?,etiquetas: null == etiquetas ? _self.etiquetas : etiquetas // ignore: cast_nullable_to_non_nullable
as List<String>,mesCorte: freezed == mesCorte ? _self.mesCorte : mesCorte // ignore: cast_nullable_to_non_nullable
as String?,creadoEn: freezed == creadoEn ? _self.creadoEn : creadoEn // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Transaccion].
extension TransaccionPatterns on Transaccion {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Transaccion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Transaccion() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Transaccion value)  $default,){
final _that = this;
switch (_that) {
case _Transaccion():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Transaccion value)?  $default,){
final _that = this;
switch (_that) {
case _Transaccion() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(fromJson: toFechaLocal)  DateTime fecha,  String tipo,  String? subtipo, @JsonKey(name: 'monto_bs', fromJson: toDoubleNonNull)  double montoBs, @JsonKey(name: 'tasa_dolar', fromJson: toDoubleNullable)  double? tasaDolar, @JsonKey(name: 'monto_usd', fromJson: toDoubleNullable)  double? montoUsd, @JsonKey(name: 'tasa_euro', fromJson: toDoubleNullable)  double? tasaEuro, @JsonKey(name: 'monto_eur', fromJson: toDoubleNullable)  double? montoEur, @JsonKey(name: 'comision_bs', fromJson: toDoubleNullable)  double? comisionBs, @JsonKey(name: 'comision_fuente')  String? comisionFuente,  String? referencia, @JsonKey(name: 'celular_origen')  String? celularOrigen, @JsonKey(name: 'contacto_destino')  String? contactoDestino, @JsonKey(name: 'banco_destino')  String? bancoDestino,  String? beneficiario,  String? comercio, @JsonKey(name: 'tarjeta_ultimos')  String? tarjetaUltimos,  String? categoria,  String? concepto,  String? nota, @JsonKey(fromJson: toStringList)  List<String> etiquetas, @JsonKey(name: 'mes_corte')  String? mesCorte, @JsonKey(name: 'creado_en', fromJson: toFechaLocalNullable)  DateTime? creadoEn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Transaccion() when $default != null:
return $default(_that.id,_that.fecha,_that.tipo,_that.subtipo,_that.montoBs,_that.tasaDolar,_that.montoUsd,_that.tasaEuro,_that.montoEur,_that.comisionBs,_that.comisionFuente,_that.referencia,_that.celularOrigen,_that.contactoDestino,_that.bancoDestino,_that.beneficiario,_that.comercio,_that.tarjetaUltimos,_that.categoria,_that.concepto,_that.nota,_that.etiquetas,_that.mesCorte,_that.creadoEn);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(fromJson: toFechaLocal)  DateTime fecha,  String tipo,  String? subtipo, @JsonKey(name: 'monto_bs', fromJson: toDoubleNonNull)  double montoBs, @JsonKey(name: 'tasa_dolar', fromJson: toDoubleNullable)  double? tasaDolar, @JsonKey(name: 'monto_usd', fromJson: toDoubleNullable)  double? montoUsd, @JsonKey(name: 'tasa_euro', fromJson: toDoubleNullable)  double? tasaEuro, @JsonKey(name: 'monto_eur', fromJson: toDoubleNullable)  double? montoEur, @JsonKey(name: 'comision_bs', fromJson: toDoubleNullable)  double? comisionBs, @JsonKey(name: 'comision_fuente')  String? comisionFuente,  String? referencia, @JsonKey(name: 'celular_origen')  String? celularOrigen, @JsonKey(name: 'contacto_destino')  String? contactoDestino, @JsonKey(name: 'banco_destino')  String? bancoDestino,  String? beneficiario,  String? comercio, @JsonKey(name: 'tarjeta_ultimos')  String? tarjetaUltimos,  String? categoria,  String? concepto,  String? nota, @JsonKey(fromJson: toStringList)  List<String> etiquetas, @JsonKey(name: 'mes_corte')  String? mesCorte, @JsonKey(name: 'creado_en', fromJson: toFechaLocalNullable)  DateTime? creadoEn)  $default,) {final _that = this;
switch (_that) {
case _Transaccion():
return $default(_that.id,_that.fecha,_that.tipo,_that.subtipo,_that.montoBs,_that.tasaDolar,_that.montoUsd,_that.tasaEuro,_that.montoEur,_that.comisionBs,_that.comisionFuente,_that.referencia,_that.celularOrigen,_that.contactoDestino,_that.bancoDestino,_that.beneficiario,_that.comercio,_that.tarjetaUltimos,_that.categoria,_that.concepto,_that.nota,_that.etiquetas,_that.mesCorte,_that.creadoEn);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(fromJson: toFechaLocal)  DateTime fecha,  String tipo,  String? subtipo, @JsonKey(name: 'monto_bs', fromJson: toDoubleNonNull)  double montoBs, @JsonKey(name: 'tasa_dolar', fromJson: toDoubleNullable)  double? tasaDolar, @JsonKey(name: 'monto_usd', fromJson: toDoubleNullable)  double? montoUsd, @JsonKey(name: 'tasa_euro', fromJson: toDoubleNullable)  double? tasaEuro, @JsonKey(name: 'monto_eur', fromJson: toDoubleNullable)  double? montoEur, @JsonKey(name: 'comision_bs', fromJson: toDoubleNullable)  double? comisionBs, @JsonKey(name: 'comision_fuente')  String? comisionFuente,  String? referencia, @JsonKey(name: 'celular_origen')  String? celularOrigen, @JsonKey(name: 'contacto_destino')  String? contactoDestino, @JsonKey(name: 'banco_destino')  String? bancoDestino,  String? beneficiario,  String? comercio, @JsonKey(name: 'tarjeta_ultimos')  String? tarjetaUltimos,  String? categoria,  String? concepto,  String? nota, @JsonKey(fromJson: toStringList)  List<String> etiquetas, @JsonKey(name: 'mes_corte')  String? mesCorte, @JsonKey(name: 'creado_en', fromJson: toFechaLocalNullable)  DateTime? creadoEn)?  $default,) {final _that = this;
switch (_that) {
case _Transaccion() when $default != null:
return $default(_that.id,_that.fecha,_that.tipo,_that.subtipo,_that.montoBs,_that.tasaDolar,_that.montoUsd,_that.tasaEuro,_that.montoEur,_that.comisionBs,_that.comisionFuente,_that.referencia,_that.celularOrigen,_that.contactoDestino,_that.bancoDestino,_that.beneficiario,_that.comercio,_that.tarjetaUltimos,_that.categoria,_that.concepto,_that.nota,_that.etiquetas,_that.mesCorte,_that.creadoEn);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Transaccion extends Transaccion {
  const _Transaccion({required this.id, @JsonKey(fromJson: toFechaLocal) required this.fecha, required this.tipo, this.subtipo, @JsonKey(name: 'monto_bs', fromJson: toDoubleNonNull) required this.montoBs, @JsonKey(name: 'tasa_dolar', fromJson: toDoubleNullable) this.tasaDolar, @JsonKey(name: 'monto_usd', fromJson: toDoubleNullable) this.montoUsd, @JsonKey(name: 'tasa_euro', fromJson: toDoubleNullable) this.tasaEuro, @JsonKey(name: 'monto_eur', fromJson: toDoubleNullable) this.montoEur, @JsonKey(name: 'comision_bs', fromJson: toDoubleNullable) this.comisionBs, @JsonKey(name: 'comision_fuente') this.comisionFuente, this.referencia, @JsonKey(name: 'celular_origen') this.celularOrigen, @JsonKey(name: 'contacto_destino') this.contactoDestino, @JsonKey(name: 'banco_destino') this.bancoDestino, this.beneficiario, this.comercio, @JsonKey(name: 'tarjeta_ultimos') this.tarjetaUltimos, this.categoria, this.concepto, this.nota, @JsonKey(fromJson: toStringList) final  List<String> etiquetas = const <String>[], @JsonKey(name: 'mes_corte') this.mesCorte, @JsonKey(name: 'creado_en', fromJson: toFechaLocalNullable) this.creadoEn}): _etiquetas = etiquetas,super._();
  factory _Transaccion.fromJson(Map<String, dynamic> json) => _$TransaccionFromJson(json);

@override final  String id;
@override@JsonKey(fromJson: toFechaLocal) final  DateTime fecha;
@override final  String tipo;
@override final  String? subtipo;
@override@JsonKey(name: 'monto_bs', fromJson: toDoubleNonNull) final  double montoBs;
@override@JsonKey(name: 'tasa_dolar', fromJson: toDoubleNullable) final  double? tasaDolar;
@override@JsonKey(name: 'monto_usd', fromJson: toDoubleNullable) final  double? montoUsd;
@override@JsonKey(name: 'tasa_euro', fromJson: toDoubleNullable) final  double? tasaEuro;
@override@JsonKey(name: 'monto_eur', fromJson: toDoubleNullable) final  double? montoEur;
@override@JsonKey(name: 'comision_bs', fromJson: toDoubleNullable) final  double? comisionBs;
@override@JsonKey(name: 'comision_fuente') final  String? comisionFuente;
@override final  String? referencia;
@override@JsonKey(name: 'celular_origen') final  String? celularOrigen;
@override@JsonKey(name: 'contacto_destino') final  String? contactoDestino;
@override@JsonKey(name: 'banco_destino') final  String? bancoDestino;
@override final  String? beneficiario;
@override final  String? comercio;
@override@JsonKey(name: 'tarjeta_ultimos') final  String? tarjetaUltimos;
@override final  String? categoria;
@override final  String? concepto;
@override final  String? nota;
 final  List<String> _etiquetas;
@override@JsonKey(fromJson: toStringList) List<String> get etiquetas {
  if (_etiquetas is EqualUnmodifiableListView) return _etiquetas;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_etiquetas);
}

@override@JsonKey(name: 'mes_corte') final  String? mesCorte;
// Momento en que la fila entró a la base (lo pone Postgres).
@override@JsonKey(name: 'creado_en', fromJson: toFechaLocalNullable) final  DateTime? creadoEn;

/// Create a copy of Transaccion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransaccionCopyWith<_Transaccion> get copyWith => __$TransaccionCopyWithImpl<_Transaccion>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TransaccionToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Transaccion&&(identical(other.id, id) || other.id == id)&&(identical(other.fecha, fecha) || other.fecha == fecha)&&(identical(other.tipo, tipo) || other.tipo == tipo)&&(identical(other.subtipo, subtipo) || other.subtipo == subtipo)&&(identical(other.montoBs, montoBs) || other.montoBs == montoBs)&&(identical(other.tasaDolar, tasaDolar) || other.tasaDolar == tasaDolar)&&(identical(other.montoUsd, montoUsd) || other.montoUsd == montoUsd)&&(identical(other.tasaEuro, tasaEuro) || other.tasaEuro == tasaEuro)&&(identical(other.montoEur, montoEur) || other.montoEur == montoEur)&&(identical(other.comisionBs, comisionBs) || other.comisionBs == comisionBs)&&(identical(other.comisionFuente, comisionFuente) || other.comisionFuente == comisionFuente)&&(identical(other.referencia, referencia) || other.referencia == referencia)&&(identical(other.celularOrigen, celularOrigen) || other.celularOrigen == celularOrigen)&&(identical(other.contactoDestino, contactoDestino) || other.contactoDestino == contactoDestino)&&(identical(other.bancoDestino, bancoDestino) || other.bancoDestino == bancoDestino)&&(identical(other.beneficiario, beneficiario) || other.beneficiario == beneficiario)&&(identical(other.comercio, comercio) || other.comercio == comercio)&&(identical(other.tarjetaUltimos, tarjetaUltimos) || other.tarjetaUltimos == tarjetaUltimos)&&(identical(other.categoria, categoria) || other.categoria == categoria)&&(identical(other.concepto, concepto) || other.concepto == concepto)&&(identical(other.nota, nota) || other.nota == nota)&&const DeepCollectionEquality().equals(other._etiquetas, _etiquetas)&&(identical(other.mesCorte, mesCorte) || other.mesCorte == mesCorte)&&(identical(other.creadoEn, creadoEn) || other.creadoEn == creadoEn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,fecha,tipo,subtipo,montoBs,tasaDolar,montoUsd,tasaEuro,montoEur,comisionBs,comisionFuente,referencia,celularOrigen,contactoDestino,bancoDestino,beneficiario,comercio,tarjetaUltimos,categoria,concepto,nota,const DeepCollectionEquality().hash(_etiquetas),mesCorte,creadoEn]);

@override
String toString() {
  return 'Transaccion(id: $id, fecha: $fecha, tipo: $tipo, subtipo: $subtipo, montoBs: $montoBs, tasaDolar: $tasaDolar, montoUsd: $montoUsd, tasaEuro: $tasaEuro, montoEur: $montoEur, comisionBs: $comisionBs, comisionFuente: $comisionFuente, referencia: $referencia, celularOrigen: $celularOrigen, contactoDestino: $contactoDestino, bancoDestino: $bancoDestino, beneficiario: $beneficiario, comercio: $comercio, tarjetaUltimos: $tarjetaUltimos, categoria: $categoria, concepto: $concepto, nota: $nota, etiquetas: $etiquetas, mesCorte: $mesCorte, creadoEn: $creadoEn)';
}


}

/// @nodoc
abstract mixin class _$TransaccionCopyWith<$Res> implements $TransaccionCopyWith<$Res> {
  factory _$TransaccionCopyWith(_Transaccion value, $Res Function(_Transaccion) _then) = __$TransaccionCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(fromJson: toFechaLocal) DateTime fecha, String tipo, String? subtipo,@JsonKey(name: 'monto_bs', fromJson: toDoubleNonNull) double montoBs,@JsonKey(name: 'tasa_dolar', fromJson: toDoubleNullable) double? tasaDolar,@JsonKey(name: 'monto_usd', fromJson: toDoubleNullable) double? montoUsd,@JsonKey(name: 'tasa_euro', fromJson: toDoubleNullable) double? tasaEuro,@JsonKey(name: 'monto_eur', fromJson: toDoubleNullable) double? montoEur,@JsonKey(name: 'comision_bs', fromJson: toDoubleNullable) double? comisionBs,@JsonKey(name: 'comision_fuente') String? comisionFuente, String? referencia,@JsonKey(name: 'celular_origen') String? celularOrigen,@JsonKey(name: 'contacto_destino') String? contactoDestino,@JsonKey(name: 'banco_destino') String? bancoDestino, String? beneficiario, String? comercio,@JsonKey(name: 'tarjeta_ultimos') String? tarjetaUltimos, String? categoria, String? concepto, String? nota,@JsonKey(fromJson: toStringList) List<String> etiquetas,@JsonKey(name: 'mes_corte') String? mesCorte,@JsonKey(name: 'creado_en', fromJson: toFechaLocalNullable) DateTime? creadoEn
});




}
/// @nodoc
class __$TransaccionCopyWithImpl<$Res>
    implements _$TransaccionCopyWith<$Res> {
  __$TransaccionCopyWithImpl(this._self, this._then);

  final _Transaccion _self;
  final $Res Function(_Transaccion) _then;

/// Create a copy of Transaccion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fecha = null,Object? tipo = null,Object? subtipo = freezed,Object? montoBs = null,Object? tasaDolar = freezed,Object? montoUsd = freezed,Object? tasaEuro = freezed,Object? montoEur = freezed,Object? comisionBs = freezed,Object? comisionFuente = freezed,Object? referencia = freezed,Object? celularOrigen = freezed,Object? contactoDestino = freezed,Object? bancoDestino = freezed,Object? beneficiario = freezed,Object? comercio = freezed,Object? tarjetaUltimos = freezed,Object? categoria = freezed,Object? concepto = freezed,Object? nota = freezed,Object? etiquetas = null,Object? mesCorte = freezed,Object? creadoEn = freezed,}) {
  return _then(_Transaccion(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fecha: null == fecha ? _self.fecha : fecha // ignore: cast_nullable_to_non_nullable
as DateTime,tipo: null == tipo ? _self.tipo : tipo // ignore: cast_nullable_to_non_nullable
as String,subtipo: freezed == subtipo ? _self.subtipo : subtipo // ignore: cast_nullable_to_non_nullable
as String?,montoBs: null == montoBs ? _self.montoBs : montoBs // ignore: cast_nullable_to_non_nullable
as double,tasaDolar: freezed == tasaDolar ? _self.tasaDolar : tasaDolar // ignore: cast_nullable_to_non_nullable
as double?,montoUsd: freezed == montoUsd ? _self.montoUsd : montoUsd // ignore: cast_nullable_to_non_nullable
as double?,tasaEuro: freezed == tasaEuro ? _self.tasaEuro : tasaEuro // ignore: cast_nullable_to_non_nullable
as double?,montoEur: freezed == montoEur ? _self.montoEur : montoEur // ignore: cast_nullable_to_non_nullable
as double?,comisionBs: freezed == comisionBs ? _self.comisionBs : comisionBs // ignore: cast_nullable_to_non_nullable
as double?,comisionFuente: freezed == comisionFuente ? _self.comisionFuente : comisionFuente // ignore: cast_nullable_to_non_nullable
as String?,referencia: freezed == referencia ? _self.referencia : referencia // ignore: cast_nullable_to_non_nullable
as String?,celularOrigen: freezed == celularOrigen ? _self.celularOrigen : celularOrigen // ignore: cast_nullable_to_non_nullable
as String?,contactoDestino: freezed == contactoDestino ? _self.contactoDestino : contactoDestino // ignore: cast_nullable_to_non_nullable
as String?,bancoDestino: freezed == bancoDestino ? _self.bancoDestino : bancoDestino // ignore: cast_nullable_to_non_nullable
as String?,beneficiario: freezed == beneficiario ? _self.beneficiario : beneficiario // ignore: cast_nullable_to_non_nullable
as String?,comercio: freezed == comercio ? _self.comercio : comercio // ignore: cast_nullable_to_non_nullable
as String?,tarjetaUltimos: freezed == tarjetaUltimos ? _self.tarjetaUltimos : tarjetaUltimos // ignore: cast_nullable_to_non_nullable
as String?,categoria: freezed == categoria ? _self.categoria : categoria // ignore: cast_nullable_to_non_nullable
as String?,concepto: freezed == concepto ? _self.concepto : concepto // ignore: cast_nullable_to_non_nullable
as String?,nota: freezed == nota ? _self.nota : nota // ignore: cast_nullable_to_non_nullable
as String?,etiquetas: null == etiquetas ? _self._etiquetas : etiquetas // ignore: cast_nullable_to_non_nullable
as List<String>,mesCorte: freezed == mesCorte ? _self.mesCorte : mesCorte // ignore: cast_nullable_to_non_nullable
as String?,creadoEn: freezed == creadoEn ? _self.creadoEn : creadoEn // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
